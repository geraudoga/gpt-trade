//+------------------------------------------------------------------+
//|                                             HedgeManager.mqh     |
//|                                   Professional Trading Solutions |
//|                Module de gestion des positions protectrices      |
//+------------------------------------------------------------------+
#property copyright "Professional Trading Solutions"
#property link      ""
#property version   "1.00"

#include <Trade\Trade.mqh>
#include "SymbolManager.mqh"
#include "RiskManager.mqh"

//+------------------------------------------------------------------+
//| Énumération des types de hedge                                   |
//+------------------------------------------------------------------+
enum ENUM_HEDGE_TYPE
{
   HEDGE_NONE = 0,           // Pas de hedge
   HEDGE_DIRECT = 1,         // Hedge direct (même symbole)
   HEDGE_CORRELATED = 2,     // Hedge sur symbole corrélé
   HEDGE_BASKET = 3          // Hedge de panier
};

//+------------------------------------------------------------------+
//| Structure d'information de hedge                                 |
//+------------------------------------------------------------------+
struct HedgeInfo
{
   ulong             mainTicket;       // Ticket de la position principale
   ulong             hedgeTicket;      // Ticket de la position de hedge
   string            mainSymbol;       // Symbole principal
   string            hedgeSymbol;      // Symbole de hedge
   ENUM_HEDGE_TYPE   hedgeType;        // Type de hedge
   double            hedgeRatio;       // Ratio de hedge
   datetime          openTime;         // Heure d'ouverture du hedge
   bool              isActive;         // Hedge actif ou non
};

//+------------------------------------------------------------------+
//| Classe de gestion des hedges                                     |
//+------------------------------------------------------------------+
class CHedgeManager
{
private:
   CTrade            m_trade;
   CSymbolManager*   m_symbolManager;
   CRiskManager*     m_riskManager;
   HedgeInfo         m_hedges[];
   int               m_hedgeCount;
   bool              m_autoHedgeEnabled;
   double            m_hedgeThreshold;    // Seuil de perte pour activer le hedge (%)
   double            m_maxHedgeRatio;     // Ratio maximum de hedge

public:
   //+------------------------------------------------------------------+
   //| Constructeur                                                      |
   //+------------------------------------------------------------------+
   CHedgeManager(CSymbolManager* symbolManager, CRiskManager* riskManager)
   {
      m_symbolManager = symbolManager;
      m_riskManager = riskManager;
      m_hedgeCount = 0;
      m_autoHedgeEnabled = true;
      m_hedgeThreshold = 2.0;  // Activer le hedge après 2% de perte
      m_maxHedgeRatio = 0.5;   // Hedger maximum 50% de la position
   }

   //+------------------------------------------------------------------+
   //| Définir l'activation du hedge automatique                        |
   //+------------------------------------------------------------------+
   void SetAutoHedge(bool enabled) { m_autoHedgeEnabled = enabled; }

   //+------------------------------------------------------------------+
   //| Définir le seuil de hedge                                        |
   //+------------------------------------------------------------------+
   void SetHedgeThreshold(double percent) { m_hedgeThreshold = percent; }

   //+------------------------------------------------------------------+
   //| Définir le ratio maximum de hedge                                |
   //+------------------------------------------------------------------+
   void SetMaxHedgeRatio(double ratio) { m_maxHedgeRatio = ratio; }

   //+------------------------------------------------------------------+
   //| Vérifier si une position nécessite un hedge                      |
   //+------------------------------------------------------------------+
   bool NeedsHedge(ulong ticket)
   {
      if(!m_autoHedgeEnabled) return false;
      if(!PositionSelectByTicket(ticket)) return false;

      // Vérifier si un hedge existe déjà
      if(HasHedge(ticket)) return false;

      double openPrice = PositionGetDouble(POSITION_PRICE_OPEN);
      double currentPrice = PositionGetDouble(POSITION_PRICE_CURRENT);
      double profit = PositionGetDouble(POSITION_PROFIT);
      double volume = PositionGetDouble(POSITION_VOLUME);

      // Calculer la perte en pourcentage
      double lossPercent = 0;
      long positionType = PositionGetInteger(POSITION_TYPE);

      if(positionType == POSITION_TYPE_BUY)
      {
         lossPercent = ((openPrice - currentPrice) / openPrice) * 100.0;
      }
      else if(positionType == POSITION_TYPE_SELL)
      {
         lossPercent = ((currentPrice - openPrice) / openPrice) * 100.0;
      }

      // Activer le hedge si la perte dépasse le seuil
      return (lossPercent >= m_hedgeThreshold && profit < 0);
   }

   //+------------------------------------------------------------------+
   //| Vérifier si une position a déjà un hedge                         |
   //+------------------------------------------------------------------+
   bool HasHedge(ulong ticket)
   {
      for(int i = 0; i < m_hedgeCount; i++)
      {
         if(m_hedges[i].mainTicket == ticket && m_hedges[i].isActive)
            return true;
      }
      return false;
   }

