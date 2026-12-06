# Parity report: Support Resistance Channels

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
| PB_02_sr_channels.mq5 | `86360eb1b2af06e82d8427febe2b6fa2908899a0964b03d0696a69cae2c3cee0` |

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
| Export SHA-256 | `c28c39ffed9233fd3c22d114380741120e64c0c0364b4e848d171933c741c4aa` | `a8ac435deacc46e3d39374c4800474627a940669f2342f9cb41c50bc91b6bfa5` |

## Checks

### Values

The first 1500 bars of each dataset are warm-up and not compared. After them, a bar passes when |reference - MT5| <= max(1e-08, 1e-09 x |reference|), and na must meet na.

| Value | Dataset | Bars compared | Within tolerance | Largest difference |
|---|---|---|---|---|
| REF_sr0_hi | D1 | 22,953 | 100% | 0.00e+00 |
| REF_sr0_hi | D2 | 20,258 | 100% | 0.00e+00 |
| REF_sr0_lo | D1 | 22,953 | 100% | 0.00e+00 |
| REF_sr0_lo | D2 | 20,258 | 100% | 0.00e+00 |
| REF_sr1_hi | D1 | 22,953 | 100% | 0.00e+00 |
| REF_sr1_hi | D2 | 20,258 | 100% | 0.00e+00 |
| REF_sr1_lo | D1 | 22,953 | 100% | 0.00e+00 |
| REF_sr1_lo | D2 | 20,258 | 100% | 0.00e+00 |
| REF_sr2_hi | D1 | 22,953 | 100% | 0.00e+00 |
| REF_sr2_hi | D2 | 20,258 | 100% | 0.00e+00 |
| REF_sr2_lo | D1 | 22,953 | 100% | 0.00e+00 |
| REF_sr2_lo | D2 | 20,258 | 100% | 0.00e+00 |
| REF_sr3_hi | D1 | 22,953 | 100% | 0.00e+00 |
| REF_sr3_hi | D2 | 20,258 | 100% | 0.00e+00 |
| REF_sr3_lo | D1 | 22,953 | 100% | 0.00e+00 |
| REF_sr3_lo | D2 | 20,258 | 100% | 0.00e+00 |
| REF_sr4_hi | D1 | 22,953 | 100% | 0.00e+00 |
| REF_sr4_hi | D2 | 20,258 | 100% | 0.00e+00 |
| REF_sr4_lo | D1 | 22,953 | 100% | 0.00e+00 |
| REF_sr4_lo | D2 | 20,258 | 100% | 0.00e+00 |
| REF_sr5_hi | D1 | 22,953 | 100% | 0.00e+00 |
| REF_sr5_hi | D2 | 20,258 | 100% | 0.00e+00 |
| REF_sr5_lo | D1 | 22,953 | 100% | 0.00e+00 |
| REF_sr5_lo | D2 | 20,258 | 100% | 0.00e+00 |

### Signals

Every bar is compared. Off by one bar: a signal one bar early or late. Tie: the two values that decide the signal were equal within the tolerance, so floating-point rounding decided it; ties are reported and don't fail the check.

| Signal | Dataset | Reference | MT5 | Same bar | Off by one bar | Tie | Missing | Extra |
|---|---|---|---|---|---|---|---|---|
| REF_SIG_res_broken | D1 | 1491 | 1491 | 1491 | 0 | 0 | 0 | 0 |
| REF_SIG_res_broken | D2 | 1313 | 1313 | 1313 | 0 | 0 | 0 | 0 |
| REF_SIG_sup_broken | D1 | 1484 | 1484 | 1484 | 0 | 0 | 0 | 0 |
| REF_SIG_sup_broken | D2 | 1240 | 1240 | 1240 | 0 | 0 | 0 | 0 |

## Scope

Verified on both datasets:

- The MQL5 file compiles in MetaEditor with 0 errors and 0 warnings.
- The values REF_sr0_hi, REF_sr0_lo, REF_sr1_hi, REF_sr1_lo, REF_sr2_hi, REF_sr2_lo, REF_sr3_hi, REF_sr3_lo, REF_sr4_hi, REF_sr4_lo, REF_sr5_hi, REF_sr5_lo match the reference on every bar after the warm-up, within the tolerance above.
- The signals REF_SIG_res_broken, REF_SIG_sup_broken fire on the same bars as in the reference.

Not verified:

- EXECUTION NOT VERIFIED: fills, spread, slippage, commission and profit.
- Anything not named above, including drawings, fills, shapes, tables, alerts and how plotted lines look.

Notes:

- The support and resistance channels are certified as values: the top and bottom of each of the six channels the script shows at its default inputs (REF_sr0_hi to REF_sr5_lo, strongest first, 0 where the script holds no channel). The script keeps them in an array and draws them as boxes; the boxes are not drawn in MT5.
- Resistance Broken and Support Broken are certified as signals (REF_SIG_res_broken, REF_SIG_sup_broken). The script shows them only as optional triangles and alert conditions, which are not part of the port.
- The two optional moving averages (off by default) are drawn as best effort and are not certified. The pivot labels, the triangles and the alert conditions are not drawn.
