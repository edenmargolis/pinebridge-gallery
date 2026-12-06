//+------------------------------------------------------------------+
//| PB_02_sr_channels.mq5 - Support Resistance Channels,             |
//| translated from Pine Script v6 by PineBridge                     |
//| (blueprint sections 12, 18 and 19).                              |
//|                                                                  |
//| The Pine source's notice and credit, kept as written:            |
//|   This source code is subject to the terms of the Mozilla Public |
//|   License 2.0 at https://mozilla.org/MPL/2.0/                    |
//|   © LonesomeTheBlue                                              |
//| This translation is a derived work under the same licence,       |
//| MPL-2.0. Source: experiments/02_sr_channels/source.pine.         |
//|                                                                  |
//| Pine -> MQL5 line map                                            |
//|   5 indicator(..., overlay = true)   -> indicator_chart_window   |
//|   6 prd = input.int(10, 4 to 30)     -> InpPrd                   |
//|   7 ppsrc = input.string('High/Low') -> InpPpsrc                 |
//|   8 ChannelW = input.int(5, 1 to 8)  -> InpChannelW              |
//|   9 minstrength = input.int(1)       -> InpMinStrength           |
//|  10 maxnumsr = input.int(6) - 1      -> InpMaxNumSr, maxnumsr    |
//|  11 loopback = input.int(290)        -> InpLoopback              |
//|  12-16 colours, showpp, showsrbroken -> dropped: they only style |
//|        the boxes and shapes, which are not drawn                 |
//|  17-22 the two MA inputs             -> InpMa1*, InpMa2*         |
//|  24 ma1 = ... ta.sma / ta.ema        -> g_sma_24 / g_ema_24      |
//|  25 ma2 = ... ta.sma / ta.ema        -> g_sma_25 / g_ema_25      |
//|  27-28 plot(ma1), plot(ma2)          -> PB_Plot(0), PB_Plot(1)   |
//|  31-32 src1, src2                    -> src1, src2               |
//|  33 ph = ta.pivothigh(src1, prd, prd)-> g_pivothigh_33           |
//|  34 pl = ta.pivotlow(src2, prd, prd) -> g_pivotlow_34            |
//|  37-38 plotshape(...)                -> dropped (drawing)        |
//|  41 prdhighest = ta.highest(300)     -> g_highest_41             |
//|  42 prdlowest = ta.lowest(300)       -> g_lowest_42              |
//|  43 cwidth = ... / 100               -> pine_div                 |
//|  46-47 var pivotvals, pivotlocs      -> g_pivotvals, g_pivotlocs |
//|  48-56 keep new pivots, drop old     -> ArrUnshift, ArrPop       |
//|  59-76 get_sr_vals(ind)              -> GetSrVals()              |
//|  79 var suportresistance (20 zeros)  -> g_sr[20]                 |
//|  80-86 changeit(x, y)                -> ChangeIt()               |
//|  88-143 rebuild and sort the channels-> the second pivot block   |
//| 104 high[y], low[y]                  -> g_high_hist, g_low_hist  |
//| 141 tmp = array.get(stren, y)        -> dropped: never read      |
//| 146-167 get_level, get_color, boxes  -> dropped (drawings only)  |
//| 169-187 resistancebroken,            -> REF_SIG_res_broken,      |
//|         supportbroken                   REF_SIG_sup_broken       |
//| 182 close[1]                         -> g_close_hist[1]          |
//| 189-192 alertcondition, plotshape    -> dropped (alerts, shapes) |
//|                                                                  |
//| Review (section 12):                                             |
//|  - Line 51 counts down (`size - 1 to 0 by 1`): Pine moves the    |
//|    counter toward `to` whatever the step's sign. Every Pine for  |
//|    loop uses pine_for_step; calibration's REF_for_down_* columns |
//|    test the rule against TradingView (errata E26).               |
//|  - ta.pivothigh and ta.pivotlow are new PineLib classes,         |
//|    calibrated by REF_pivothigh10 and REF_pivotlow10, the same    |
//|    calls as lines 33-34 at the default inputs (errata E26).      |
//|  - Arrays, loops and the two user functions are translated by    |
//|    hand (errata E9): MQL5 arrays, unshift and pop as helpers.    |
//|  - Lines 138-143 copy stren[x] into stren[y] but never write     |
//|    stren[x], so the sort is not a true swap. Kept as written.    |
//|  - The channel tests compare prices exactly (high[y] <= h, close |
//|    <= level). The levels are pivot prices, so both sides compare |
//|    the same imported doubles.                                    |
//|  - The suportresistance levels are 0 where the script holds no   |
//|    channel; they are logged as 0, as the script stores them.     |
//|                                                                  |
//| Certified: the PB_COLUMNS values and signals, on closed bars.    |
//| Drawn as best effort, never certified: the two MA lines (off by  |
//| default).                                                        |
//| Dropped: the channel boxes, the pivot labels, the triangles and  |
//| the alert conditions.                                            |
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
enum PB_PPSRC
  {
   PPSRC_HIGH_LOW,                         // High/Low
   PPSRC_CLOSE_OPEN                        // Close/Open
  };
