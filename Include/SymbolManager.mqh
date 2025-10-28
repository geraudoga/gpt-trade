//+------------------------------------------------------------------+
//|                                            SymbolManager.mqh     |
//|                                   Professional Trading Solutions |
//|                   Module de gestion multi-symboles sophistiqué   |
//+------------------------------------------------------------------+
#property copyright "Professional Trading Solutions"
#property link      ""
#property version   "1.00"

#include "TechnicalAnalysis.mqh"

//+------------------------------------------------------------------+
//| Structure d'information d'un symbole                              |
//+------------------------------------------------------------------+
struct SymbolInfo
{
   string            symbol;              // Nom du symbole
   bool              isActive;            // Symbole actif ou non
   CTechnicalAnalysis* analysis;         // Pointeur vers l'analyseur technique
   double            correlation;         // Corrélation avec le symbole de base
   datetime          lastSignalTime;      // Heure du dernier signal
   int               consecutiveLosses;   // Pertes consécutives
   double            profitFactor;        // Facteur de profit
};

//+------------------------------------------------------------------+
//| Classe de gestion des symboles                                   |
//+------------------------------------------------------------------+
class CSymbolManager
{
private:
   SymbolInfo        m_symbols[];         // Tableau des symboles
   int               m_symbolCount;       // Nombre de symboles
   ENUM_TIMEFRAMES   m_timeframe;         // Timeframe de trading
   string            m_baseCurrency;      // Devise de base
   int               m_minBarsBetweenSignals; // Barres minimum entre signaux

public:
   //+------------------------------------------------------------------+
   //| Constructeur                                                      |
   //+------------------------------------------------------------------+
   CSymbolManager(ENUM_TIMEFRAMES timeframe = PERIOD_H1)
   {
      m_timeframe = timeframe;
      m_symbolCount = 0;
      m_baseCurrency = "USD";
      m_minBarsBetweenSignals = 3; // Minimum 3 barres entre les signaux

      InitializeSymbols();
   }

   //+------------------------------------------------------------------+
   //| Destructeur                                                       |
   //+------------------------------------------------------------------+
   ~CSymbolManager()
   {
      // Libérer les analyseurs techniques
      for(int i = 0; i < m_symbolCount; i++)
      {
         if(m_symbols[i].analysis != NULL)
         {
            delete m_symbols[i].analysis;
            m_symbols[i].analysis = NULL;
         }
      }
   }

   //+------------------------------------------------------------------+
   //| Initialiser les symboles corrélés                                |
   //+------------------------------------------------------------------+
   void InitializeSymbols()
   {
      // Définir les symboles corrélés pour un portefeuille diversifié
      // Nous utilisons des paires corrélées au dollar (USD)
      string symbolList[] = {
         "EURUSD",  // Euro vs Dollar
         "GBPUSD",  // Livre Sterling vs Dollar
         "AUDUSD",  // Dollar Australien vs Dollar
         "USDJPY",  // Dollar vs Yen (corrélation inverse)
         "USDCHF"   // Dollar vs Franc Suisse (corrélation inverse)
      };

      // Corrélations typiques (approximatives)
      double correlations[] = {
         0.85,   // EURUSD (corrélation positive élevée avec autres majors)
         0.75,   // GBPUSD
         0.70,   // AUDUSD
         -0.80,  // USDJPY (corrélation négative)
         -0.85   // USDCHF (corrélation négative)
      };

      int totalSymbols = ArraySize(symbolList);
      ArrayResize(m_symbols, totalSymbols);
      m_symbolCount = 0;

      for(int i = 0; i < totalSymbols; i++)
      {
         // Vérifier si le symbole existe et est disponible
         if(SymbolSelect(symbolList[i], true))
         {
            m_symbols[m_symbolCount].symbol = symbolList[i];
            m_symbols[m_symbolCount].isActive = true;
            m_symbols[m_symbolCount].correlation = correlations[i];
            m_symbols[m_symbolCount].lastSignalTime = 0;
            m_symbols[m_symbolCount].consecutiveLosses = 0;
            m_symbols[m_symbolCount].profitFactor = 1.0;

            // Créer l'analyseur technique
            m_symbols[m_symbolCount].analysis = new CTechnicalAnalysis(symbolList[i], m_timeframe);

            if(m_symbols[m_symbolCount].analysis != NULL)
            {
               Print("Symbole initialisé : ", symbolList[i],
                     " (Corrélation : ", DoubleToString(correlations[i], 2), ")");
               m_symbolCount++;
            }
            else
            {
               Print("Erreur lors de l'initialisation de l'analyse pour ", symbolList[i]);
               m_symbols[m_symbolCount].isActive = false;
            }
         }
         else
         {
            Print("Symbole non disponible : ", symbolList[i]);
         }
      }

      if(m_symbolCount > 0)
         ArrayResize(m_symbols, m_symbolCount);

      Print("Nombre total de symboles actifs : ", m_symbolCount);
   }

