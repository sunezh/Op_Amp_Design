# 2-Stage Op-Amp — Performance Summary

Schematic (pre-layout) simulation, sky130A, ngspice.
Conditions unless noted: tt corner, 27 °C, VDD = 1.8 V, VCM = 0.9 V, C_L = 5 pF
(the Tiny Tapeout analog-pin limit is < 5 pF and < 500 Ω).

| Spec | Target | Before fixes (2026-11-22) | After resize (2026-11-24) | Result |
|---|---|---|---|---|
| DC gain | ≥ 20 dB | 62.6 dB | 74.2 dB | Pass |
| Input offset, nominal | ≤ 5 mV | 1.3 mV | 0.05 mV | Pass |
| Input offset, mismatch (Monte Carlo, `tt_mm`) | ≤ 5 mV | σ = 4.0 mV; 77 % of 300 runs within ±5 mV | σ = 1.18 mV; worst of 300 runs 3.96 mV | Pass |
| CMRR (DC) | ≥ 40 dB | 50.5 dB | 76.4 dB | Pass |
| Input impedance (unity-gain buffer, 1 kHz) | ≥ 1 MΩ | 12 GΩ | 1.2 GΩ (≈ 130 fF of gate capacitance) | Pass |
| Output impedance (unity-gain buffer, 1 kHz) | ≤ 1 kΩ | 54 Ω (open loop 73 kΩ) | 7.6 Ω (open loop 39 kΩ) | Pass |
| Power | ≤ 5 mW | 0.32 mW (177 µA) | 0.35 mW (197 µA) | Pass |
| 3 dB bandwidth (open loop) | — | 16.6 kHz | 2.8 kHz | — |
| GBW (A0 × f3dB) | — | 22.4 MHz | 14.4 MHz | — |
| Unity-gain frequency | — | 15.4 MHz | 13.9 MHz | — |
| Phase margin, C_L = 5 pF | > 45° | 28° | 75° | Pass |
| Phase margin, C_L = 10 pF | — | 21° | 61° | — |
| Output mirror ratio M8/M6 | design ratio ± 5 % | 1.46 (designed 2) | 8.12 (designed 8) | Pass |
| Slew rate (5 pF) | — | — | ≈ 11 V/µs | — |
| 100 mV step: overshoot / 0.1 % settling (buffer, 5 pF) | — | — | 0.6 % / 62 ns | — |

The "Before fixes" column is the original schematic, which used an ideal 12 kΩ R1. The "After resize" column uses the sky130 poly resistors for R1 and Rz.

## Corners (after resize)

5 process corners (tt, ss, ff, sf, fs) × 3 temperatures (−40, 27, 85 °C). Worst case over all 15 runs:

| Metric | Worst case |
|---|---|
| DC gain | 70.1 dB (sf, 85 °C) |
| CMRR | 60.4 dB (sf, −40 °C) |
| Phase margin, 5 pF | 70.1° (sf, 85 °C) |
| Phase margin, 10 pF | 55.8° (sf, 85 °C) |
| Nominal offset | 0.26 mV (sf, −40 °C) |
| Supply current | 223 µA = 0.40 mW (sf, 85 °C) |
| Drain-source headroom (V_DS − V_DSAT) | every device > 80 mV |

## Device sizes (after resize)

W is the total width; fingers × finger width gives the layout unit.

| Device | Role | W / L (µm) | Fingers × width | Before |
|---|---|---|---|---|
| M1, M2 | input pair (NMOS) | 40 / 2 | 8 × 5 µm | 4 / 1 |
| M3, M4 | mirror load (PMOS) | 16 / 3 | 4 × 4 µm | 4 / 1 |
| M5 | tail current source | 8 / 1 | 2 × 4 µm | 4 / 2 |
| M6 | bias diode (reference) | 8 / 1 | 2 × 4 µm | 4 / 2 |
| M8 | output current sink | 64 / 1 | 16 × 4 µm | 2 / 0.5 |
| M7 | output driver (PMOS) | 28 / 0.5 | 8 × 3.5 µm | 8 / 0.5 |
| C1 | Miller cap C_c (MIM) | 31.6 × 31.6 (≈ 2.0 pF) | — | 22 × 22 (0.97 pF) |
| R1 | bias resistor (`res_xhigh_po_0p69`) | L = 19 (55.4 kΩ, 19.5 µA reference) | — | ideal 12 kΩ |
| R2 | nulling resistor Rz (`res_xhigh_po_0p69`) | L = 1.25 (≈ 4.05 kΩ) | — | none |

Compensation path: net2 → R2 → C1 top plate (c0, capm). C1's bottom plate (c1, met3) connects straight to VOUT, so the bottom plate's substrate parasitic sits on the low-impedance output (rewired 2026-11-26; the results above are unchanged). LVS cannot detect a swap of the two plates, so check the orientation by eye in the layout.

M5, M6 and M8 use identical 4 µm × 1 µm fingers, giving a 2 : 2 : 16 current ratio (1 : 1 : 8). In sky130 the threshold voltage depends on finger width and on L, so mirror ratios only hold when the fingers are identical.

## How each number was measured

- **Gain, bandwidth, GBW, PM:** open loop, with the DC operating point held by a feedback loop (1 TH from VOUT to V−, 1 TF from V− to GND). The AC signal is on V+.
- **CMRR:** the same circuit, with the AC signal applied to both inputs. CMRR = A_dm − A_cm in dB.
- **Offset:** V_OUT − V_IN in a unity-gain buffer.
  - Mismatch: 300 runs on the `tt_mm` corner, looping over `mc_source`.
- **Input / output impedance:** unity-gain buffer (`tb_input_impedance`, `tb_output_impedance`).
