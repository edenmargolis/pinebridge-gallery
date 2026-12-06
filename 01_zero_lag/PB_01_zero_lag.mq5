//+------------------------------------------------------------------+
//| PB_01_zero_lag.mq5 - Zero-Lag MA Trend Levels [ChartPrime],      |
//| translated from Pine Script v5 by PineBridge                     |
//| (blueprint sections 12, 18 and 19).                              |
//|                                                                  |
//| The Pine source's notice and credit, kept as written:            |
//|   This Pine Script™ code is subject to the terms of the Mozilla  |
//|   Public License 2.0 at https://mozilla.org/MPL/2.0/             |
//|   © ChartPrime                                                   |
//| This translation is a derived work under the same licence,       |
//| MPL-2.0. Source: experiments/01_zero_lag/source.pine.            |
//|                                                                  |
//| Pine -> MQL5 line map                                            |
//|   5 indicator(..., overlay = true)   -> indicator_chart_window   |
//|  10 length = input.int(15)           -> InpLength                |
//|  11 show_levl = input.bool(true)     -> InpShowLevl              |
//|  14 up = input.color(#30d453)        -> InpUp                    |
//|  15 dn = input.color(#4043f1)        -> InpDn                    |
//|  17 var box1 = box(na)               -> g_box1_top, g_box1_bot   |
//|  18 atr = ta.atr(200)                -> g_atr_18                 |
//|  24 emaValue = ta.ema(close, length) -> g_ema_24                 |
//|  25 correction = close + (close - emaValue)                      |
//|  26 zlma = ta.ema(correction, length)-> g_ema_26                 |
//|  28 signalUp = ta.crossover(...)     -> g_xover_28               |
//|  29 signalDn = ta.crossunder(...)    -> g_xunder_29              |
//|  32 zlma_color (reads zlma[3])       -> g_ema_26[3]              |
//|  33 ema_col                          -> colour index             |
//|  40 plot(zlma, color = zlma_color)   -> PB_Plot(0, ...)          |
//|  41 plot(emaValue, color = ema_col)  -> PB_Plot(1, ...)          |
//|  42 fill(...)                        -> dropped (drawing)        |
//|  45-53 method draw_box -> box.new    -> the box's top and bottom |
//|  56 if show_levl                     -> if(InpShowLevl)          |
//|  57 check_signals (read as [1])      -> g_check_signals_57       |
//|  59-63 switch: new box on a signal   -> g_box1_top, g_box1_bot   |
//|  64-67 switch: box1.set_right(...)   -> dropped (drawing); its   |
//|        reset arm is kept                                         |
//|  68-74 switch: the label signals     -> lbl_dn, lbl_up           |
//|  70 ta.crossunder(high, bottom)      -> g_xunder_70              |
//|  71 label.new(..., "▼")              -> REF_SIG_lbl_dn           |
//|  73 ta.crossover(low, top)           -> g_xover_73 (review: runs |
//|        only when line 70's arm is false, as in Pine)             |
//|  74 label.new(..., "▲")              -> REF_SIG_lbl_up           |
//|  77-78 plotshape(...)                -> dropped (drawing)        |
//|                                                                  |
//| Review (section 12):                                             |
//|  - Line 73's ta.crossover sits in the second arm of a switch, so |
//|    Pine calls it only on bars where line 70's arm is false. It   |
//|    stays there; its history is the bars it ran on.               |
//|  - v5 evaluates every operand of `and` (section 21), so each     |
//|    operand on lines 70 and 73 is computed into a variable first. |
//|  - The box is a drawing whose top and bottom the logic reads     |
//|    (errata E9): kept as two plain values, na until the first     |
//|    signal. Its text, colours and right edge are not drawn.       |
//|                                                                  |
//| Certified: the PB_COLUMNS values and signals, on closed bars.    |
//| Drawn as best effort, never certified: the ZLMA and EMA lines.   |
//| Dropped: the fill, the boxes, the labels and the diamonds.       |
//+------------------------------------------------------------------+

//--- <PB_PLOTS>
#property indicator_chart_window
#define PB_PLOT_COUNT 2

//--- Fixed: PineLib and the buffer layout. MT5 reads #property lines only in this file, so these
//--- two stay here rather than in the include.
#include <PineBridge\PineIndicatorHead.mqh>
#property indicator_buffers (PB_HIDDEN_PLOTS + 2 * PB_PLOT_COUNT)
#property indicator_plots   (PB_HIDDEN_PLOTS + PB_PLOT_COUNT)

//--- <PB_INPUTS>
input int   InpLength   = 15;             // Length
input bool  InpShowLevl = true;           // Trend Levels
input group "Colors"
input color InpUp       = C'48,212,83';   // +
input color InpDn       = C'64,67,241';   // -