   //+------------------------------------------------------------------+
   //| Créer un hedge pour une position                                 |
   //+------------------------------------------------------------------+
   bool CreateHedge(ulong mainTicket, ENUM_HEDGE_TYPE hedgeType = HEDGE_CORRELATED)
   {
      if(!PositionSelectByTicket(mainTicket))
      {
         Print("Impossible de sélectionner la position ", mainTicket);
         return false;
      }

      string mainSymbol = PositionGetString(POSITION_SYMBOL);
      double mainVolume = PositionGetDouble(POSITION_VOLUME);
      long mainType = PositionGetInteger(POSITION_TYPE);

      // Calculer le volume de hedge
      double hedgeVolume = mainVolume * m_maxHedgeRatio;

      string hedgeSymbol = "";
      ENUM_ORDER_TYPE hedgeOrderType;

      if(hedgeType == HEDGE_DIRECT)
      {
         // Hedge direct : position opposée sur le même symbole
         hedgeSymbol = mainSymbol;
         hedgeOrderType = (mainType == POSITION_TYPE_BUY) ? ORDER_TYPE_SELL : ORDER_TYPE_BUY;
      }
      else if(hedgeType == HEDGE_CORRELATED)
      {
         // Hedge corrélé : position sur symbole inversement corrélé
         string inverseSymbols[];
         m_symbolManager.GetInverseCorrelatedSymbols(mainSymbol, inverseSymbols);

         if(ArraySize(inverseSymbols) > 0)
         {
            // Prendre le premier symbole inversement corrélé disponible
            hedgeSymbol = inverseSymbols[0];

            // Pour un symbole inversement corrélé, prendre la même direction
            hedgeOrderType = (mainType == POSITION_TYPE_BUY) ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
         }
         else
         {
            Print("Aucun symbole inversement corrélé disponible pour ", mainSymbol);
            return CreateHedge(mainTicket, HEDGE_DIRECT);
         }
      }

      if(hedgeSymbol == "")
      {
         Print("Impossible de déterminer le symbole de hedge");
         return false;
      }

      // Normaliser le volume
      double minLot = SymbolInfoDouble(hedgeSymbol, SYMBOL_VOLUME_MIN);
      double maxLot = SymbolInfoDouble(hedgeSymbol, SYMBOL_VOLUME_MAX);
      double lotStep = SymbolInfoDouble(hedgeSymbol, SYMBOL_VOLUME_STEP);

      hedgeVolume = NormalizeDouble(hedgeVolume / lotStep, 0) * lotStep;
      hedgeVolume = MathMax(hedgeVolume, minLot);
      hedgeVolume = MathMin(hedgeVolume, maxLot);

      // Ouvrir la position de hedge
      bool result = false;
      ulong hedgeTicket = 0;

      if(hedgeOrderType == ORDER_TYPE_BUY)
      {
         result = m_trade.Buy(hedgeVolume, hedgeSymbol, 0, 0, 0, "Hedge de #" + IntegerToString(mainTicket));
         hedgeTicket = m_trade.ResultOrder();
      }
      else
      {
         result = m_trade.Sell(hedgeVolume, hedgeSymbol, 0, 0, 0, "Hedge de #" + IntegerToString(mainTicket));
         hedgeTicket = m_trade.ResultOrder();
      }

      if(result && hedgeTicket > 0)
      {
         // Enregistrer le hedge
         int newIndex = m_hedgeCount;
         ArrayResize(m_hedges, m_hedgeCount + 1);

         m_hedges[newIndex].mainTicket = mainTicket;
         m_hedges[newIndex].hedgeTicket = hedgeTicket;
         m_hedges[newIndex].mainSymbol = mainSymbol;
         m_hedges[newIndex].hedgeSymbol = hedgeSymbol;
         m_hedges[newIndex].hedgeType = hedgeType;
         m_hedges[newIndex].hedgeRatio = m_maxHedgeRatio;
         m_hedges[newIndex].openTime = TimeCurrent();
         m_hedges[newIndex].isActive = true;

         m_hedgeCount++;

         Print("Hedge créé : Position principale #", mainTicket, " (", mainSymbol, ")",
               " - Hedge #", hedgeTicket, " (", hedgeSymbol, ")",
               " - Type : ", EnumToString(hedgeType));

         return true;
      }
      else
      {
         Print("Erreur lors de la création du hedge : ", m_trade.ResultRetcodeDescription());
         return false;
      }
   }

