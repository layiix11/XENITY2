# XENITY2

Expert Advisor per **MetaTrader 5** su timeframe **M5**.

## Strategia

**XENITY2 M5 Pulse** combina trend, momentum e volatilità:

| Componente | Logica |
|------------|--------|
| **Trend** | EMA 8 / EMA 21 — crossover o allineamento |
| **Momentum** | RSI(14) — conferma direzione (>50 long, <50 short) |
| **Volatilità** | ATR(14) — filtra mercati piatti, SL/TP dinamici |
| **Risk** | Rischio % del balance, lot size automatico |
| **Trailing** | Stop trailing basato su ATR |

### Segnali

- **BUY**: EMA veloce incrocia sopra la lenta (o RSI attraversa 50 al rialzo con trend rialzista) + RSI tra 50 e 75
- **SELL**: EMA veloce incrocia sotto la lenta (o RSI attraversa 50 al ribasso con trend ribassista) + RSI tra 25 e 50

### Filtri

- Spread massimo configurabile
- Finestra oraria di trading (default 08:00–20:00 server)
- Un solo trade alla volta (opzionale)

## Installazione

1. Copia `MQL5/Experts/XENITY2_M5_EA.mq5` in:
   ```
   [MT5 Data Folder]/MQL5/Experts/
   ```
2. Apri **MetaEditor**, compila il file (F7)
3. In MT5: Navigator → Expert Advisors → trascina **XENITY2_M5_EA** sul grafico **M5**
4. Abilita **AutoTrading** (Ctrl+E)
5. Consenti trading algoritmico nelle opzioni dell'EA

## Parametri consigliati

| Simbolo | Note |
|---------|------|
| EURUSD, GBPUSD, XAUUSD | Testare prima su demo |
| `InpRiskPercent` | 0.5–1.0% per account conservativo |
| `InpMaxSpread` | Adattare al broker (es. 20–30 per major) |

## Backtest

1. Strategy Tester → seleziona **XENITY2_M5_EA**
2. Simbolo e periodo **M5**
3. Modello: *Every tick based on real ticks* (se disponibile)
4. Ottimizza `InpFastEMA`, `InpSlowEMA`, `InpSL_ATR_Mult`, `InpTP_ATR_Mult`

## Disclaimer

Questo EA è a scopo educativo. Il trading comporta rischio di perdita del capitale. Testare sempre su conto demo prima del live.
