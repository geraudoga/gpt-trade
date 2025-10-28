//+------------------------------------------------------------------+
//|                                   ProfessionalMultiSymbolEA.mq5 |
//|                                   Professional Trading Solutions |
//|              Expert Advisor Multi-Symboles Sophistiqué v1.0      |
//+------------------------------------------------------------------+
#property copyright "Professional Trading Solutions"
#property link      ""
#property version   "1.00"
#property description "Expert Advisor multi-symboles avec stratégie sophistiquée"
#property description "- Analyse technique multi-timeframe avancée"
#property description "- Gestion des risques basée sur Kelly Criterion"
#property description "- Trading protecteur (hedging) sur symboles corrélés"
#property description "- Stratégie équilibrée : positions acheteuses ET vendeuses"

#include <Trade\Trade.mqh>
#include "Include/TechnicalAnalysis.mqh"
#include "Include/RiskManager.mqh"
#include "Include/SymbolManager.mqh"
#include "Include/HedgeManager.mqh"
#include "Include/SignalEngine.mqh"

//+------------------------------------------------------------------+
//| Paramètres d'entrée                                              |
//+------------------------------------------------------------------+

// === PARAMÈTRES GÉNÉRAUX ===
input group "=== PARAMÈTRES GÉNÉRAUX ==="
input int                InpMagicNumber = 123456;           // Numéro magique
input ENUM_TIMEFRAMES    InpTimeframe = PERIOD_H1;          // Timeframe de trading
input bool               InpTradingEnabled = true;          // Activer le trading automatique

// === GESTION DES RISQUES ===
input group "=== GESTION DES RISQUES ==="
input double             InpMaxRiskPercent = 2.0;           // Risque maximum par trade (%)
input double             InpMaxDailyDrawdown = 5.0;         // Drawdown journalier maximum (%)
input double             InpMaxTotalDrawdown = 15.0;        // Drawdown total maximum (%)
input int                InpMaxPositionsPerSymbol = 1;      // Positions max par symbole
input int                InpMaxTotalPositions = 5;          // Positions max totales

// === SYSTÈME DE HEDGING ===
input group "=== SYSTÈME DE HEDGING ==="
input bool               InpAutoHedgeEnabled = true;        // Activer le hedging automatique
input double             InpHedgeThreshold = 2.0;           // Seuil de perte pour hedge (%)
input double             InpMaxHedgeRatio = 0.5;            // Ratio maximum de hedge (0-1)

// === PARAMÈTRES AVANCÉS ===
input group "=== PARAMÈTRES AVANCÉS ==="
input bool               InpShowStatistics = true;          // Afficher les statistiques
input int                InpStatisticsInterval = 3600;      // Intervalle des stats (secondes)
input bool               InpTrailingStopEnabled = true;     // Activer le trailing stop
input bool               InpCloseOnOppositeSignal = true;   // Fermer sur signal opposé

//+------------------------------------------------------------------+
//| Variables globales                                                |
//+------------------------------------------------------------------+
CSymbolManager*    g_symbolManager = NULL;
CRiskManager*      g_riskManager = NULL;
CHedgeManager*     g_hedgeManager = NULL;
CSignalEngine*     g_signalEngine = NULL;

datetime           g_lastBarTime = 0;
datetime           g_lastStatsTime = 0;
bool               g_initialized = false;

