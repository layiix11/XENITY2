//+------------------------------------------------------------------+
//|                                              XENITY2_M5_EA.mq5   |
//|                        XENITY2 - EMA + RSI + ATR (M5 timeframe)  |
//+------------------------------------------------------------------+
#property copyright "XENITY2"
#property version   "1.00"
#property description "Expert Advisor M5: crossover EMA, filtro RSI, SL/TP dinamici ATR"

#include <Trade/Trade.mqh>

//--- Input: strategia
input group "=== Strategia ==="
input int      InpFastEMA        = 8;          // EMA veloce
input int      InpSlowEMA        = 21;         // EMA lenta
input int      InpRSIPeriod      = 14;         // Periodo RSI
input double   InpRSIBuyLevel    = 50.0;       // RSI minimo per BUY
input double   InpRSISellLevel   = 50.0;       // RSI massimo per SELL
input int      InpATRPeriod      = 14;         // Periodo ATR
input double   InpMinATRPoints   = 5.0;        // ATR minimo (punti) per operare

//--- Input: gestione rischio
input group "=== Risk Management ==="
input double   InpRiskPercent    = 1.0;        // Rischio per trade (% balance)
input double   InpSL_ATR_Mult    = 1.5;        // Stop Loss (moltiplicatore ATR)
input double   InpTP_ATR_Mult    = 2.5;        // Take Profit (moltiplicatore ATR)
input bool     InpUseTrailing    = true;       // Trailing stop attivo
input double   InpTrailATR_Mult  = 1.0;        // Trailing stop (moltiplicatore ATR)
input int      InpMaxSpread      = 30;         // Spread massimo (punti)

//--- Input: filtri operativi
input group "=== Filtri ==="
input bool     InpOneTradeOnly   = true;       // Un solo trade alla volta
input int      InpStartHour      = 8;          // Ora inizio trading (server)
input int      InpEndHour        = 20;         // Ora fine trading (server)
input ulong    InpMagicNumber    = 20250616;   // Magic number

//--- Variabili globali
CTrade         trade;
int            handleFastEMA;
int            handleSlowEMA;
int            handleRSI;
int            handleATR;
datetime       lastBarTime = 0;

//+------------------------------------------------------------------+
int OnInit()
{
   if(InpFastEMA >= InpSlowEMA)
   {
      Print("Errore: EMA veloce deve essere < EMA lenta");
      return INIT_PARAMETERS_INCORRECT;
   }

   if(InpRiskPercent <= 0.0 || InpRiskPercent > 10.0)
   {
      Print("Errore: rischio deve essere tra 0 e 10%");
      return INIT_PARAMETERS_INCORRECT;
   }

   handleFastEMA = iMA(_Symbol, PERIOD_M5, InpFastEMA, 0, MODE_EMA, PRICE_CLOSE);
   handleSlowEMA = iMA(_Symbol, PERIOD_M5, InpSlowEMA, 0, MODE_EMA, PRICE_CLOSE);
   handleRSI     = iRSI(_Symbol, PERIOD_M5, InpRSIPeriod, PRICE_CLOSE);
   handleATR     = iATR(_Symbol, PERIOD_M5, InpATRPeriod);

   if(handleFastEMA == INVALID_HANDLE || handleSlowEMA == INVALID_HANDLE ||
      handleRSI == INVALID_HANDLE || handleATR == INVALID_HANDLE)
   {
      Print("Errore creazione indicatori");
      return INIT_FAILED;
   }

   trade.SetExpertMagicNumber(InpMagicNumber);
   trade.SetDeviationInPoints(20);
   trade.SetTypeFillingBySymbol(_Symbol);

   Print("XENITY2 M5 EA avviato su ", _Symbol);
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   IndicatorRelease(handleFastEMA);
   IndicatorRelease(handleSlowEMA);
   IndicatorRelease(handleRSI);
   IndicatorRelease(handleATR);
}