enum PB_MATYPE
  {
   MATYPE_SMA,                             // SMA
   MATYPE_EMA                              // EMA
  };
input group "Settings 🔨"
input int       InpPrd         = 10;              // Pivot Period (4 to 30)
input PB_PPSRC  InpPpsrc       = PPSRC_HIGH_LOW;  // Source
input int       InpChannelW    = 5;               // Maximum Channel Width % (1 to 8)
input int       InpMinStrength = 1;               // Minimum Strength (at least 1)
input int       InpMaxNumSr    = 6;               // Maximum Number of S/R (1 to 10)
input int       InpLoopback    = 290;             // Loopback Period (100 to 400)
input group "Moving averages"
input bool      InpMa1En       = false;           // MA 1
input int       InpMa1Len      = 50;              // MA 1 length
input PB_MATYPE InpMa1Type     = MATYPE_SMA;      // MA 1 type
input bool      InpMa2En       = false;           // MA 2
input int       InpMa2Len      = 200;             // MA 2 length
input PB_MATYPE InpMa2Type     = MATYPE_SMA;      // MA 2 type

//--- <PB_GLOBALS>
PineSMA        g_sma_24;
PineEMA        g_ema_24;
PineSMA        g_sma_25;
PineEMA        g_ema_25;
PinePivotHigh  g_pivothigh_33;
PinePivotLow   g_pivotlow_34;
PineHighest    g_highest_41;
PineLowest     g_lowest_42;
PineSeries     g_high_hist;                // high[y], y up to loopback (line 104)
PineSeries     g_low_hist;                 // low[y]
PineSeries     g_close_hist;               // close[1] (line 182)
double         g_pivotvals[];              // var pivotvals = array.new_float(0)
double         g_pivotlocs[];              // var pivotlocs = array.new_float(0)
double         g_sr[20];                   // var suportresistance = array.new_float(20, 0)
string PB_COLUMNS = "REF_sr0_hi,REF_sr0_lo,REF_sr1_hi,REF_sr1_lo,REF_sr2_hi,REF_sr2_lo,REF_sr3_hi,REF_sr3_lo,REF_sr4_hi,REF_sr4_lo,REF_sr5_hi,REF_sr5_lo,REF_SIG_res_broken,REF_SIG_sup_broken";

//--- Pine rejects an input outside its minval and maxval; MT5 can't, so the run stops instead.
void CheckInput(const string title, const int v, const int lo, const int hi)
  {
   if(v < lo || v > hi)
      PineFail(StringFormat("input %s = %d: Pine allows %d to %d", title, v, lo, hi));
  }

//--- array.unshift and array.pop on a float array.
void ArrUnshift(double &a[], const double v)
  {
   int n = ArraySize(a);
   ArrayResize(a, n + 1, 64);
   for(int i = n; i > 0; i--)
      a[i] = a[i - 1];
   a[0] = v;
  }

void ArrPop(double &a[])
  {
   ArrayResize(a, ArraySize(a) - 1, 64);
  }

void ArrPush(double &a[], const double v)
  {
   int n = ArraySize(a);
   ArrayResize(a, n + 1, 64);
   a[n] = v;
  }

//--- 59-76 get_sr_vals(ind) => [hi, lo, numpp]
void GetSrVals(const int ind, const double cwidth, double &hi, double &lo, double &numpp)
  {
   lo = g_pivotvals[ind];                                               // 60
   hi = lo;                                                             // 61
   int n = 0;                                                           // 62
   int last = ArraySize(g_pivotvals) - 1;
   for(int y = 0, st = pine_for_step(0, last, 1); pine_for_more(y, last, st); y += st)   // 63
     {
      double cpp = g_pivotvals[y];                                      // 64
      double wdth = cpp <= hi ? hi - cpp : cpp - lo;                    // 65
      if(wdth <= cwidth)                                                // 66: false while cwidth is na
        {
         if(cpp <= hi)                                                  // 67
            lo = MathMin(lo, cpp);                                      // 68
         else
            hi = MathMax(hi, cpp);                                      // 71
         n = n + 20;                                                    // 74
        }
     }
   numpp = n;                                                           // 76
  }

//--- 80-86 changeit(x, y): swap channel x and channel y in suportresistance.
void ChangeIt(const int x, const int y)
  {
   double tmp = g_sr[y * 2];                                            // 81
   g_sr[y * 2] = g_sr[x * 2];                                           // 82
   g_sr[x * 2] = tmp;                                                   // 83
   tmp = g_sr[y * 2 + 1];                                               // 84
   g_sr[y * 2 + 1] = g_sr[x * 2 + 1];                                   // 85
   g_sr[x * 2 + 1] = tmp;                                               // 86
  }

