//+------------------------------------------------------------------+
//|                                              RiskManager.mqh     |
//|                                   Professional Trading Solutions |
//|                      Module de gestion des risques sophistiqué   |
//+------------------------------------------------------------------+
#property copyright "Professional Trading Solutions"
#property link      ""
#property version   "1.00"

#include <Trade\Trade.mqh>

//+------------------------------------------------------------------+
//| Classe de gestion des risques                                    |
//+------------------------------------------------------------------+
class CRiskManager
{
private:
   double            m_maxRiskPercent;        // Risque maximum par trade (%)
   double            m_maxDailyDrawdown;      // Drawdown journalier maximum (%)
   double            m_maxTotalDrawdown;      // Drawdown total maximum (%)
   double            m_maxPositionsPerSymbol; // Nombre max de positions par symbole
   double            m_maxTotalPositions;     // Nombre max de positions totales
   double            m_kellyFraction;         // Fraction Kelly à utiliser
   double            m_winRate;               // Taux de réussite historique
   double            m_avgWin;                // Gain moyen
   double            m_avgLoss;               // Perte moyenne
   double            m_startBalance;          // Balance de départ du jour
   datetime          m_lastResetTime;         // Dernière réinitialisation quotidienne

   CTrade            m_trade;

public:
   //+------------------------------------------------------------------+
   //| Constructeur                                                      |
   //+------------------------------------------------------------------+
   CRiskManager()
   {
      m_maxRiskPercent = 2.0;         // 2% de risque par trade
      m_maxDailyDrawdown = 5.0;       // 5% de perte journalière maximum
      m_maxTotalDrawdown = 15.0;      // 15% de perte totale maximum
      m_maxPositionsPerSymbol = 1;    // 1 position par symbole
      m_maxTotalPositions = 5;        // 5 positions simultanées maximum
      m_kellyFraction = 0.25;         // Utiliser 25% du Kelly Criterion
      m_winRate = 0.5;                // 50% de taux de réussite initial
      m_avgWin = 2.0;                 // Ratio gain moyen
      m_avgLoss = 1.0;                // Ratio perte moyenne
      m_startBalance = AccountInfoDouble(ACCOUNT_BALANCE);
      m_lastResetTime = TimeCurrent();
   }

   //+------------------------------------------------------------------+
   //| Définir le risque maximum par trade                              |
   //+------------------------------------------------------------------+
   void SetMaxRiskPercent(double percent) { m_maxRiskPercent = percent; }

   //+------------------------------------------------------------------+
   //| Définir le drawdown journalier maximum                           |
   //+------------------------------------------------------------------+
   void SetMaxDailyDrawdown(double percent) { m_maxDailyDrawdown = percent; }

   //+------------------------------------------------------------------+
   //| Définir le drawdown total maximum                                |
   //+------------------------------------------------------------------+
   void SetMaxTotalDrawdown(double percent) { m_maxTotalDrawdown = percent; }

   //+------------------------------------------------------------------+
   //| Définir le nombre maximum de positions par symbole               |
   //+------------------------------------------------------------------+
   void SetMaxPositionsPerSymbol(int max) { m_maxPositionsPerSymbol = max; }

   //+------------------------------------------------------------------+
   //| Définir le nombre maximum de positions totales                   |
   //+------------------------------------------------------------------+
   void SetMaxTotalPositions(int max) { m_maxTotalPositions = max; }

   //+------------------------------------------------------------------+
   //| Réinitialiser la balance de départ quotidienne                   |
   //+------------------------------------------------------------------+
   void ResetDailyBalance()
   {
      MqlDateTime dt;
      TimeToStruct(TimeCurrent(), dt);
      MqlDateTime lastDt;
      TimeToStruct(m_lastResetTime, lastDt);

      // Réinitialiser si on est sur un nouveau jour
      if(dt.day != lastDt.day)
      {
         m_startBalance = AccountInfoDouble(ACCOUNT_BALANCE);
         m_lastResetTime = TimeCurrent();
      }
   }

   //+------------------------------------------------------------------+
   //| Calculer le drawdown journalier actuel                           |
   //+------------------------------------------------------------------+
   double GetDailyDrawdown()
   {
      double currentBalance = AccountInfoDouble(ACCOUNT_BALANCE);
      if(m_startBalance <= 0) return 0;

      double drawdown = ((m_startBalance - currentBalance) / m_startBalance) * 100.0;
      return MathMax(drawdown, 0);
   }

   //+------------------------------------------------------------------+
   //| Calculer le drawdown total                                       |
   //+------------------------------------------------------------------+
   double GetTotalDrawdown()
   {
      double equity = AccountInfoDouble(ACCOUNT_EQUITY);
      double balance = AccountInfoDouble(ACCOUNT_BALANCE);

      if(balance <= 0) return 0;

      double drawdown = ((balance - equity) / balance) * 100.0;
      return MathMax(drawdown, 0);
   }

