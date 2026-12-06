# Parity report: Zero-Lag MA Trend Levels [ChartPrime]

PineBridge ran this MQL5 port and the original Pine Script on the same price bars and compared their outputs bar by bar. A deterministic comparator gave every verdict below.

Report date: 2026-12-06 (UTC).

## Result

**Final labels: COMPILED, VALUES VERIFIED, SIGNALS VERIFIED**

**EXECUTION NOT VERIFIED**: fills, spread, slippage, commission and profit are not certified.

| Label | D1 | D2 | Final |
|---|---|---|---|
| COMPILED | earned | earned | yes |
| VALUES VERIFIED | earned | earned | yes |
| SIGNALS VERIFIED | earned | earned | yes |

## Delivered files

| File | SHA-256 |
|---|---|
| PB_01_zero_lag.mq5 | `ec1f3d04160a48b20ff19615a9e451663b4e492ce96d76dce216e3a0c5187576` |

## Datasets

Both sides ran on the same bars. Only these facts about the data appear here; no prices. MT5 never closes an export's newest bar, so the checks cover one bar fewer.

| | D1 | D2 |
|---|---|---|
| Reference | TradingView chart export | TradingView chart export |
| Symbol | OANDA:EURUSD | BITSTAMP:BTCUSD |
| Timeframe | H1 | H4 |
| First bar | 2023-01-01 23:00 UTC | 2017-01-01 00:00 UTC |
| Last bar | 2026-12-04 20:00 UTC | 2026-12-06 12:00 UTC |
| Bars | 24,454 | 21,759 |
| Script inputs | defaults | defaults |
| Export SHA-256 | `1e24f5b584cab1942e9e385ed77d28c989cbf8213ab3d5a8bced073a86583803` | `cee47a5151f6a18d0815fb3574f511fdc4e7eabc9bf9d45211cce6aa004d9558` |

## Checks

### Values

The first 1000 bars of each dataset are warm-up and not compared. After them, a bar passes when |reference - MT5| <= max(1e-08, 1e-09 x |reference|), and na must meet na.

| Value | Dataset | Bars compared | Within tolerance | Largest difference |
|---|---|---|---|---|
| REF_ema | D1 | 23,453 | 100% | 5.00e-11 |
| REF_ema | D2 | 20,758 | 100% | 8.73e-11 |
| REF_zlma | D1 | 23,453 | 100% | 5.00e-11 |
| REF_zlma | D2 | 20,758 | 100% | 8.73e-11 |
| REF_atr | D1 | 23,453 | 100% | 5.00e-11 |
| REF_atr | D2 | 20,758 | 100% | 5.30e-11 |
| REF_box_top | D1 | 23,453 | 100% | 4.99e-11 |
| REF_box_top | D2 | 20,758 | 100% | 7.28e-11 |
| REF_box_bot | D1 | 23,453 | 100% | 5.00e-11 |
| REF_box_bot | D2 | 20,758 | 100% | 7.28e-11 |

### Signals

Every bar is compared. Off by one bar: a signal one bar early or late. Tie: the two values that decide the signal were equal within the tolerance, so floating-point rounding decided it; ties are reported and don't fail the check.

| Signal | Dataset | Reference | MT5 | Same bar | Off by one bar | Tie | Missing | Extra |
|---|---|---|---|---|---|---|---|---|
| REF_SIG_up | D1 | 503 | 503 | 503 | 0 | 0 | 0 | 0 |
| REF_SIG_up | D2 | 419 | 419 | 419 | 0 | 0 | 0 | 0 |
| REF_SIG_dn | D1 | 502 | 502 | 502 | 0 | 0 | 0 | 0 |
| REF_SIG_dn | D2 | 420 | 420 | 420 | 0 | 0 | 0 | 0 |
| REF_SIG_lbl_dn | D1 | 231 | 231 | 231 | 0 | 0 | 0 | 0 |
| REF_SIG_lbl_dn | D2 | 201 | 201 | 201 | 0 | 0 | 0 | 0 |
| REF_SIG_lbl_up | D1 | 224 | 224 | 224 | 0 | 0 | 0 | 0 |
| REF_SIG_lbl_up | D2 | 191 | 191 | 191 | 0 | 0 | 0 | 0 |

## Scope

Verified on both datasets:

- The MQL5 file compiles in MetaEditor with 0 errors and 0 warnings.
- The values REF_ema, REF_zlma, REF_atr, REF_box_top, REF_box_bot match the reference on every bar after the warm-up, within the tolerance above.
- The signals REF_SIG_up, REF_SIG_dn, REF_SIG_lbl_dn, REF_SIG_lbl_up fire on the same bars as in the reference.

Not verified:

- EXECUTION NOT VERIFIED: fills, spread, slippage, commission and profit.
- Anything not named above, including drawings, fills, shapes, tables, alerts and how plotted lines look.

Notes:

- The trend-level box is a drawing that the script's logic reads; its top and bottom are certified as values (REF_box_top, REF_box_bot). The box itself is not drawn in MT5.
- The ▼ and ▲ signals exist only as labels in the script. The TradingView export detects each new label, and the translation reports it on the bar where the script creates it, one bar after the bar the label is drawn on.
- The ZLMA and EMA lines are drawn as best effort and are not certified. The fill, the boxes, the labels and the diamond shapes are not drawn.