//+------------------------------------------------------------------+
//| Expert initialization function                                    |
//+------------------------------------------------------------------+
int OnInit()
{
   Print("╔════════════════════════════════════════════════════════════╗");
   Print("║      PROFESSIONAL MULTI-SYMBOL EA - INITIALISATION         ║");
   Print("╚════════════════════════════════════════════════════════════╝");

   // Vérifier que le compte permet le hedging
   if(!AccountInfoInteger(ACCOUNT_MARGIN_MODE) == ACCOUNT_MARGIN_MODE_RETAIL_HEDGING)
   {
      Print("⚠ ATTENTION : Le compte n'est pas en mode hedging");
      Print("  Le système de hedging pourrait être limité");
   }

   // Initialiser le gestionnaire de symboles
   g_symbolManager = new CSymbolManager(InpTimeframe);
   if(g_symbolManager == NULL)
   {
      Print("❌ ERREUR : Impossible d'initialiser le gestionnaire de symboles");
      return INIT_FAILED;
   }

   if(g_symbolManager.GetSymbolCount() == 0)
   {
      Print("❌ ERREUR : Aucun symbole disponible pour le trading");
      delete g_symbolManager;
      g_symbolManager = NULL;
      return INIT_FAILED;
   }

   Print("✓ Gestionnaire de symboles initialisé : ", g_symbolManager.GetSymbolCount(), " symboles");

   // Initialiser le gestionnaire de risques
   g_riskManager = new CRiskManager();
   if(g_riskManager == NULL)
   {
      Print("❌ ERREUR : Impossible d'initialiser le gestionnaire de risques");
      CleanupObjects();
      return INIT_FAILED;
   }

   g_riskManager.SetMaxRiskPercent(InpMaxRiskPercent);
   g_riskManager.SetMaxDailyDrawdown(InpMaxDailyDrawdown);
   g_riskManager.SetMaxTotalDrawdown(InpMaxTotalDrawdown);
   g_riskManager.SetMaxPositionsPerSymbol(InpMaxPositionsPerSymbol);
   g_riskManager.SetMaxTotalPositions(InpMaxTotalPositions);

   Print("✓ Gestionnaire de risques initialisé");
   Print("  - Risque par trade : ", DoubleToString(InpMaxRiskPercent, 1), "%");
   Print("  - Drawdown journalier max : ", DoubleToString(InpMaxDailyDrawdown, 1), "%");
   Print("  - Positions max par symbole : ", InpMaxPositionsPerSymbol);

   // Initialiser le gestionnaire de hedging
   g_hedgeManager = new CHedgeManager(g_symbolManager, g_riskManager);
   if(g_hedgeManager == NULL)
   {
      Print("❌ ERREUR : Impossible d'initialiser le gestionnaire de hedging");
      CleanupObjects();
      return INIT_FAILED;
   }

   g_hedgeManager.SetAutoHedge(InpAutoHedgeEnabled);
   g_hedgeManager.SetHedgeThreshold(InpHedgeThreshold);
   g_hedgeManager.SetMaxHedgeRatio(InpMaxHedgeRatio);

   Print("✓ Gestionnaire de hedging initialisé");
   Print("  - Hedging automatique : ", InpAutoHedgeEnabled ? "Activé" : "Désactivé");
   if(InpAutoHedgeEnabled)
      Print("  - Seuil de hedge : ", DoubleToString(InpHedgeThreshold, 1), "%");

   // Initialiser le moteur de signaux
   g_signalEngine = new CSignalEngine(g_symbolManager, g_riskManager, g_hedgeManager, InpMagicNumber);
   if(g_signalEngine == NULL)
   {
      Print("❌ ERREUR : Impossible d'initialiser le moteur de signaux");
      CleanupObjects();
      return INIT_FAILED;
   }

   g_signalEngine.SetTradingEnabled(InpTradingEnabled);
   Print("✓ Moteur de signaux initialisé");
   Print("  - Trading automatique : ", InpTradingEnabled ? "Activé" : "Désactivé");

   // Initialiser les variables
   g_lastBarTime = iTime(_Symbol, InpTimeframe, 0);
   g_lastStatsTime = TimeCurrent();
   g_initialized = true;

   Print("");
   Print("╔════════════════════════════════════════════════════════════╗");
   Print("║           EA INITIALISÉ AVEC SUCCÈS - PRÊT À TRADER        ║");
   Print("╚════════════════════════════════════════════════════════════╝");
   Print("");

   // Afficher les symboles disponibles
   g_symbolManager.PrintSymbolsStatus();

   // Afficher les informations du compte
   PrintAccountInfo();

   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                  |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   Print("╔════════════════════════════════════════════════════════════╗");
   Print("║         PROFESSIONAL MULTI-SYMBOL EA - ARRÊT               ║");
   Print("╚════════════════════════════════════════════════════════════╝");

   // Afficher les statistiques finales
   if(g_signalEngine != NULL && InpShowStatistics)
   {
      Print("");
      g_signalEngine.PrintStatistics();
      g_riskManager.PrintStatistics();
      g_hedgeManager.PrintHedgesStatus();
   }

   // Raison de l'arrêt
   Print("");
   Print("Raison de l'arrêt : ", GetDeinitReasonText(reason));

   // Nettoyer les objets
   CleanupObjects();

   Print("");
   Print("EA arrêté proprement");
}

