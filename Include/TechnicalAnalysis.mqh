//+------------------------------------------------------------------+
//|                                          TechnicalAnalysis.mqh   |
//|                                   Professional Trading Solutions |
//|                         Module d'analyse technique sophistiquée  |
//+------------------------------------------------------------------+
#property copyright "Professional Trading Solutions"
#property link      ""
#property version   "1.00"

//+------------------------------------------------------------------+
//| Énumération des tendances                                         |
//+------------------------------------------------------------------+
enum ENUM_TREND_DIRECTION
{
   TREND_NONE = 0,      // Pas de tendance claire
   TREND_UP = 1,        // Tendance haussière
   TREND_DOWN = -1,     // Tendance baissière
   TREND_RANGING = 2    // Marché en range
};

//+------------------------------------------------------------------+
//| Énumération de la force du signal                                |
//+------------------------------------------------------------------+
enum ENUM_SIGNAL_STRENGTH
{
   SIGNAL_NONE = 0,     // Pas de signal
   SIGNAL_WEAK = 1,     // Signal faible
   SIGNAL_MEDIUM = 2,   // Signal moyen
   SIGNAL_STRONG = 3    // Signal fort
};

//+------------------------------------------------------------------+
//| Structure du signal de trading                                   |
//+------------------------------------------------------------------+
struct SignalData
{
   int direction;                // 1 pour achat, -1 pour vente, 0 pour neutre
   ENUM_SIGNAL_STRENGTH strength; // Force du signal
   double confidence;            // Niveau de confiance (0-100)
   double stopLoss;              // Suggestion de Stop Loss
   double takeProfit;            // Suggestion de Take Profit
   string description;           // Description du signal
};

//+------------------------------------------------------------------+
//| Classe d'analyse technique avancée                               |
//+------------------------------------------------------------------+
class CTechnicalAnalysis
{
private:
   string            m_symbol;
   ENUM_TIMEFRAMES   m_timeframe;
   ENUM_TIMEFRAMES   m_higherTimeframe;

   // Paramètres des indicateurs
   int               m_rsiPeriod;
   int               m_macdFast;
   int               m_macdSlow;
   int               m_macdSignal;
   int               m_bbPeriod;
   double            m_bbDeviation;
   int               m_adxPeriod;
   int               m_stochKPeriod;
   int               m_stochDPeriod;
   int               m_stochSlowing;

   // Handles des indicateurs
   int               m_handleRSI;
   int               m_handleMACD;
   int               m_handleBB;
   int               m_handleADX;
   int               m_handleStochastic;
   int               m_handleEMA20;
   int               m_handleEMA50;
   int               m_handleEMA200;
   int               m_handleATR;

   // Handles pour le timeframe supérieur
   int               m_handleRSI_H;
   int               m_handleEMA50_H;
   int               m_handleADX_H;

public:
   //+------------------------------------------------------------------+
   //| Constructeur                                                      |
   //+------------------------------------------------------------------+
   CTechnicalAnalysis(string symbol, ENUM_TIMEFRAMES timeframe)
   {
      m_symbol = symbol;
      m_timeframe = timeframe;

      // Définir le timeframe supérieur
      if(timeframe == PERIOD_M5) m_higherTimeframe = PERIOD_M15;
      else if(timeframe == PERIOD_M15) m_higherTimeframe = PERIOD_H1;
      else if(timeframe == PERIOD_H1) m_higherTimeframe = PERIOD_H4;
      else if(timeframe == PERIOD_H4) m_higherTimeframe = PERIOD_D1;
      else m_higherTimeframe = PERIOD_D1;

      // Paramètres par défaut
      m_rsiPeriod = 14;
      m_macdFast = 12;
      m_macdSlow = 26;
      m_macdSignal = 9;
      m_bbPeriod = 20;
      m_bbDeviation = 2.0;
      m_adxPeriod = 14;
      m_stochKPeriod = 5;
      m_stochDPeriod = 3;
      m_stochSlowing = 3;

      InitializeIndicators();
   }

   //+------------------------------------------------------------------+
   //| Destructeur                                                       |
   //+------------------------------------------------------------------+
   ~CTechnicalAnalysis()
   {
      ReleaseIndicators();
   }