//--- <PB_INIT>
void PB_Init()
  {
   CheckInput("Pivot Period", InpPrd, 4, 30);
   CheckInput("Maximum Channel Width %", InpChannelW, 1, 8);
   CheckInput("Minimum Strength", InpMinStrength, 1, INT_MAX);
   CheckInput("Maximum Number of S/R", InpMaxNumSr, 1, 10);
   CheckInput("Loopback Period", InpLoopback, 100, 400);
   if(InpMa1En)                            // Pine never runs a disabled MA, so its length can't fail
     {
      g_sma_24.Init(InpMa1Len);
      g_ema_24.Init(InpMa1Len);
     }
   if(InpMa2En)
     {
      g_sma_25.Init(InpMa2Len);
      g_ema_25.Init(InpMa2Len);
     }
   g_pivothigh_33.Init(InpPrd, InpPrd);
   g_pivotlow_34.Init(InpPrd, InpPrd);
   g_highest_41.Init(300);
   g_lowest_42.Init(300);
   g_high_hist.Init(MathMax(InpLoopback, 0) + 1);
   g_low_hist.Init(MathMax(InpLoopback, 0) + 1);
   g_close_hist.Init(2);
   ArrayResize(g_pivotvals, 0, 64);
   ArrayResize(g_pivotlocs, 0, 64);
   ArrayInitialize(g_sr, 0.0);
  }

void PB_PlotsInit()
  {
   PB_PlotSetup(0, "ma1", 1);
   PB_PlotColor(0, 0, C'33,150,243');      // color.blue
   PB_PlotSetup(1, "ma2", 1);
   PB_PlotColor(1, 0, C'242,54,69');       // color.red
  }