   //+------------------------------------------------------------------+
   //| Vérifier si on peut trader (limites de drawdown)                 |
   //+------------------------------------------------------------------+
   bool CanTrade()
   {
      ResetDailyBalance();

      // Vérifier le drawdown journalier
      if(GetDailyDrawdown() >= m_maxDailyDrawdown)
      {
         Print("Trading désactivé : drawdown journalier atteint (",
               DoubleToString(GetDailyDrawdown(), 2), "%)");
         return false;
      }

      // Vérifier le drawdown total
      if(GetTotalDrawdown() >= m_maxTotalDrawdown)
      {
         Print("Trading désactivé : drawdown total atteint (",
               DoubleToString(GetTotalDrawdown(), 2), "%)");
         return false;
      }

      // Vérifier le nombre de positions totales
      if(PositionsTotal() >= m_maxTotalPositions)
      {
         Print("Trading désactivé : nombre maximum de positions atteint");
         return false;
      }

      return true;
   }

   //+------------------------------------------------------------------+
   //| Vérifier si on peut ouvrir une position sur ce symbole           |
   //+------------------------------------------------------------------+
   bool CanOpenPosition(string symbol)
   {
      if(!CanTrade()) return false;

      // Compter les positions pour ce symbole
      int count = 0;
      for(int i = PositionsTotal() - 1; i >= 0; i--)
      {
         if(PositionGetSymbol(i) == symbol)
            count++;
      }

      if(count >= m_maxPositionsPerSymbol)
      {
         Print("Impossible d'ouvrir une position sur ", symbol,
               " : limite de positions par symbole atteinte");
         return false;
      }

      return true;
   }