   //+------------------------------------------------------------------+
   //| Initialiser les indicateurs                                      |
   //+------------------------------------------------------------------+
   bool InitializeIndicators()
   {
      // Indicateurs du timeframe principal
      m_handleRSI = iRSI(m_symbol, m_timeframe, m_rsiPeriod, PRICE_CLOSE);
      m_handleMACD = iMACD(m_symbol, m_timeframe, m_macdFast, m_macdSlow, m_macdSignal, PRICE_CLOSE);
      m_handleBB = iBands(m_symbol, m_timeframe, m_bbPeriod, 0, m_bbDeviation, PRICE_CLOSE);
      m_handleADX = iADX(m_symbol, m_timeframe, m_adxPeriod);
      m_handleStochastic = iStochastic(m_symbol, m_timeframe, m_stochKPeriod, m_stochDPeriod, m_stochSlowing, MODE_SMA, STO_LOWHIGH);
      m_handleEMA20 = iMA(m_symbol, m_timeframe, 20, 0, MODE_EMA, PRICE_CLOSE);
      m_handleEMA50 = iMA(m_symbol, m_timeframe, 50, 0, MODE_EMA, PRICE_CLOSE);
      m_handleEMA200 = iMA(m_symbol, m_timeframe, 200, 0, MODE_EMA, PRICE_CLOSE);
      m_handleATR = iATR(m_symbol, m_timeframe, 14);

      // Indicateurs du timeframe supérieur
      m_handleRSI_H = iRSI(m_symbol, m_higherTimeframe, m_rsiPeriod, PRICE_CLOSE);
      m_handleEMA50_H = iMA(m_symbol, m_higherTimeframe, 50, 0, MODE_EMA, PRICE_CLOSE);
      m_handleADX_H = iADX(m_symbol, m_higherTimeframe, m_adxPeriod);

      // Vérifier la validité des handles
      if(m_handleRSI == INVALID_HANDLE || m_handleMACD == INVALID_HANDLE ||
         m_handleBB == INVALID_HANDLE || m_handleADX == INVALID_HANDLE ||
         m_handleStochastic == INVALID_HANDLE || m_handleEMA20 == INVALID_HANDLE ||
         m_handleEMA50 == INVALID_HANDLE || m_handleEMA200 == INVALID_HANDLE ||
         m_handleATR == INVALID_HANDLE || m_handleRSI_H == INVALID_HANDLE ||
         m_handleEMA50_H == INVALID_HANDLE || m_handleADX_H == INVALID_HANDLE)
      {
         Print("Erreur lors de l'initialisation des indicateurs pour ", m_symbol);
         return false;
      }

      return true;
   }

   //+------------------------------------------------------------------+
   //| Libérer les handles des indicateurs                              |
   //+------------------------------------------------------------------+
   void ReleaseIndicators()
   {
      if(m_handleRSI != INVALID_HANDLE) IndicatorRelease(m_handleRSI);
      if(m_handleMACD != INVALID_HANDLE) IndicatorRelease(m_handleMACD);
      if(m_handleBB != INVALID_HANDLE) IndicatorRelease(m_handleBB);
      if(m_handleADX != INVALID_HANDLE) IndicatorRelease(m_handleADX);
      if(m_handleStochastic != INVALID_HANDLE) IndicatorRelease(m_handleStochastic);
      if(m_handleEMA20 != INVALID_HANDLE) IndicatorRelease(m_handleEMA20);
      if(m_handleEMA50 != INVALID_HANDLE) IndicatorRelease(m_handleEMA50);
      if(m_handleEMA200 != INVALID_HANDLE) IndicatorRelease(m_handleEMA200);
      if(m_handleATR != INVALID_HANDLE) IndicatorRelease(m_handleATR);
      if(m_handleRSI_H != INVALID_HANDLE) IndicatorRelease(m_handleRSI_H);
      if(m_handleEMA50_H != INVALID_HANDLE) IndicatorRelease(m_handleEMA50_H);
      if(m_handleADX_H != INVALID_HANDLE) IndicatorRelease(m_handleADX_H);
   }

