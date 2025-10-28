//+------------------------------------------------------------------+
//|                                             SignalEngine.mqh     |
//|                                   Professional Trading Solutions |
//|                    Module de moteur de signaux sophistiqué       |
//+------------------------------------------------------------------+
#property copyright "Professional Trading Solutions"
#property link      ""
#property version   "1.00"

#include <Trade\Trade.mqh>
#include "TechnicalAnalysis.mqh"
#include "SymbolManager.mqh"
#include "RiskManager.mqh"
#include "HedgeManager.mqh"

//+------------------------------------------------------------------+
//| Classe du moteur de signaux                                      |
//+------------------------------------------------------------------+
class CSignalEngine
{
private:
   CTrade            m_trade;
   CSymbolManager*   m_symbolManager;
   CRiskManager*     m_riskManager;
   CHedgeManager*    m_hedgeManager;

   int               m_magicNumber;
   bool              m_tradingEnabled;
   datetime          m_lastCheckTime;

   // Statistiques
   int               m_totalSignals;
   int               m_executedTrades;
   int               m_rejectedSignals;

public:
   //+------------------------------------------------------------------+
   //| Constructeur                                                      |
   //+------------------------------------------------------------------+
   CSignalEngine(CSymbolManager* symbolManager, CRiskManager* riskManager, CHedgeManager* hedgeManager, int magicNumber)
   {
      m_symbolManager = symbolManager;
      m_riskManager = riskManager;
      m_hedgeManager = hedgeManager;
      m_magicNumber = magicNumber;
      m_tradingEnabled = true;
      m_lastCheckTime = 0;

      m_totalSignals = 0;
      m_executedTrades = 0;
      m_rejectedSignals = 0;

      m_trade.SetExpertMagicNumber(m_magicNumber);
      m_trade.SetDeviationInPoints(10);
      m_trade.SetTypeFilling(ORDER_FILLING_IOC);
   }

   //+------------------------------------------------------------------+
   //| Activer/désactiver le trading                                    |
   //+------------------------------------------------------------------+
   void SetTradingEnabled(bool enabled) { m_tradingEnabled = enabled; }

   //+------------------------------------------------------------------+
   //| Vérifier si le trading est activé                                |
   //+------------------------------------------------------------------+
   bool IsTradingEnabled() { return m_tradingEnabled; }

   //+------------------------------------------------------------------+
   //| Traiter les signaux de tous les symboles                         |
   //+------------------------------------------------------------------+
   void ProcessSignals()
   {
      if(!m_tradingEnabled)
         return;

      if(!m_riskManager.CanTrade())
      {
         Print("Trading désactivé : limites de risque atteintes");
         return;
      }

      // Parcourir tous les symboles
      for(int i = 0; i < m_symbolManager.GetSymbolCount(); i++)
      {
         string symbol = m_symbolManager.GetSymbol(i);

         if(!m_symbolManager.CanGenerateSignal(symbol))
            continue;

         CTechnicalAnalysis* analysis = m_symbolManager.GetAnalysis(i);
         if(analysis == NULL)
            continue;

         // Vérifier la volatilité
         if(!analysis.IsVolatilityAcceptable())
         {
            Print("Volatilité inacceptable pour ", symbol, ", signal ignoré");
            continue;
         }

         // Générer le signal
         SignalData signal = analysis.GenerateSignal();

         if(signal.direction != 0 && signal.strength >= SIGNAL_MEDIUM)
         {
            m_totalSignals++;
            Print("Signal détecté sur ", symbol, " : ",
                  signal.description,
                  " - Force : ", EnumToString(signal.strength),
                  " - Confiance : ", DoubleToString(signal.confidence, 1), "%");

            // Exécuter le trade
            if(ExecuteTrade(symbol, signal))
            {
               m_symbolManager.MarkSignalGenerated(symbol);
               m_executedTrades++;
            }
            else
            {
               m_rejectedSignals++;
            }
         }
      }
   }