   //+------------------------------------------------------------------+
   //| Obtenir le nombre de symboles                                    |
   //+------------------------------------------------------------------+
   int GetSymbolCount() { return m_symbolCount; }

   //+------------------------------------------------------------------+
   //| Obtenir un symbole par index                                     |
   //+------------------------------------------------------------------+
   string GetSymbol(int index)
   {
      if(index >= 0 && index < m_symbolCount)
         return m_symbols[index].symbol;
      return "";
   }

   //+------------------------------------------------------------------+
   //| Obtenir l'analyseur technique pour un symbole                    |
   //+------------------------------------------------------------------+
   CTechnicalAnalysis* GetAnalysis(int index)
   {
      if(index >= 0 && index < m_symbolCount)
         return m_symbols[index].analysis;
      return NULL;
   }

   //+------------------------------------------------------------------+
   //| Obtenir l'analyseur technique par nom de symbole                 |
   //+------------------------------------------------------------------+
   CTechnicalAnalysis* GetAnalysisBySymbol(string symbol)
   {
      for(int i = 0; i < m_symbolCount; i++)
      {
         if(m_symbols[i].symbol == symbol)
            return m_symbols[i].analysis;
      }
      return NULL;
   }

   //+------------------------------------------------------------------+
   //| Obtenir la corrélation d'un symbole                              |
   //+------------------------------------------------------------------+
   double GetCorrelation(string symbol)
   {
      for(int i = 0; i < m_symbolCount; i++)
      {
         if(m_symbols[i].symbol == symbol)
            return m_symbols[i].correlation;
      }
      return 0;
   }

   //+------------------------------------------------------------------+
   //| Vérifier si on peut générer un signal pour ce symbole            |
   //+------------------------------------------------------------------+
   bool CanGenerateSignal(string symbol)
   {
      for(int i = 0; i < m_symbolCount; i++)
      {
         if(m_symbols[i].symbol == symbol)
         {
            if(!m_symbols[i].isActive)
               return false;

            // Vérifier le délai minimum entre les signaux
            datetime currentBarTime = iTime(symbol, m_timeframe, 0);
            if(m_symbols[i].lastSignalTime > 0)
            {
               int barsSinceLastSignal = Bars(symbol, m_timeframe, m_symbols[i].lastSignalTime, currentBarTime);
               if(barsSinceLastSignal < m_minBarsBetweenSignals)
                  return false;
            }

            // Désactiver temporairement après 3 pertes consécutives
            if(m_symbols[i].consecutiveLosses >= 3)
            {
               Print("Trading désactivé temporairement sur ", symbol,
                     " après 3 pertes consécutives");
               return false;
            }

            return true;
         }
      }
      return false;
   }

   //+------------------------------------------------------------------+
   //| Marquer qu'un signal a été généré                                |
   //+------------------------------------------------------------------+
   void MarkSignalGenerated(string symbol)
   {
      for(int i = 0; i < m_symbolCount; i++)
      {
         if(m_symbols[i].symbol == symbol)
         {
            m_symbols[i].lastSignalTime = iTime(symbol, m_timeframe, 0);
            break;
         }
      }
   }