//+------------------------------------------------------------------+
//| Expert tick function                                              |
//+------------------------------------------------------------------+
void OnTick()
{
   if(!g_initialized)
      return;

   // Vérifier si une nouvelle barre est apparue
   datetime currentBarTime = iTime(_Symbol, InpTimeframe, 0);
   bool newBar = (currentBarTime != g_lastBarTime);

   if(newBar)
   {
      g_lastBarTime = currentBarTime;

      // Traiter les signaux sur nouvelle barre
      if(InpTradingEnabled && g_signalEngine != NULL)
      {
         g_signalEngine.ProcessSignals();
      }

      // Réinitialiser les compteurs de pertes périodiquement (une fois par jour)
      MqlDateTime dt;
      TimeToStruct(TimeCurrent(), dt);
      if(dt.hour == 0 && dt.min == 0)
      {
         g_symbolManager.ResetLossCounters();
      }
   }

   // Gérer les positions existantes à chaque tick
   if(g_signalEngine != NULL && InpTrailingStopEnabled)
   {
      g_signalEngine.ManagePositions();
   }

   // Gérer les hedges
   if(g_hedgeManager != NULL && InpAutoHedgeEnabled)
   {
      g_hedgeManager.ManageHedges();
   }

   // Afficher les statistiques périodiquement
   if(InpShowStatistics && (TimeCurrent() - g_lastStatsTime) >= InpStatisticsInterval)
   {
      g_lastStatsTime = TimeCurrent();
      PrintPeriodicStatistics();
   }
}

//+------------------------------------------------------------------+
//| Trade transaction event                                           |
//+------------------------------------------------------------------+
void OnTradeTransaction(const MqlTradeTransaction& trans,
                       const MqlTradeRequest& request,
                       const MqlTradeResult& result)
{
   // Enregistrer les résultats des trades fermés
   if(trans.type == TRADE_TRANSACTION_DEAL_ADD)
   {
      ulong dealTicket = trans.deal;
      if(HistoryDealSelect(dealTicket))
      {
         long dealEntry = HistoryDealGetInteger(dealTicket, DEAL_ENTRY);
         if(dealEntry == DEAL_ENTRY_OUT)
         {
            string symbol = HistoryDealGetString(dealTicket, DEAL_SYMBOL);
            double profit = HistoryDealGetDouble(dealTicket, DEAL_PROFIT);

            if(g_symbolManager != NULL)
            {
               g_symbolManager.RecordTradeResult(symbol, profit);
            }

            if(profit != 0)
            {
               Print(profit > 0 ? "✓" : "✗", " Trade fermé sur ", symbol,
                     " : ", profit > 0 ? "+" : "", DoubleToString(profit, 2),
                     " ", AccountInfoString(ACCOUNT_CURRENCY));
            }
         }
      }
   }
}

//+------------------------------------------------------------------+
//| Timer event                                                       |
//+------------------------------------------------------------------+
void OnTimer()
{
   // Réservé pour des fonctionnalités futures
}

//+------------------------------------------------------------------+
//| Nettoyer les objets                                              |
//+------------------------------------------------------------------+
void CleanupObjects()
{
   if(g_signalEngine != NULL)
   {
      delete g_signalEngine;
      g_signalEngine = NULL;
   }

   if(g_hedgeManager != NULL)
   {
      delete g_hedgeManager;
      g_hedgeManager = NULL;
   }

   if(g_riskManager != NULL)
   {
      delete g_riskManager;
      g_riskManager = NULL;
   }

   if(g_symbolManager != NULL)
   {
      delete g_symbolManager;
      g_symbolManager = NULL;
   }

   g_initialized = false;
}