//+------------------------------------------------------------------+
void OnTick()
{
   if(!IsNewBar())
      return;

   if(InpUseTrailing)
      ManageTrailingStop();

   if(!IsTradingAllowed())
      return;

   if(InpOneTradeOnly && HasOpenPosition())
      return;

   double fastEMA[], slowEMA[], rsi[], atr[];
   ArraySetAsSeries(fastEMA, true);
   ArraySetAsSeries(slowEMA, true);
   ArraySetAsSeries(rsi, true);
   ArraySetAsSeries(atr, true);

   if(CopyBuffer(handleFastEMA, 0, 1, 3, fastEMA) < 3) return;
   if(CopyBuffer(handleSlowEMA, 0, 1, 3, slowEMA) < 3) return;
   if(CopyBuffer(handleRSI, 0, 1, 3, rsi) < 3) return;
   if(CopyBuffer(handleATR, 0, 1, 2, atr) < 2) return;

   double atrValue = atr[0];
   if(atrValue < InpMinATRPoints * _Point)
      return;

   bool emaBullish     = fastEMA[0] > slowEMA[0];
   bool emaBearish     = fastEMA[0] < slowEMA[0];
   bool emaCrossUp     = fastEMA[1] <= slowEMA[1] && fastEMA[0] > slowEMA[0];
   bool emaCrossDown   = fastEMA[1] >= slowEMA[1] && fastEMA[0] < slowEMA[0];
   bool rsiBuyOk       = rsi[0] > InpRSIBuyLevel && rsi[0] < 75.0;
   bool rsiSellOk      = rsi[0] < InpRSISellLevel && rsi[0] > 25.0;

   double slDist = atrValue * InpSL_ATR_Mult;
   double tpDist = atrValue * InpTP_ATR_Mult;

   if((emaCrossUp || (emaBullish && rsi[1] <= InpRSIBuyLevel && rsi[0] > InpRSIBuyLevel)) && rsiBuyOk)
   {
      double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      double sl  = NormalizeDouble(ask - slDist, _Digits);
      double tp  = NormalizeDouble(ask + tpDist, _Digits);
      double lots = CalculateLotSize(slDist);

      if(lots > 0.0)
         trade.Buy(lots, _Symbol, ask, sl, tp, "XENITY2 BUY");
   }
   else if((emaCrossDown || (emaBearish && rsi[1] >= InpRSISellLevel && rsi[0] < InpRSISellLevel)) && rsiSellOk)
   {
      double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
      double sl  = NormalizeDouble(bid + slDist, _Digits);
      double tp  = NormalizeDouble(bid - tpDist, _Digits);
      double lots = CalculateLotSize(slDist);

      if(lots > 0.0)
         trade.Sell(lots, _Symbol, bid, sl, tp, "XENITY2 SELL");
   }
}

//+------------------------------------------------------------------+
bool IsNewBar()
{
   datetime currentBar = iTime(_Symbol, PERIOD_M5, 0);
   if(currentBar == lastBarTime)
      return false;
   lastBarTime = currentBar;
   return true;
}

//+------------------------------------------------------------------+
bool IsTradingAllowed()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);

   if(dt.hour < InpStartHour || dt.hour >= InpEndHour)
      return false;

   long spread = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);
   if(spread > InpMaxSpread)
      return false;

   if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
      return false;

   if(!MQLInfoInteger(MQL_TRADE_ALLOWED))
      return false;

   return true;
}

//+------------------------------------------------------------------+
bool HasOpenPosition()
{
   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;
      if(PositionGetString(POSITION_SYMBOL) == _Symbol &&
         PositionGetInteger(POSITION_MAGIC) == (long)InpMagicNumber)
         return true;
   }
   return false;
}

//+------------------------------------------------------------------+
double CalculateLotSize(double slDistance)
{
   if(slDistance <= 0.0)
      return 0.0;

   double balance    = AccountInfoDouble(ACCOUNT_BALANCE);
   double riskAmount = balance * InpRiskPercent / 100.0;

   double tickValue  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
   double tickSize   = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);

   if(tickValue <= 0.0 || tickSize <= 0.0)
      return 0.0;

   double slTicks = slDistance / tickSize;
   double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);
   double minLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
   double maxLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);

   double lots = riskAmount / (slTicks * tickValue);
   lots = MathFloor(lots / lotStep) * lotStep;
   lots = MathMax(minLot, MathMin(maxLot, lots));

   return NormalizeDouble(lots, 2);
}

//+------------------------------------------------------------------+
void ManageTrailingStop()
{
   double atr[];
   ArraySetAsSeries(atr, true);
   if(CopyBuffer(handleATR, 0, 0, 1, atr) < 1)
      return;

   double trailDist = atr[0] * InpTrailATR_Mult;

   for(int i = PositionsTotal() - 1; i >= 0; i--)
   {
      ulong ticket = PositionGetTicket(i);
      if(ticket == 0)
         continue;

      if(PositionGetString(POSITION_SYMBOL) != _Symbol)
         continue;
      if(PositionGetInteger(POSITION_MAGIC) != (long)InpMagicNumber)
         continue;

      ENUM_POSITION_TYPE type = (ENUM_POSITION_TYPE)PositionGetInteger(POSITION_TYPE);
      double currentSL = PositionGetDouble(POSITION_SL);
      double currentTP = PositionGetDouble(POSITION_TP);

      if(type == POSITION_TYPE_BUY)
      {
         double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
         double newSL = NormalizeDouble(bid - trailDist, _Digits);
         if(newSL > currentSL + _Point)
            trade.PositionModify(ticket, newSL, currentTP);
      }
      else if(type == POSITION_TYPE_SELL)
      {
         double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
         double newSL = NormalizeDouble(ask + trailDist, _Digits);
         if(currentSL == 0.0 || newSL < currentSL - _Point)
            trade.PositionModify(ticket, newSL, currentTP);
      }
   }
}

//+------------------------------------------------------------------+
