# 2-Stage Op-Amp: Architecture and Sizing

A two-stage, Miller-compensated CMOS op-amp in sky130A (1.8 V devices), built for a Tiny Tapeout 1×2 analog tile.
This file explains the architecture choices, how each device was sized, and what each testbench measures.
Measured results, with before/after and corner tables, are in [`../PERFORMANCE.md`](../PERFORMANCE.md).

## Files

| File | Contents |
|---|---|
| `2stage_opamp.sch` / `.sym` | The op-amp. Subcircuit pins: `VDD V+ V- VOUT VSS` |
| `tb_dc_analysis.sch` | DC gain, offset, power |
| `tb_ac_analysis.sch` | 3 dB bandwidth, unity-gain frequency |
| `tb_cmrr.sch` | Common-mode gain, CMRR |
| `tb_input_impedance.sch` | Input impedance (unity-gain buffer) |
| `tb_output_impedance.sch` | Output impedance (unity-gain buffer) |

## Specs

Supply is VDD = 1.8 V. Specs are checked at VCM = 0.9 V, tt corner, 27 °C.
The testbenches have no load capacitor. Phase margin is checked separately with C_L = 5 pF, the Tiny Tapeout limit for the analog pin path (< 5 pF, < 500 Ω).

Results below come from the testbenches in this folder, except the mismatch figure, which comes from a separate Monte Carlo run.

| Spec | Target | Result |
|---|---|---|
| DC gain | ≥ 20 dB | 74.4 dB |
| Input offset | ≤ 5 mV | 0.035 mV nominal; σ = 1.18 mV across mismatch (worst of 300 Monte Carlo runs: 3.96 mV) |
| CMRR | ≥ 40 dB | 76.6 dB |
| Input impedance | ≥ 1 MΩ | 1.2 GΩ at 1 kHz |
| Output impedance | ≤ 1 kΩ | 7.7 Ω at 1 kHz (closed loop) |
| Power | ≤ 5 mW | 0.35 mW |
| 3 dB bandwidth | — | 2.8 kHz |
| GBW | — | 15.1 MHz (0 dB crossing with no load; 14.4 MHz as gain × 3 dB bandwidth) |

The UWASIC layout notes also ask for phase margin > 45° (75° at 5 pF) and mirror error < 5 % (M8/M6 = 8.12 against a designed 8, which is +1.5 %).

## Architecture

```
          ┌────────── first stage ──────────┐        ┌──── second stage ────┐
V+, V- ──►│ M1/M2 NMOS differential pair    │─ net2 ─►│ M7 PMOS common source│──► VOUT
          │ M3/M4 PMOS current-mirror load  │         │ M8 NMOS current sink │
          │ M5 tail current source          │         └──────────▲───────────┘
          └─────────────────────────────────┘                    │
                                  net2 ── R2 (Rz) ── net5 ── C1 (C_c) ── VOUT    Miller compensation
          VDD ── R1 ── net4 ── M6 (diode)   net4 drives the gates of M5 and M8    bias
```

| Node | What it is |
|---|---|
| net1 | M1/M3 drains. The mirror's diode node (gates of M3/M4). |
| net2 | First-stage output (M2/M4 drains). This is the high-impedance node, and it drives M7's gate. |
| net3 | Tail node (M1/M2 sources, M5 drain). |
| net4 | Bias node (M6 diode, gates of M5/M8). |
| net5 | Junction between R2 and C1's top plate. |

Why this architecture:

- **Two stages, Miller compensation.** At 1.8 V a single stage can't give enough gain while still driving an off-chip load. Two stages give more than 70 dB from a simple, well-understood circuit.
- **NMOS input pair.** NMOS has much higher mobility than PMOS, so the pair reaches the g_m it needs with a smaller W/L.
  - The cost is input range. The PMOS load's V_SG (about 1.24 V) limits how high the input common-mode voltage can go. See [Known limitations](#known-limitations).
- **Resistor self-bias (R1 + M6).** The bias current is generated on-chip, so no Tiny Tapeout analog pin is spent on a bias input.
  - The cost is that the current follows VDD, the resistor's process corner, and temperature: 168–223 µA total across corners.