   //+------------------------------------------------------------------+
   //| Fermer un hedge                                                  |
   //+------------------------------------------------------------------+
   bool CloseHedge(ulong mainTicket)
   {
      for(int i = 0; i < m_hedgeCount; i++)
      {
         if(m_hedges[i].mainTicket == mainTicket && m_hedges[i].isActive)
         {
            // Fermer la position de hedge
            if(PositionSelectByTicket(m_hedges[i].hedgeTicket))
            {
               bool result = m_trade.PositionClose(m_hedges[i].hedgeTicket);
               if(result)
               {
                  m_hedges[i].isActive = false;
                  Print("Hedge fermé : #", m_hedges[i].hedgeTicket,
                        " pour la position principale #", mainTicket);
                  return true;
               }
               else
               {
                  Print("Erreur lors de la fermeture du hedge : ",
                        m_trade.ResultRetcodeDescription());
                  return false;
               }
            }
            else
            {
               // Le hedge n'existe plus
               m_hedges[i].isActive = false;
               return true;
            }
         }
      }
      return false;
   }

   //+------------------------------------------------------------------+
   //| Gérer automatiquement les hedges                                 |
   //+------------------------------------------------------------------+
   void ManageHedges()
   {
      if(!m_autoHedgeEnabled) return;

      // Vérifier toutes les positions ouvertes
      for(int i = PositionsTotal() - 1; i >= 0; i--)
      {
         ulong ticket = PositionGetTicket(i);
         if(ticket > 0)
         {
            string posSymbol = PositionGetString(POSITION_SYMBOL);

            // Ne pas hedger les positions qui sont déjà des hedges
            if(StringFind(PositionGetString(POSITION_COMMENT), "Hedge") >= 0)
               continue;

            // Vérifier si cette position nécessite un hedge
            if(NeedsHedge(ticket))
            {
               Print("Position #", ticket, " (", posSymbol, ") nécessite un hedge");
               CreateHedge(ticket, HEDGE_CORRELATED);
            }
         }
      }

      // Fermer les hedges si la position principale est redevenue profitable
      for(int i = 0; i < m_hedgeCount; i++)
      {
         if(m_hedges[i].isActive)
         {
            if(PositionSelectByTicket(m_hedges[i].mainTicket))
            {
               double profit = PositionGetDouble(POSITION_PROFIT);

               // Fermer le hedge si la position principale est redevenue profitable
               if(profit > 0)
               {
                  Print("Position principale #", m_hedges[i].mainTicket,
                        " redevenue profitable, fermeture du hedge");
                  CloseHedge(m_hedges[i].mainTicket);
               }
            }
            else
            {
               // La position principale a été fermée, fermer le hedge
               Print("Position principale #", m_hedges[i].mainTicket,
                     " fermée, fermeture du hedge");
               CloseHedge(m_hedges[i].mainTicket);
            }
         }
      }
   }

   //+------------------------------------------------------------------+
   //| Créer un hedge de panier (basket hedge)                          |
   //+------------------------------------------------------------------+
   bool CreateBasketHedge()
   {
      // Calculer l'exposition nette du portefeuille
      double netExposure = 0;
      int longPositions = 0;
      int shortPositions = 0;

      for(int i = PositionsTotal() - 1; i >= 0; i--)
      {
         if(PositionGetSymbol(i) != "")
         {
            string symbol = PositionGetString(POSITION_SYMBOL);
            double volume = PositionGetDouble(POSITION_VOLUME);
            long posType = PositionGetInteger(POSITION_TYPE);
            double correlation = m_symbolManager.GetCorrelation(symbol);

            if(posType == POSITION_TYPE_BUY)
            {
               netExposure += volume * correlation;
               longPositions++;
            }
            else
            {
               netExposure -= volume * correlation;
               shortPositions++;
            }
         }
      }

      // Si l'exposition nette est significative, créer un hedge de panier
      if(MathAbs(netExposure) > 0.5)
      {
         Print("Exposition nette du portefeuille : ", DoubleToString(netExposure, 2));
         // Implémenter la logique de hedge de panier ici
         // Pour l'instant, retourner true pour indiquer que la vérification a été faite
         return true;
      }

      return false;
   }

   //+------------------------------------------------------------------+
   //| Afficher l'état des hedges                                       |
   //+------------------------------------------------------------------+
   void PrintHedgesStatus()
   {
      Print("=== État des hedges ===");
      Print("Nombre total de hedges : ", m_hedgeCount);

      int activeHedges = 0;
      for(int i = 0; i < m_hedgeCount; i++)
      {
         if(m_hedges[i].isActive)
         {
            activeHedges++;
            Print("Hedge #", (i+1),
                  " - Position principale : #", m_hedges[i].mainTicket, " (", m_hedges[i].mainSymbol, ")",
                  " - Hedge : #", m_hedges[i].hedgeTicket, " (", m_hedges[i].hedgeSymbol, ")",
                  " - Type : ", EnumToString(m_hedges[i].hedgeType),
                  " - Ratio : ", DoubleToString(m_hedges[i].hedgeRatio * 100, 1), "%");
         }
      }

      Print("Hedges actifs : ", activeHedges);
      Print("=======================");
   }
};