   //+------------------------------------------------------------------+
   //| Calculer la taille de position optimale (Kelly Criterion)        |
   //+------------------------------------------------------------------+
   double CalculatePositionSize(string symbol, double stopLossPrice, double entryPrice)
   {
      if(!CanOpenPosition(symbol)) return 0;

      double balance = AccountInfoDouble(ACCOUNT_BALANCE);
      if(balance <= 0) return 0;

      // Calculer le risque en devise du compte
      double riskAmount = balance * (m_maxRiskPercent / 100.0);

      // Calculer la distance du stop loss en points
      double stopLossDistance = MathAbs(entryPrice - stopLossPrice);
      if(stopLossDistance <= 0) return 0;

      // Obtenir les informations du symbole
      double tickSize = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_SIZE);
      double tickValue = SymbolInfoDouble(symbol, SYMBOL_TRADE_TICK_VALUE);
      double minLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MIN);
      double maxLot = SymbolInfoDouble(symbol, SYMBOL_VOLUME_MAX);
      double lotStep = SymbolInfoDouble(symbol, SYMBOL_VOLUME_STEP);

      if(tickSize <= 0 || tickValue <= 0) return 0;

      // Calculer la taille de position de base
      double numTicks = stopLossDistance / tickSize;
      double riskPerLot = numTicks * tickValue;

      double positionSize = 0;
      if(riskPerLot > 0)
         positionSize = riskAmount / riskPerLot;

      // Appliquer le Kelly Criterion ajusté
      double kellyPercent = CalculateKellyPercent();
      if(kellyPercent > 0)
      {
         double kellyLots = (balance * kellyPercent * m_kellyFraction) / (stopLossDistance / tickSize * tickValue);
         positionSize = MathMin(positionSize, kellyLots);
      }

      // Normaliser la taille de position
      positionSize = NormalizeDouble(positionSize / lotStep, 0) * lotStep;
      positionSize = MathMax(positionSize, minLot);
      positionSize = MathMin(positionSize, maxLot);

      // Limiter à un pourcentage raisonnable de la balance
      double maxLotsByBalance = (balance * 0.1) / (SymbolInfoDouble(symbol, SYMBOL_BID) * 1000);
      positionSize = MathMin(positionSize, maxLotsByBalance);

      return positionSize;
   }

   //+------------------------------------------------------------------+
   //| Calculer le pourcentage Kelly                                    |
   //+------------------------------------------------------------------+
   double CalculateKellyPercent()
   {
      UpdateStatistics();

      if(m_winRate <= 0 || m_winRate >= 1 || m_avgLoss <= 0)
         return 0;

      double kellyPercent = (m_winRate * m_avgWin - (1 - m_winRate) * m_avgLoss) / m_avgWin;
      return MathMax(kellyPercent, 0);
   }

   //+------------------------------------------------------------------+
   //| Mettre à jour les statistiques de trading                        |
   //+------------------------------------------------------------------+
   void UpdateStatistics()
   {
      // Récupérer l'historique des deals
      int totalDeals = 0;
      int winningDeals = 0;
      double totalProfit = 0;
      double totalLoss = 0;

      // Sélectionner l'historique des 30 derniers jours
      datetime from = TimeCurrent() - (30 * 24 * 60 * 60);
      datetime to = TimeCurrent();
      HistorySelect(from, to);

      for(int i = 0; i < HistoryDealsTotal(); i++)
      {
         ulong ticket = HistoryDealGetTicket(i);
         if(ticket > 0)
         {
            long dealEntry = HistoryDealGetInteger(ticket, DEAL_ENTRY);
            if(dealEntry == DEAL_ENTRY_OUT)
            {
               double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);
               if(profit != 0)
               {
                  totalDeals++;
                  if(profit > 0)
                  {
                     winningDeals++;
                     totalProfit += profit;
                  }
                  else
                  {
                     totalLoss += MathAbs(profit);
                  }
               }
            }
         }
      }

      // Mettre à jour les statistiques
      if(totalDeals > 0)
      {
         m_winRate = (double)winningDeals / totalDeals;

         if(winningDeals > 0)
            m_avgWin = totalProfit / winningDeals;

         int losingDeals = totalDeals - winningDeals;
         if(losingDeals > 0)
            m_avgLoss = totalLoss / losingDeals;
      }
   }

   //+------------------------------------------------------------------+
   //| Calculer le trailing stop dynamique                              |
   //+------------------------------------------------------------------+
   double CalculateTrailingStop(string symbol, ulong ticket, double atr)
   {
      if(!PositionSelectByTicket(ticket))
         return 0;

      double positionType = PositionGetInteger(POSITION_TYPE);
      double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
      double currentSL = PositionGetDouble(POSITION_SL);
      double currentPrice = (positionType == POSITION_TYPE_BUY) ?
                            SymbolInfoDouble(symbol, SYMBOL_BID) :
                            SymbolInfoDouble(symbol, SYMBOL_ASK);

      int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);
      double trailDistance = atr * 2.0;

      double newSL = 0;

      if(positionType == POSITION_TYPE_BUY)
      {
         // Pour les positions acheteuses
         double profitDistance = currentPrice - openPrice;

         // Commencer le trailing après 1.5x l'ATR de profit
         if(profitDistance >= atr * 1.5)
         {
            newSL = currentPrice - trailDistance;
            newSL = NormalizeDouble(newSL, digits);

            // Ne déplacer le SL que vers le haut
            if(newSL > currentSL && newSL < currentPrice)
               return newSL;
         }
      }
      else if(positionType == POSITION_TYPE_SELL)
      {
         // Pour les positions vendeuses
         double profitDistance = openPrice - currentPrice;

         // Commencer le trailing après 1.5x l'ATR de profit
         if(profitDistance >= atr * 1.5)
         {
            newSL = currentPrice + trailDistance;
            newSL = NormalizeDouble(newSL, digits);

            // Ne déplacer le SL que vers le bas
            if((currentSL == 0 || newSL < currentSL) && newSL > currentPrice)
               return newSL;
         }
      }

      return 0;
   }

   //+------------------------------------------------------------------+
   //| Obtenir le ratio risque/rendement                                |
   //+------------------------------------------------------------------+
   double GetRiskRewardRatio()
   {
      if(m_avgLoss <= 0) return 0;
      return m_avgWin / m_avgLoss;
   }

   //+------------------------------------------------------------------+
   //| Obtenir le taux de réussite                                      |
   //+------------------------------------------------------------------+
   double GetWinRate()
   {
      return m_winRate;
   }

   //+------------------------------------------------------------------+
   //| Afficher les statistiques                                        |
   //+------------------------------------------------------------------+
   void PrintStatistics()
   {
      UpdateStatistics();

      Print("=== Statistiques de Trading ===");
      Print("Taux de réussite : ", DoubleToString(m_winRate * 100, 2), "%");
      Print("Gain moyen : ", DoubleToString(m_avgWin, 2));
      Print("Perte moyenne : ", DoubleToString(m_avgLoss, 2));
      Print("Ratio risque/rendement : ", DoubleToString(GetRiskRewardRatio(), 2));
      Print("Kelly % : ", DoubleToString(CalculateKellyPercent() * 100, 2), "%");
      Print("Drawdown journalier : ", DoubleToString(GetDailyDrawdown(), 2), "%");
      Print("Drawdown total : ", DoubleToString(GetTotalDrawdown(), 2), "%");
      Print("================================");
   }
};