   //+------------------------------------------------------------------+
   //| Enregistrer le résultat d'un trade                               |
   //+------------------------------------------------------------------+
   void RecordTradeResult(string symbol, double profit)
   {
      for(int i = 0; i < m_symbolCount; i++)
      {
         if(m_symbols[i].symbol == symbol)
         {
            if(profit > 0)
            {
               m_symbols[i].consecutiveLosses = 0;
            }
            else if(profit < 0)
            {
               m_symbols[i].consecutiveLosses++;
            }
            break;
         }
      }
   }

   //+------------------------------------------------------------------+
   //| Réinitialiser les compteurs de pertes                            |
   //+------------------------------------------------------------------+
   void ResetLossCounters()
   {
      for(int i = 0; i < m_symbolCount; i++)
      {
         if(m_symbols[i].consecutiveLosses > 0)
         {
            m_symbols[i].consecutiveLosses--;
            if(m_symbols[i].consecutiveLosses == 0 && !m_symbols[i].isActive)
            {
               m_symbols[i].isActive = true;
               Print("Trading réactivé sur ", m_symbols[i].symbol);
            }
         }
      }
   }

   //+------------------------------------------------------------------+
   //| Obtenir les symboles avec corrélation inverse                    |
   //+------------------------------------------------------------------+
   void GetInverseCorrelatedSymbols(string baseSymbol, string &inverseSymbols[])
   {
      double baseCorrelation = GetCorrelation(baseSymbol);
      int count = 0;

      for(int i = 0; i < m_symbolCount; i++)
      {
         if(m_symbols[i].symbol != baseSymbol)
         {
            // Corrélation inverse si signe opposé
            if((baseCorrelation > 0 && m_symbols[i].correlation < 0) ||
               (baseCorrelation < 0 && m_symbols[i].correlation > 0))
            {
               count++;
               ArrayResize(inverseSymbols, count);
               inverseSymbols[count-1] = m_symbols[i].symbol;
            }
         }
      }
   }

   //+------------------------------------------------------------------+
   //| Obtenir l'exposition totale au risque                            |
   //+------------------------------------------------------------------+
   double GetTotalRiskExposure()
   {
      double totalExposure = 0;

      for(int i = PositionsTotal() - 1; i >= 0; i--)
      {
         if(PositionGetSymbol(i) != "")
         {
            string symbol = PositionGetString(POSITION_SYMBOL);
            double volume = PositionGetDouble(POSITION_VOLUME);
            double correlation = GetCorrelation(symbol);

            // Ajouter l'exposition pondérée par la corrélation
            totalExposure += volume * MathAbs(correlation);
         }
      }

      return totalExposure;
   }

   //+------------------------------------------------------------------+
   //| Vérifier si le symbole est actif                                 |
   //+------------------------------------------------------------------+
   bool IsSymbolActive(string symbol)
   {
      for(int i = 0; i < m_symbolCount; i++)
      {
         if(m_symbols[i].symbol == symbol)
            return m_symbols[i].isActive;
      }
      return false;
   }

   //+------------------------------------------------------------------+
   //| Définir l'état actif d'un symbole                                |
   //+------------------------------------------------------------------+
   void SetSymbolActive(string symbol, bool active)
   {
      for(int i = 0; i < m_symbolCount; i++)
      {
         if(m_symbols[i].symbol == symbol)
         {
            m_symbols[i].isActive = active;
            Print("Symbole ", symbol, active ? " activé" : " désactivé");
            break;
         }
      }
   }

   //+------------------------------------------------------------------+
   //| Afficher l'état de tous les symboles                             |
   //+------------------------------------------------------------------+
   void PrintSymbolsStatus()
   {
      Print("=== État des symboles ===");
      for(int i = 0; i < m_symbolCount; i++)
      {
         Print(m_symbols[i].symbol,
               " - Actif: ", m_symbols[i].isActive ? "Oui" : "Non",
               " - Corrélation: ", DoubleToString(m_symbols[i].correlation, 2),
               " - Pertes consécutives: ", m_symbols[i].consecutiveLosses);
      }
      Print("=========================");
   }
};