   //+------------------------------------------------------------------+
   //| Exécuter un trade basé sur un signal                             |
   //+------------------------------------------------------------------+
   bool ExecuteTrade(string symbol, SignalData &signal)
   {
      // Vérifier si on peut ouvrir une position
      if(!m_riskManager.CanOpenPosition(symbol))
      {
         Print("Impossible d'ouvrir une position sur ", symbol, " : limites de risque");
         return false;
      }

      // Préparer les prix
      double entryPrice, stopLoss, takeProfit;

      if(signal.direction > 0)  // Achat
      {
         entryPrice = SymbolInfoDouble(symbol, SYMBOL_ASK);
         stopLoss = signal.stopLoss;
         takeProfit = signal.takeProfit;
      }
      else  // Vente
      {
         entryPrice = SymbolInfoDouble(symbol, SYMBOL_BID);
         stopLoss = signal.stopLoss;
         takeProfit = signal.takeProfit;
      }

      // Calculer la taille de position
      double volume = m_riskManager.CalculatePositionSize(symbol, stopLoss, entryPrice);

      if(volume <= 0)
      {
         Print("Taille de position invalide pour ", symbol);
         return false;
      }

      // Vérifier les marges
      double margin;
      if(!OrderCalcMargin(
         signal.direction > 0 ? ORDER_TYPE_BUY : ORDER_TYPE_SELL,
         symbol, volume, entryPrice, margin))
      {
         Print("Impossible de calculer la marge pour ", symbol);
         return false;
      }

      double freeMargin = AccountInfoDouble(ACCOUNT_MARGIN_FREE);
      if(margin > freeMargin * 0.8)  // Utiliser max 80% de la marge libre
      {
         Print("Marge insuffisante pour ", symbol, " : requis=", margin, ", disponible=", freeMargin);
         return false;
      }

      // Normaliser les prix
      int digits = (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS);
      stopLoss = NormalizeDouble(stopLoss, digits);
      takeProfit = NormalizeDouble(takeProfit, digits);

      // Exécuter l'ordre
      bool result = false;
      string comment = "EA Professional - " + signal.description;

      if(signal.direction > 0)  // Achat
      {
         result = m_trade.Buy(volume, symbol, 0, stopLoss, takeProfit, comment);
      }
      else  // Vente
      {
         result = m_trade.Sell(volume, symbol, 0, stopLoss, takeProfit, comment);
      }

      if(result)
      {
         ulong ticket = m_trade.ResultOrder();
         Print("Trade exécuté avec succès :");
         Print("  Ticket : #", ticket);
         Print("  Symbole : ", symbol);
         Print("  Direction : ", signal.direction > 0 ? "ACHAT" : "VENTE");
         Print("  Volume : ", DoubleToString(volume, 2));
         Print("  Prix d'entrée : ", DoubleToString(entryPrice, digits));
         Print("  Stop Loss : ", DoubleToString(stopLoss, digits));
         Print("  Take Profit : ", DoubleToString(takeProfit, digits));
         Print("  Confiance : ", DoubleToString(signal.confidence, 1), "%");
      }
      else
      {
         Print("Erreur lors de l'exécution du trade sur ", symbol, " : ",
               m_trade.ResultRetcodeDescription());
      }

      return result;
   }

   //+------------------------------------------------------------------+
   //| Gérer les positions ouvertes                                     |
   //+------------------------------------------------------------------+
   void ManagePositions()
   {
      for(int i = PositionsTotal() - 1; i >= 0; i--)
      {
         ulong ticket = PositionGetTicket(i);
         if(ticket <= 0)
            continue;

         // Vérifier que c'est une position de notre EA
         if(PositionGetInteger(POSITION_MAGIC) != m_magicNumber)
            continue;

         string symbol = PositionGetString(POSITION_SYMBOL);

         // Obtenir l'ATR pour le trailing stop
         CTechnicalAnalysis* analysis = m_symbolManager.GetAnalysisBySymbol(symbol);
         if(analysis == NULL)
            continue;

         double atr = analysis.GetATR();

         // Gérer le trailing stop
         double newSL = m_riskManager.CalculateTrailingStop(symbol, ticket, atr);
         if(newSL > 0)
         {
            double currentSL = PositionGetDouble(POSITION_SL);
            if(newSL != currentSL)
            {
               double tp = PositionGetDouble(POSITION_TP);
               if(m_trade.PositionModify(ticket, newSL, tp))
               {
                  Print("Trailing stop mis à jour pour #", ticket, " sur ", symbol,
                        " : nouveau SL = ", DoubleToString(newSL, (int)SymbolInfoInteger(symbol, SYMBOL_DIGITS)));
               }
            }
         }

         // Vérifier les conditions de sortie anticipée
         CheckEarlyExit(ticket, symbol, analysis);
      }
   }