//+------------------------------------------------------------------+
//| Afficher les informations du compte                              |
//+------------------------------------------------------------------+
void PrintAccountInfo()
{
   Print("");
   Print("=== INFORMATIONS DU COMPTE ===");
   Print("Courtier : ", AccountInfoString(ACCOUNT_COMPANY));
   Print("Numéro de compte : ", AccountInfoInteger(ACCOUNT_LOGIN));
   Print("Balance : ", DoubleToString(AccountInfoDouble(ACCOUNT_BALANCE), 2),
         " ", AccountInfoString(ACCOUNT_CURRENCY));
   Print("Equity : ", DoubleToString(AccountInfoDouble(ACCOUNT_EQUITY), 2),
         " ", AccountInfoString(ACCOUNT_CURRENCY));
   Print("Marge libre : ", DoubleToString(AccountInfoDouble(ACCOUNT_MARGIN_FREE), 2),
         " ", AccountInfoString(ACCOUNT_CURRENCY));
   Print("Levier : 1:", AccountInfoInteger(ACCOUNT_LEVERAGE));
   Print("==============================");
   Print("");
}

//+------------------------------------------------------------------+
//| Afficher les statistiques périodiques                            |
//+------------------------------------------------------------------+
void PrintPeriodicStatistics()
{
   Print("");
   Print("╔════════════════════════════════════════════════════════════╗");
   Print("║              STATISTIQUES PÉRIODIQUES                      ║");
   Print("╚════════════════════════════════════════════════════════════╝");
   Print("");

   // Informations du compte
   double balance = AccountInfoDouble(ACCOUNT_BALANCE);
   double equity = AccountInfoDouble(ACCOUNT_EQUITY);
   double profit = equity - balance;
   double profitPercent = (profit / balance) * 100.0;

   Print("💰 Balance : ", DoubleToString(balance, 2), " ", AccountInfoString(ACCOUNT_CURRENCY));
   Print("💎 Equity : ", DoubleToString(equity, 2), " ", AccountInfoString(ACCOUNT_CURRENCY));
   Print(profit >= 0 ? "📈" : "📉", " P&L flottant : ",
         profit >= 0 ? "+" : "", DoubleToString(profit, 2),
         " (", profit >= 0 ? "+" : "", DoubleToString(profitPercent, 2), "%)");

   // Statistiques de trading
   Print("");
   if(g_signalEngine != NULL)
      g_signalEngine.PrintStatistics();

   // Statistiques de risque
   Print("");
   if(g_riskManager != NULL)
      g_riskManager.PrintStatistics();

   // Statistiques de hedging
   if(InpAutoHedgeEnabled && g_hedgeManager != NULL)
   {
      Print("");
      g_hedgeManager.PrintHedgesStatus();
   }

   Print("");
}

//+------------------------------------------------------------------+
//| Obtenir le texte de la raison de désinitialisation               |
//+------------------------------------------------------------------+
string GetDeinitReasonText(int reason)
{
   switch(reason)
   {
      case REASON_PROGRAM:        return "Programme arrêté par l'utilisateur";
      case REASON_REMOVE:         return "EA supprimé du graphique";
      case REASON_RECOMPILE:      return "EA recompilé";
      case REASON_CHARTCHANGE:    return "Changement de symbole ou timeframe";
      case REASON_CHARTCLOSE:     return "Graphique fermé";
      case REASON_PARAMETERS:     return "Paramètres modifiés";
      case REASON_ACCOUNT:        return "Changement de compte";
      case REASON_TEMPLATE:       return "Nouveau template appliqué";
      case REASON_INITFAILED:     return "Échec de l'initialisation";
      case REASON_CLOSE:          return "Terminal fermé";
      default:                    return "Raison inconnue (" + IntegerToString(reason) + ")";
   }
}

//+------------------------------------------------------------------+
//| ChartEvent function                                               |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                 const long &lparam,
                 const double &dparam,
                 const string &sparam)
{
   // Réservé pour des fonctionnalités futures (interface graphique, etc.)
}