- **Nulling resistor in series with C_c.** It removes the right-half-plane zero that C_c creates (see [step 8](#8-rz-nulling-resistor)).
- **Capacitor plate orientation.** C1's bottom plate (met3, pin `c1`) goes straight to VOUT, and R2 sits on the net2 side. The bottom plate has the large parasitic to the substrate (about 18 fF), so it belongs on the low-impedance output, not on net5 or net2.
  - LVS cannot see a plate swap, so check this by eye in the layout.

## Device sizes

W is the **total** width. In the xschem sky130 symbols each finger is W/nf.
(The KLayout `nmos18`/`pmos18` PCells take `w` per finger instead; keep that in mind for layout and LVS.)

| Device | Role | W / L (µm) | Fingers × width | Matching |
|---|---|---|---|---|
| M1, M2 | Input pair | 40 / 2 | 8 × 5 µm | Critical (offset) |
| M3, M4 | Mirror load | 16 / 3 | 4 × 4 µm | Critical (offset) |
| M5 | Tail current source | 8 / 1 | 2 × 4 µm | Bias unit |
| M6 | Bias diode (reference) | 8 / 1 | 2 × 4 µm | Bias unit |
| M8 | Output current sink | 64 / 1 | 16 × 4 µm | Bias unit (8× M6) |
| M7 | Output driver | 28 / 0.5 | 8 × 3.5 µm | — |
| C1 | Miller cap C_c (`cap_mim_m3_1`) | 31.6 × 31.6 (≈ 2.0 pF) | — | — |
| R1 | Bias resistor (`res_xhigh_po_0p69`) | L = 19 (55.4 kΩ) | — | — |
| R2 | Nulling resistor Rz (`res_xhigh_po_0p69`) | L = 1.25 (≈ 4.05 kΩ) | — | — |

Operating point at tt, 27 °C, in a unity-gain buffer at 0.9 V:

| Device | I_D | V_GS / V_SG | V_DS / V_SD | V_DSAT | g_m |
|---|---|---|---|---|---|
| M1, M2 | 9.2 µA | 0.651 V | 0.31 V | 0.075 V | 190 µS |
| M3, M4 | 9.2 µA | 1.237 V | 1.24 V | 0.202 V | 77 µS |
| M5 | 18.3 µA | 0.716 V | 0.249 V | 0.130 V | 235 µS |
| M6 | 19.5 µA | 0.716 V | 0.716 V | 0.130 V | 251 µS |
| M8 | 159 µA | 0.716 V | 0.900 V | 0.130 V | 2.03 mS |
| M7 | 159 µA | 1.242 V | 0.900 V | 0.269 V | 1.04 mS |

Node voltages: net1 = 0.563 V, net2 = 0.558 V, net3 = 0.249 V, net4 = 0.716 V.

## How the sizes were chosen

The steps are in design order, because each one fixes numbers the next one needs.
Hand calculations gave the starting values, and ngspice sweeps refined them.

### 1. Stability sets C_c and g_m7

With the zero removed (step 8), the op-amp behaves as a two-pole system:

- GBW ≈ g_m1 / (2π·C_c)
- second pole p₂ ≈ g_m7 / (2π·C_L), valid while C_c is well above the net2 capacitance

About 60° of phase margin needs p₂ ≥ 2.2 × GBW, which means g_m7 / C_L ≥ 2.2 · g_m1 / C_c.

- **C_c = 2 pF.** The usual rule of thumb is C_c ≥ 0.22·C_L = 1.1 pF. It was doubled so a 10 pF probe load still has margin.
- **Target GBW ≈ 14 MHz.** That gives g_m1 = 2π · 14 MHz · 2 pF ≈ 176 µS (190 µS achieved).
- **g_m7 ≥ 2.2 · 190 µS · 5/2 ≈ 1.05 mS** (1.04 mS achieved).

In the original design, GBW was 25 MHz but p₂ was only 13 MHz, so the phase margin was 28°.

### 2. Bias currents

- **Input pair.** It runs in moderate inversion, at g_m/I_D ≈ 20 V⁻¹. So I_D1 = 190 µS / 20 ≈ 9.5 µA, and the tail is about 19 µA.
- **Output stage.** g_m7 ≈ 2·I_7 / V_ov7. Step 6 fixes V_ov7 at about 0.27 V, which needs I_7 ≈ 140 µA. That rounds to 8 reference units: 8 × 19.5 µA ≈ 157 µA.

### 3. Tail headroom

The tail node sits at V_net3 = V_CM − V_GS1, and M5 needs V_DSAT below that.

- **Wide input pair (W/L = 20).** It brings V_GS1 down to 0.65 V, so net3 = 0.25 V.
- **M5 at W/L = 8.** At 18 µA it needs V_DSAT = 0.13 V, which leaves about 120 mV of margin.

In the original design, V_GS1 was 0.78 V, so net3 was only 0.12 V. M5 needed 0.41 V and sat in triode, passing 27 µA instead of the 61 µA its mirror called for.

### 4. Offset sets the areas of M1–M4

Mismatch follows Pelgrom's law, σ(ΔV_T) = A / √(WL). Referred to the input:

σ(V_os)² ≈ σ(ΔV_T, pair)² + (g_m3 / g_m1)² · σ(ΔV_T, load)²

The budget is 3σ + |V_os, nominal| < 5 mV with margin, so the aim was σ ≈ 1.2 mV.

- **The input pair dominates.** A Monte Carlo run on the original design showed this, and it also showed sky130 NMOS mismatch in moderate inversion is about twice what the threshold-voltage coefficient alone predicts (3.36 mV·µm for NMOS, 5.86 mV·µm for PMOS).
- **M1/M2:** 4 µm² → 80 µm² each.
- **M3/M4:** 4 µm² → 48 µm² each, keeping g_m3/g_m1 at 0.4 so the load's contribution stays small.

Result: σ went from 4.0 mV to 1.18 mV.

### 5. Mirrors use identical fingers

In sky130 the threshold voltage depends on finger width and on L.
A current ratio only follows the finger count when every finger is the same.

- **Original design:** M8 (L = 0.5) mirrored M6 (L = 2) at 1.46× instead of 2×.
- **Equal L alone isn't enough:** a single 48 µm-wide M8 at L = 1 still ran 29 % high.

Now M5, M6 and M8 are all 4 µm × 1 µm fingers in a 2 : 2 : 16 count. That gives a 1 : 1 : 8 current ratio, which measures 8.12 at tt.

### 6. M7 nulls the nominal offset

The nominal (systematic) offset is zero when net2 = net1. That happens when M7, carrying I_7, has the same V_SG as M3 carrying I_3.

M7's length differs from M3's, so there is no clean closed-form answer. W7 was swept instead, and 28 µm gives −0.05 mV.
Making the two first-stage branches symmetric also raised CMRR from about 50 dB to 76 dB.

### 7. Corner check on M3/M4

The first try for M3/M4, W/L = 8/3, passed at the tt corner.
In the sf corner, though:

- net1 = VDD − V_SG3 dropped to 0.41 V;
- M1/M2 were left with only about 40 mV of V_DS margin;
- gain fell to 55 dB and CMRR to 37 dB.

Doubling W/L to 16/3 lowered V_SG3 from 1.33 V to 1.24 V, which raised net1 by about 100 mV.
After that, all 15 runs (5 process corners × −40/27/85 °C) pass, with every device more than 80 mV inside saturation.

### 8. Rz (nulling resistor)

**What C_c does.** Through the Miller effect it creates the dominant pole at net2 and pushes p₂ outward (pole splitting).

**The side effect.** C_c is also a direct path from net2 to VOUT:

- M7 pulls g_m7·v₂ out of VOUT (an inverting path).
- C_c pushes s·C_c·v₂ into VOUT (a non-inverting path).

The two cancel at ω = g_m7 / C_c and create a **right-half-plane zero**. It flattens the gain roll-off like an ordinary zero, but it takes phase away like a pole.
In the original design it sat at 69 MHz, only 2.8× the unity-gain frequency, and cost about 20° of phase margin.

**The fix.** With Rz in series, the zero moves to ω_z = 1 / (C_c · (1/g_m7 − Rz)):

| Rz | Effect on the zero |
|---|---|
| Rz < 1/g_m7 | Still in the right half-plane, but further out |
| Rz = 1/g_m7 | Moved to infinity (removed) |
| Rz > 1/g_m7 | Moved into the left half-plane, where it adds phase lead. Placing it on top of p₂ cancels p₂. |

**Choosing the value.** The cancelling value is Rz = 1/g_m7 + 1/(ω_p2 · C_c) = 0.96 kΩ + 3.0 kΩ ≈ 4.0 kΩ.

Here p₂ ≈ g_m7·C_c / (C₁C₂ + C_c(C₁ + C₂)) ≈ 26 MHz, with C₁ ≈ 0.3 pF at net2 and C₂ ≈ 5.2 pF at VOUT.

**Simulation agrees.**

| Rz | Phase margin at 5 pF |
|---|---|
| 3 kΩ | 68° |
| 4 kΩ | 75° |
| 5 kΩ | 81° |

**Why not larger.** 10 kΩ removes the step overshoot, but the zero lands below the unity-gain frequency. The leftover pole–zero pair (a "doublet") then stretches 0.1 % settling from 62 ns to 148 ns.

p₂ moves with the load, so the cancellation is exact at only one C_L. Phase margin is still 61° at 10 pF and 46° at 20 pF.

### 9. Resistor lengths

R1 = (VDD − V_GS6) / I_ref = (1.8 − 0.716) V / 19.5 µA = 55.4 kΩ.

`xhigh_po` is about 2000 Ω/□, plus roughly 90 Ω per contact head.
At the 0.69 µm width that means L = 19 µm for R1 and L = 1.25 µm for Rz.
The 0.69 µm width is the narrowest one without the model's narrow-width correction, and the KLayout SKY130 PCell library can generate it.

## Testbenches

Each testbench uses the tt corner (`corner.sym`) and VDD = 1.8 V.

| Testbench | Configuration | What it measures |
|---|---|---|
| `tb_dc_analysis` | Open loop. VCM = 0.9 V through 1 MΩ resistors, with a DC sweep of VDIFF. | Gain (peak derivative), offset (input at mid-swing output), power (at that same balance point) |
| `tb_ac_analysis` | Open loop with DC feedback: 1 TH from VOUT to V− and 1 TF from V− to GND. AC on V+. | 3 dB bandwidth, unity-gain frequency |
| `tb_cmrr` | Same feedback as tb_ac, with AC on both inputs. | Common-mode gain. CMRR = tb_dc gain − A_cm. |
| `tb_input_impedance` | Unity-gain buffer, AC on V+. | Zin = 1 / \|i(VTEST)\| at 1 kHz |
| `tb_output_impedance` | Unity-gain buffer, AC test source on VOUT. | Zout = 1 / \|i(VTEST)\| at 1 kHz |

How the DC feedback works: the 1 TH inductor is a short at DC, so the loop holds VOUT at its correct bias point by itself. At AC it is open, so the bench measures true open-loop gain. Because of this, the benches don't need a hand-tuned offset voltage and keep working after any resize.

Notes:

- **tb_dc sweeps VDIFF from −2 mV to +2 mV in 1 µV steps** (`dc VDIFF -2m 2m 1u`). The step has to be fine because the gain is high. The old 0.1 mV step moved the output about 0.5 V per point and read the gain about 1 dB low (73.2 dB instead of 74.4 dB).
- **tb_cmrr hard-codes the differential gain from tb_dc** (currently `74.35635`). Re-run tb_dc and update this number whenever the sizing changes.
- **Not covered by the testbenches** yet: the load capacitor, phase margin, Monte Carlo and corners. Those numbers come from separate scratch decks and are recorded in `PERFORMANCE.md`.

## Known limitations

- **Narrow input common-mode range: about 0.6–1.1 V** at tt.
  - **Upper limit:** the high PMOS |V_T| (about 1.0 V) means V_SG3 ≈ 1.24 V, and above about 1.15 V the input pair leaves saturation.
  - **Lower limit:** below about 0.75 V the tail leaves saturation, though performance degrades gradually.
  - Keep the inputs near 0.9 V when testing.
- **Bias follows the supply and the resistor.** Supply current is 168–223 µA across corners and temperature.
- **Rz cancels p₂ at a single load.** Keep the off-chip load at or below about 10 pF.
- **The offset numbers are schematic-level.** Getting them on silicon depends on layout matching (common centroid, dummy fingers, identical orientation, no metal over the matched gates).

## History

| Date | Change |
|---|---|
| 2026-11-16 | Original sizing, with an ideal 12 kΩ R1. Problems: tail M5 in triode, M8/M6 mirror ratio of 1.46 instead of 2, phase margin of 28° at 5 pF, offset σ of 4.0 mV. |
| 2026-11-24 | Resized as described above. R1 and Rz are now sky130 `xhigh_po` resistors, and C_c went from 0.97 pF to 2.0 pF. |
| 2026-11-26 | C1 and Rz swapped so that C1's bottom plate connects directly to VOUT. No change in performance. |