   //+------------------------------------------------------------------+
   //| Analyser la tendance du marché                                   |
   //+------------------------------------------------------------------+
   ENUM_TREND_DIRECTION AnalyzeTrend()
   {
      double ema20[], ema50[], ema200[], adx[], adxH[];
      double close = iClose(m_symbol, m_timeframe, 0);

      ArraySetAsSeries(ema20, true);
      ArraySetAsSeries(ema50, true);
      ArraySetAsSeries(ema200, true);
      ArraySetAsSeries(adx, true);
      ArraySetAsSeries(adxH, true);

      if(CopyBuffer(m_handleEMA20, 0, 0, 3, ema20) < 3) return TREND_NONE;
      if(CopyBuffer(m_handleEMA50, 0, 0, 3, ema50) < 3) return TREND_NONE;
      if(CopyBuffer(m_handleEMA200, 0, 0, 3, ema200) < 3) return TREND_NONE;
      if(CopyBuffer(m_handleADX, 0, 0, 1, adx) < 1) return TREND_NONE;
      if(CopyBuffer(m_handleADX_H, 0, 0, 1, adxH) < 1) return TREND_NONE;

      double adxValue = adx[0];
      double adxValueH = adxH[0];

      // Vérifier si le marché est en range (ADX faible)
      if(adxValue < 20 && adxValueH < 25)
         return TREND_RANGING;

      // Tendance haussière forte
      if(ema20[0] > ema50[0] && ema50[0] > ema200[0] &&
         close > ema20[0] && adxValue > 25)
         return TREND_UP;

      // Tendance baissière forte
      if(ema20[0] < ema50[0] && ema50[0] < ema200[0] &&
         close < ema20[0] && adxValue > 25)
         return TREND_DOWN;

      return TREND_NONE;
   }