//--- <PB_ONBAR>
void PB_OnBar(const PineBar &bar, double &out[])
  {
   double na = PineNa();
   g_high_hist.NewBar(bar.high);
   g_low_hist.NewBar(bar.low);
   g_close_hist.NewBar(bar.close);

   double ma1 = na;                                                     // 24
   if(InpMa1En)
      ma1 = InpMa1Type == MATYPE_SMA ? g_sma_24.Update(bar.close) : g_ema_24.Update(bar.close);
   double ma2 = na;                                                     // 25
   if(InpMa2En)
      ma2 = InpMa2Type == MATYPE_SMA ? g_sma_25.Update(bar.close) : g_ema_25.Update(bar.close);
   PB_Plot(0, ma1, pine_na(ma1) ? -1 : 0);                              // 27
   PB_Plot(1, ma2, pine_na(ma2) ? -1 : 0);                              // 28

   double src1 = InpPpsrc == PPSRC_HIGH_LOW ? bar.high : MathMax(bar.close, bar.open);   // 31
   double src2 = InpPpsrc == PPSRC_HIGH_LOW ? bar.low : MathMin(bar.close, bar.open);    // 32
   double ph = g_pivothigh_33.Update(src1);                             // 33
   double pl = g_pivotlow_34.Update(src2);                              // 34

   double prdhighest = g_highest_41.Update(bar.high);                   // 41
   double prdlowest  = g_lowest_42.Update(bar.low);                     // 42
   double cwidth     = pine_div((prdhighest - prdlowest) * InpChannelW, 100.0);   // 43

   if(pine_bool(ph) || pine_bool(pl))                                   // 48
     {
      ArrUnshift(g_pivotvals, pine_bool(ph) ? ph : pl);                 // 49
      ArrUnshift(g_pivotlocs, bar.bar_index);                           // 50
      int from = ArraySize(g_pivotvals) - 1;
      for(int x = from, st = pine_for_step(from, 0, 1); pine_for_more(x, 0, st); x += st)   // 51
        {
         if(bar.bar_index - g_pivotlocs[x] > InpLoopback)               // 52
           {
            ArrPop(g_pivotvals);                                        // 53
            ArrPop(g_pivotlocs);                                        // 54
            continue;                                                   // 55
           }
         break;                                                         // 56
        }
     }

   if(pine_bool(ph) || pine_bool(pl))                                   // 88
     {
      double supres[];                                                  // 89
      ArrayResize(supres, 0, 64);
      double stren[10];                                                 // 90
      ArrayInitialize(stren, 0.0);
      int last = ArraySize(g_pivotvals) - 1;
      for(int x = 0, st = pine_for_step(0, last, 1); pine_for_more(x, last, st); x += st)   // 92
        {
         double hi = na, lo = na, strength = 0.0;
         GetSrVals(x, cwidth, hi, lo, strength);                        // 93
         ArrPush(supres, strength);                                     // 94
         ArrPush(supres, hi);                                           // 95
         ArrPush(supres, lo);                                           // 96
        }

      for(int x = 0, st = pine_for_step(0, last, 1); pine_for_more(x, last, st); x += st)   // 99
        {
         double h = supres[x * 3 + 1];                                  // 100
         double l = supres[x * 3 + 2];                                  // 101
         int s = 0;                                                     // 102
         for(int y = 0, st2 = pine_for_step(0, InpLoopback, 1); pine_for_more(y, InpLoopback, st2); y += st2)   // 103
           {
            double hy = g_high_hist[y];
            double ly = g_low_hist[y];
            if((hy <= h && hy >= l) || (ly <= h && ly >= l))            // 104: false where high[y] is na
               s = s + 1;                                               // 105
           }
         supres[x * 3] = supres[x * 3] + s;                             // 107
        }

      ArrayInitialize(g_sr, 0.0);                                       // 110
      int src = 0;                                                      // 112
      for(int x = 0, st = pine_for_step(0, last, 1); pine_for_more(x, last, st); x += st)   // 113
        {
         double stv = -1.0;                                             // 114
         int stl = -1;                                                  // 115
         for(int y = 0, st2 = pine_for_step(0, last, 1); pine_for_more(y, last, st2); y += st2)   // 116
           {
            if(supres[y * 3] > stv && supres[y * 3] >= InpMinStrength * 20)   // 117
              {
               stv = supres[y * 3];                                     // 118
               stl = y;                                                 // 119
              }
           }
         if(stl >= 0)                                                   // 121
           {
            double hh = supres[stl * 3 + 1];                            // 123
            double ll = supres[stl * 3 + 2];                            // 124
            g_sr[src * 2] = hh;                                         // 125
            g_sr[src * 2 + 1] = ll;                                     // 126
            stren[src] = supres[stl * 3];                               // 127
            for(int y = 0, st2 = pine_for_step(0, last, 1); pine_for_more(y, last, st2); y += st2)   // 130
              {
               if((supres[y * 3 + 1] <= hh && supres[y * 3 + 1] >= ll) ||
                  (supres[y * 3 + 2] <= hh && supres[y * 3 + 2] >= ll))   // 131
                  supres[y * 3] = -1;                                   // 132
              }
            src = src + 1;                                              // 134
            if(src >= 10)                                               // 135
               break;                                                   // 136
           }
        }

      for(int x = 0, st = pine_for_step(0, 8, 1); pine_for_more(x, 8, st); x += st)   // 138
        {
         for(int y = x + 1, st2 = pine_for_step(x + 1, 9, 1); pine_for_more(y, 9, st2); y += st2)   // 139
           {
            if(stren[y] > stren[x])                                     // 140
              {
               stren[y] = stren[x];                                     // 142 (141's tmp is never read)
               ChangeIt(x, y);                                          // 143
              }
           }
        }
     }

   bool resistancebroken = false;                                       // 169
   bool supportbroken = false;                                          // 170
   int maxnumsr = InpMaxNumSr - 1;                                      // 10
   int last_sr = MathMin(9, maxnumsr);
   bool not_in_a_channel = true;                                        // 173
   for(int x = 0, st = pine_for_step(0, last_sr, 1); pine_for_more(x, last_sr, st); x += st)   // 174
     {
      if(bar.close <= g_sr[x * 2] && bar.close >= g_sr[x * 2 + 1])      // 175
         not_in_a_channel = false;                                      // 176
     }
   if(not_in_a_channel)                                                 // 180
     {
      double close1 = g_close_hist[1];                                  // close[1]: na on the first bar
      for(int x = 0, st = pine_for_step(0, last_sr, 1); pine_for_more(x, last_sr, st); x += st)   // 181
        {
         if(close1 <= g_sr[x * 2] && bar.close > g_sr[x * 2])           // 182
            resistancebroken = true;                                    // 183
         if(close1 >= g_sr[x * 2 + 1] && bar.close < g_sr[x * 2 + 1])   // 185
            supportbroken = true;                                       // 186
        }
     }

   out[0]  = g_sr[0];                                                   // channel 0: hi, lo
   out[1]  = g_sr[1];
   out[2]  = g_sr[2];
   out[3]  = g_sr[3];
   out[4]  = g_sr[4];
   out[5]  = g_sr[5];
   out[6]  = g_sr[6];
   out[7]  = g_sr[7];
   out[8]  = g_sr[8];
   out[9]  = g_sr[9];
   out[10] = g_sr[10];
   out[11] = g_sr[11];                                                  // channel 5: lo
   out[12] = resistancebroken ? 1.0 : 0.0;
   out[13] = supportbroken ? 1.0 : 0.0;
  }

//--- Fixed: OnInit and OnCalculate.
#include <PineBridge\PineIndicatorMain.mqh>
//+------------------------------------------------------------------+
