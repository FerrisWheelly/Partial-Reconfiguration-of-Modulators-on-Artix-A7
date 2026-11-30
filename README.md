# Partial Reconfiguration of BPSK, QPSK and 16-QAM Modulators on an Artix-7 FPGA

Two of three digital modulators (BPSK, QPSK, 16-QAM) run side by side on an Artix-7 FPGA. Either one can be replaced, while the other keeps running, by loading a small partial bitstream.

**Course:** Reconfigurable Computing (Group 12)
**Team:** Yashika Jain, Sree Nidi M S
**Board:** Digilent Nexys A7-100T (XC7A100T-CSG324-1)
**Tool:** Vivado 2022.2, Dynamic Function eXchange (DFX)

![Nexys A7 running configuration 1](docs/images/board_config1_I.jpg)

## Why partial reconfiguration

Building all three modulators side by side wastes chip area when only two are needed at a time. Partial reconfiguration lets one part of the FPGA be rewritten while the rest keeps running, so one region can hold whichever modulator is needed.

## Architecture

![Static region, two reconfigurable partitions and three configurations](docs/images/architecture.png)

- **Static region:** clock, reset, switch inputs, I/Q select and LED output register. It is never reconfigured.
- **Reconfigurable partitions:** `u_rp1` and `u_rp2`. Each can hold any of the three modulators.
- **Common interface:** every modulator has `clk`, `rst`, a 4-bit symbol input and two 8-bit signed outputs (I and Q), so any module fits either partition.

## Modulators

| Modulator | Input bits used | I output | Q output |
|---|---|---|---|
| BPSK | bit 0 | 0 → +100, 1 → −100 | 0 |
| QPSK | bits 1–0 | bit 0: 0 → +70, 1 → −70 | bit 1: 0 → +70, 1 → −70 |
| 16-QAM | bits 3–0 | bits 3–2, Gray coded | bits 1–0, Gray coded |

16-QAM Gray levels: `00` = −90, `01` = −30, `11` = +30, `10` = +90.

## Configurations

| Configuration | `u_rp1` | `u_rp2` |
|---|---|---|
| 1 (parent run) | BPSK | QPSK |
| 2 (child run) | QPSK | 16-QAM |
| 3 (child run) | 16-QAM | BPSK |

Every module is built for both partitions.

![DFX Wizard configurations](docs/images/dfx_configurations.png)

## Floorplan

Each partition has its own pblock, one clock region high, in clock region X0Y0.

![Pblocks for the two reconfigurable partitions](docs/images/floorplan_pblocks.png)

## Repository layout

```
src/           top.v (static region) and the three modulator modules
constraints/   pin/timing constraints and pblock floorplan
sim/           testbench for the three modulators
bitstreams/    full and partial bitstreams for each configuration
reports/       utilization, timing, power and DRC reports
docs/          project report, presentation and images
```

## Board controls

| Control | Function |
|---|---|
| SW3–SW0 | Input symbol (fed to both partitions) |
| SW15 | Down: show I. Up: show Q |
| BTNC | Reset |
| LED7–LED0 | `u_rp1` output, 8-bit two's complement |
| LED15–LED8 | `u_rp2` output, 8-bit two's complement |

## Run it on the board

1. Connect the Nexys A7-100T over USB and open **Vivado Hardware Manager** → **Open Target** → **Auto Connect**.
2. Program the full bitstream `bitstreams/config1/top.bit`.
3. To swap a module, program a partial bitstream. Only that partition changes.

| Load into | BPSK | QPSK | 16-QAM |
|---|---|---|---|
| `u_rp1` | `config1/u_rp1_bpsk_mod_partial.bit` | `config2/u_rp1_qpsk_mod_partial.bit` | `config3/u_rp1_qam16_mod_partial.bit` |
| `u_rp2` | `config3/u_rp2_bpsk_mod_partial.bit` | `config1/u_rp2_qpsk_mod_partial.bit` | `config2/u_rp2_qam16_mod_partial.bit` |