   //+------------------------------------------------------------------+
   //| Générer un signal de trading                                     |
   //+------------------------------------------------------------------+
   SignalData GenerateSignal()
   {
      SignalData signal;
      signal.direction = 0;
      signal.strength = SIGNAL_NONE;
      signal.confidence = 0;
      signal.stopLoss = 0;
      signal.takeProfit = 0;
      signal.description = "";

      // Récupérer les valeurs des indicateurs
      double rsi[], rsiH[], macd[], macdSignal[], bbUpper[], bbMiddle[], bbLower[];
      double stochMain[], stochSignal[], ema50H[], atr[];

      ArraySetAsSeries(rsi, true);
      ArraySetAsSeries(rsiH, true);
      ArraySetAsSeries(macd, true);
      ArraySetAsSeries(macdSignal, true);
      ArraySetAsSeries(bbUpper, true);
      ArraySetAsSeries(bbMiddle, true);
      ArraySetAsSeries(bbLower, true);
      ArraySetAsSeries(stochMain, true);
      ArraySetAsSeries(stochSignal, true);
      ArraySetAsSeries(ema50H, true);
      ArraySetAsSeries(atr, true);

      if(CopyBuffer(m_handleRSI, 0, 0, 3, rsi) < 3) return signal;
      if(CopyBuffer(m_handleRSI_H, 0, 0, 2, rsiH) < 2) return signal;
      if(CopyBuffer(m_handleMACD, 0, 0, 3, macd) < 3) return signal;
      if(CopyBuffer(m_handleMACD, 1, 0, 3, macdSignal) < 3) return signal;
      if(CopyBuffer(m_handleBB, 1, 0, 2, bbUpper) < 2) return signal;
      if(CopyBuffer(m_handleBB, 0, 0, 2, bbMiddle) < 2) return signal;
      if(CopyBuffer(m_handleBB, 2, 0, 2, bbLower) < 2) return signal;
      if(CopyBuffer(m_handleStochastic, 0, 0, 3, stochMain) < 3) return signal;
      if(CopyBuffer(m_handleStochastic, 1, 0, 3, stochSignal) < 3) return signal;
      if(CopyBuffer(m_handleEMA50_H, 0, 0, 1, ema50H) < 1) return signal;
      if(CopyBuffer(m_handleATR, 0, 0, 1, atr) < 1) return signal;

      double close = iClose(m_symbol, m_timeframe, 0);
      double ask = SymbolInfoDouble(m_symbol, SYMBOL_ASK);
      double bid = SymbolInfoDouble(m_symbol, SYMBOL_BID);

      // Analyser la tendance
      ENUM_TREND_DIRECTION trend = AnalyzeTrend();

      // Compter les signaux d'achat et de vente
      int buySignals = 0;
      int sellSignals = 0;

      // 1. RSI
      if(rsi[0] < 30 && rsi[1] < rsi[0]) buySignals++;
      if(rsi[0] > 70 && rsi[1] > rsi[0]) sellSignals++;

      // Confirmation RSI timeframe supérieur
      if(rsiH[0] < 40) buySignals++;
      if(rsiH[0] > 60) sellSignals++;

      // 2. MACD
      if(macd[0] > macdSignal[0] && macd[1] <= macdSignal[1]) buySignals += 2;
      if(macd[0] < macdSignal[0] && macd[1] >= macdSignal[1]) sellSignals += 2;

      // 3. Bollinger Bands
      if(close < bbLower[0] && close > bbLower[1]) buySignals++;
      if(close > bbUpper[0] && close < bbUpper[1]) sellSignals++;

      // 4. Stochastique
      if(stochMain[0] < 20 && stochMain[0] > stochSignal[0] && stochMain[1] <= stochSignal[1]) buySignals++;
      if(stochMain[0] > 80 && stochMain[0] < stochSignal[0] && stochMain[1] >= stochSignal[1]) sellSignals++;

      // 5. Tendance du timeframe supérieur
      if(close > ema50H[0]) buySignals++;
      if(close < ema50H[0]) sellSignals++;

      // 6. Tendance générale
      if(trend == TREND_UP) buySignals += 2;
      if(trend == TREND_DOWN) sellSignals += 2;

      // Éviter de trader en range sans signal fort
      if(trend == TREND_RANGING && buySignals < 5 && sellSignals < 5)
         return signal;

      // Calculer le Stop Loss et Take Profit basés sur l'ATR
      double atrValue = atr[0];
      double point = SymbolInfoDouble(m_symbol, SYMBOL_POINT);
      int digits = (int)SymbolInfoInteger(m_symbol, SYMBOL_DIGITS);

      // Déterminer le signal
      if(buySignals >= 5 && buySignals > sellSignals)
      {
         signal.direction = 1;
         signal.stopLoss = NormalizeDouble(ask - (2.5 * atrValue), digits);
         signal.takeProfit = NormalizeDouble(ask + (3.5 * atrValue), digits);
         signal.description = "Signal d'achat : " + IntegerToString(buySignals) + " confirmations";

         if(buySignals >= 7) signal.strength = SIGNAL_STRONG;
         else if(buySignals >= 6) signal.strength = SIGNAL_MEDIUM;
         else signal.strength = SIGNAL_WEAK;

         signal.confidence = MathMin(buySignals * 10.0, 95.0);
      }
      else if(sellSignals >= 5 && sellSignals > buySignals)
      {
         signal.direction = -1;
         signal.stopLoss = NormalizeDouble(bid + (2.5 * atrValue), digits);
         signal.takeProfit = NormalizeDouble(bid - (3.5 * atrValue), digits);
         signal.description = "Signal de vente : " + IntegerToString(sellSignals) + " confirmations";

         if(sellSignals >= 7) signal.strength = SIGNAL_STRONG;
         else if(sellSignals >= 6) signal.strength = SIGNAL_MEDIUM;
         else signal.strength = SIGNAL_WEAK;

         signal.confidence = MathMin(sellSignals * 10.0, 95.0);
      }

      return signal;
   }

   //+------------------------------------------------------------------+
   //| Obtenir l'ATR actuel                                             |
   //+------------------------------------------------------------------+
   double GetATR()
   {
      double atr[];
      ArraySetAsSeries(atr, true);
      if(CopyBuffer(m_handleATR, 0, 0, 1, atr) < 1)
         return 0;
      return atr[0];
   }

   //+------------------------------------------------------------------+
   //| Vérifier si les conditions de volatilité sont acceptables        |
   //+------------------------------------------------------------------+
   bool IsVolatilityAcceptable()
   {
      double atr = GetATR();
      double price = SymbolInfoDouble(m_symbol, SYMBOL_BID);

      if(atr == 0 || price == 0) return false;

      // Volatilité en pourcentage
      double volatilityPercent = (atr / price) * 100.0;

      // Accepter une volatilité entre 0.1% et 3%
      return (volatilityPercent >= 0.1 && volatilityPercent <= 3.0);
   }
};