   //+------------------------------------------------------------------+
   //| Vérifier les conditions de sortie anticipée                      |
   //+------------------------------------------------------------------+
   void CheckEarlyExit(ulong ticket, string symbol, CTechnicalAnalysis* analysis)
   {
      if(!PositionSelectByTicket(ticket))
         return;

      double profit = PositionGetDouble(POSITION_PROFIT);
      double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
      long posType = PositionGetInteger(POSITION_TYPE);

      // Générer un nouveau signal pour vérifier si les conditions ont changé
      SignalData currentSignal = analysis.GenerateSignal();

      // Sortie anticipée si le signal s'est inversé avec une forte conviction
      if(currentSignal.strength == SIGNAL_STRONG)
      {
         if((posType == POSITION_TYPE_BUY && currentSignal.direction < 0) ||
            (posType == POSITION_TYPE_SELL && currentSignal.direction > 0))
         {
            Print("Signal inversé détecté pour #", ticket, " sur ", symbol, " - Fermeture anticipée");
            if(m_trade.PositionClose(ticket))
            {
               Print("Position #", ticket, " fermée avec succès (signal inversé)");
               m_symbolManager.RecordTradeResult(symbol, profit);
            }
         }
      }
   }

   //+------------------------------------------------------------------+
   //| Fermer toutes les positions                                      |
   //+------------------------------------------------------------------+
   void CloseAllPositions()
   {
      for(int i = PositionsTotal() - 1; i >= 0; i--)
      {
         ulong ticket = PositionGetTicket(i);
         if(ticket > 0 && PositionGetInteger(POSITION_MAGIC) == m_magicNumber)
         {
            m_trade.PositionClose(ticket);
         }
      }
   }

   //+------------------------------------------------------------------+
   //| Obtenir le nombre de positions par symbole                       |
   //+------------------------------------------------------------------+
   int GetPositionCount(string symbol)
   {
      int count = 0;
      for(int i = PositionsTotal() - 1; i >= 0; i--)
      {
         if(PositionGetSymbol(i) == symbol &&
            PositionGetInteger(POSITION_MAGIC) == m_magicNumber)
         {
            count++;
         }
      }
      return count;
   }

   //+------------------------------------------------------------------+
   //| Afficher les statistiques                                        |
   //+------------------------------------------------------------------+
   void PrintStatistics()
   {
      Print("=== Statistiques du moteur de signaux ===");
      Print("Signaux totaux détectés : ", m_totalSignals);
      Print("Trades exécutés : ", m_executedTrades);
      Print("Signaux rejetés : ", m_rejectedSignals);

      if(m_totalSignals > 0)
      {
         double executionRate = ((double)m_executedTrades / m_totalSignals) * 100.0;
         Print("Taux d'exécution : ", DoubleToString(executionRate, 2), "%");
      }

      Print("Positions ouvertes : ", PositionsTotal());
      Print("=========================================");
   }

   //+------------------------------------------------------------------+
   //| Obtenir les statistiques                                         |
   //+------------------------------------------------------------------+
   int GetTotalSignals() { return m_totalSignals; }
   int GetExecutedTrades() { return m_executedTrades; }
   int GetRejectedSignals() { return m_rejectedSignals; }
};