Paths are relative to `bitstreams/`. A partial bitstream is valid only with the static design it was built with.

## Simulate the modulators

With [Icarus Verilog](https://steveicarus.github.io/iverilog/):

```bash
iverilog -o tb.vvp sim/tb.v src/bpsk_mod.v src/qpsk_mod.v src/qam16_mod.v
vvp tb.vvp
```

The testbench applies all 16 input values. First lines of the output:

```
bits=0000  BPSK(100,0)  QPSK(70,70)  16QAM(-90,-90)
bits=0001  BPSK(-100,0)  QPSK(-70,70)  16QAM(-90,-30)
bits=0010  BPSK(100,0)  QPSK(70,-70)  16QAM(-90,90)
bits=0011  BPSK(-100,0)  QPSK(-70,-70)  16QAM(-90,30)
```

## Rebuild in Vivado

The project was built in the Vivado 2022.2 GUI.

1. Create an RTL project for part `xc7a100tcsg324-1`. Add the files in `src/` and `constraints/`, and `sim/tb.v` as a simulation source.
2. Enable DFX (**Tools → Enable Dynamic Function eXchange**).
3. Create a partition definition (`rp_mod`) from the `bpsk_mod` instances, so that `u_rp1` and `u_rp2` are reconfigurable partitions.
4. In the DFX Wizard, add `qpsk_mod` and `qam16_mod` as reconfigurable modules and define the three configurations above (one parent run, two child runs).
5. Run synthesis and check the floorplan in the Device view.
6. Run implementation for all configurations and generate the bitstreams.

## Results

### On the board

All tests use SW3–SW0 = `0000` and SW15 down (I output).

| Test | LED15–8 (`u_rp2`) | LED7–0 (`u_rp1`) | Result |
|---|---|---|---|
| Configuration 1 loaded | `01000110` (+70) | `01100100` (+100) | Matched |
| `u_rp2` swapped to 16-QAM | `10100110` (−90) | `01100100` (+100) | Matched, `u_rp1` unchanged |
| `u_rp1` swapped to QPSK (configuration 2) | `10100110` (−90) | `01000110` (+70) | Matched |

| Configuration 1, Q output (SW15 up) | After loading 16-QAM into `u_rp2` |
|---|---|
| ![Q output of configuration 1](docs/images/board_config1_Q.jpg) | ![16-QAM in u_rp2](docs/images/board_swap_rp2_qam16.jpg) |
| `u_rp2` = +70, `u_rp1` = 0 (BPSK has Q = 0) | `u_rp2` = −90, `u_rp1` = +100 |

### Implementation

From the reports in [`reports/`](reports/), 100 MHz clock:

| Configuration | Slice LUTs | Slice registers | Worst setup slack | Estimated on-chip power |
|---|---|---|---|---|
| 1 | 49 | 26 | 6.414 ns | 0.109 W |
| 2 | 45 | 32 | 6.659 ns | 0.112 W |
| 3 | 44 | 30 | 6.346 ns | 0.110 W |

All timing constraints are met in all three configurations.

### Bitstream sizes

| Bitstream | Size (bytes) |
|---|---|
| Full | 3,825,888 |
| Partial, `u_rp1` | 319,661 |
| Partial, `u_rp2` | 267,949 |

## Limitations

- Reconfiguration is started from a PC over JTAG.
- Partition outputs are not isolated (decoupled) while a partial bitstream is loading.
- Results are observed only on the LEDs.
- Each configuration reports one DRC critical warning, `HDPR-45`: the `u_rp1` pblock does not include the DSP48 sites inside its area. The design uses no DSPs.

## Documents

- [Project report](docs/RC_report.docx)
- [Presentation](docs/RC_ppt.pptx)

## References

- AMD, [UG909: Vivado Design Suite User Guide, Dynamic Function eXchange](https://docs.amd.com/r/en-US/ug909-vivado-partial-reconfiguration)
- Digilent, Nexys A7 Reference Manual