//--- <PB_GLOBALS>
PineATR        g_atr_18;
PineEMA        g_ema_24;
PineEMA        g_ema_26;
PineCrossover  g_xover_28;
PineCrossunder g_xunder_29;
PineCrossunder g_xunder_70;
PineCrossover  g_xover_73;
PineSeries     g_check_signals_57;        // check_signals, read as check_signals[1]
double         g_box1_top;                // var box1: the top and bottom the logic reads
double         g_box1_bot;
string PB_COLUMNS = "REF_ema,REF_zlma,REF_atr,REF_box_top,REF_box_bot,REF_SIG_up,REF_SIG_dn,REF_SIG_lbl_dn,REF_SIG_lbl_up";

//--- <PB_INIT>
void PB_Init()
  {
   g_atr_18.Init(200);
   g_ema_24.Init(InpLength);
   g_ema_26.Init(InpLength);
   g_xover_28.Init();
   g_xunder_29.Init();
   g_xunder_70.Init();
   g_xover_73.Init();
   g_check_signals_57.Init(2);
   g_box1_top = PineNa();                 // box(na)
   g_box1_bot = PineNa();
  }

void PB_PlotsInit()
  {
   PB_PlotSetup(0, "zlma", 1);
   PB_PlotColor(0, 0, InpUp);
   PB_PlotColor(0, 1, InpDn);
   PB_PlotSetup(1, "emaValue", 1);
   PB_PlotColor(1, 0, InpUp);
   PB_PlotColor(1, 1, InpDn);
  }

//--- <PB_ONBAR>
void PB_OnBar(const PineBar &bar, double &out[])
  {
   double atr        = g_atr_18.Update(bar);                          // 18
   double emaValue   = g_ema_24.Update(bar.close);                    // 24
   double correction = bar.close + (bar.close - emaValue);            // 25
   double zlma       = g_ema_26.Update(correction);                   // 26
   bool   signalUp   = g_xover_28.Update(zlma, emaValue);             // 28
   bool   signalDn   = g_xunder_29.Update(zlma, emaValue);            // 29
   int    zlma_color = zlma > g_ema_26[3] ? 0 : (zlma < g_ema_26[3] ? 1 : -1);   // 32: up, dn, na
   int    ema_col    = emaValue < zlma ? 0 : 1;                       // 33: up, dn
   PB_Plot(0, zlma, zlma_color);                                      // 40
   PB_Plot(1, emaValue, ema_col);                                     // 41

   bool lbl_dn = false;
   bool lbl_up = false;
   if(InpShowLevl)                                                    // 56
     {
      bool check_signals = signalUp || signalDn;                      // 57
      g_check_signals_57.NewBar(check_signals ? 1.0 : 0.0);
      if(signalUp)                                                    // 61: up.draw_box(zlma, zlma - atr, close)
        {
         g_box1_top = zlma;
         g_box1_bot = zlma - atr;
        }
      else
         if(signalDn)                                                 // 63: dn.draw_box(zlma + atr, zlma, close)
           {
            g_box1_top = zlma + atr;
            g_box1_bot = zlma;
           }
      if(!(!signalUp || !signalDn))                                   // 66-67: the arm that resets box1
        {
         g_box1_top = PineNa();
         g_box1_bot = PineNa();
        }
      bool dn_cross = g_xunder_70.Update(bar.high, g_box1_bot);       // 70
      bool dn_prev  = !pine_bool(g_check_signals_57[1]);
      bool dn_now   = !check_signals;
      bool dn_trend = emaValue > zlma;
      if(dn_cross && dn_prev && dn_now && dn_trend)
         lbl_dn = true;                                               // 71: label "▼"
      else
        {
         bool up_cross = g_xover_73.Update(bar.low, g_box1_top);      // 73 (review: only when 70 is false)
         bool up_now   = !check_signals;
         bool up_prev  = !pine_bool(g_check_signals_57[1]);
         bool up_trend = emaValue < zlma;
         if(up_cross && up_now && up_prev && up_trend)
            lbl_up = true;                                            // 74: label "▲"
        }
     }

   out[0] = emaValue;
   out[1] = zlma;
   out[2] = atr;
   out[3] = g_box1_top;
   out[4] = g_box1_bot;
   out[5] = signalUp ? 1.0 : 0.0;
   out[6] = signalDn ? 1.0 : 0.0;
   out[7] = lbl_dn ? 1.0 : 0.0;
   out[8] = lbl_up ? 1.0 : 0.0;
  }

//--- Fixed: OnInit and OnCalculate.
#include <PineBridge\PineIndicatorMain.mqh>
//+------------------------------------------------------------------+
