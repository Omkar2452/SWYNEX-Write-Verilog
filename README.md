# Swynex Technologies — VLSI Design Internship (Curriculum V2 / Task 02: Write Verilog)

> **Notice:** This submission uses a fictional, synthetic practice dataset (`Input/practice-data.csv`). Added edge-case inputs (`SYN-*`) are synthetic. No client data, personal records, credentials, or production systems are used.

## 1. Overview & Lineage from Task 01

This task implements and validates a **synthesizable Verilog-2001 digital controller** (`Work/digital_controller.v`) starting from the **Task 01 (Specify Logic)** baseline (`truth-table.csv`, `synthetic-edge-cases.csv`, and documented clock/reset assumptions).

- **Task 01 baseline reused:** 16-row truth table (`(~reset) & enable & input_a & input_b`), active-high synchronous reset priority, forced-low disable (`enable = 0` drives `0`), no-silent-coercion missing-value policy, and synthetic edge cases `SYN-T01`–`SYN-T03`.
- **Task 02 focus added:** Strict separation between synthesizable RTL and simulation-only testbench constructs, full self-checking verification with 4-state equality (`===` / `!==`), Vivado RTL Elaboration schematic inspection, and Vivado Synthesis utilization verification proving **0 inferred latches**.

## 2. Tools & Environment

- **Operating System:** Windows (64-bit)
- **Editor:** Visual Studio Code
- **EDA Tool:** Xilinx Vivado v2023.2 (Build 4029153) — XSim Behavioral Simulation, RTL Elaboration & Synthesis
- **Synthesis Target Part:** `xc7a12ticsg325-1L` (Vivado default Artix-7 part, Speed File `-1L`; no physical board pinout used)
- **Language:** Verilog-2001 (`timescale 1ns / 1ps`)
- **Portability:** Reproduction requires only the two Verilog files in `Work/`. Simulation runs in Vivado XSim or Icarus Verilog without requiring any local Vivado project path.

## 3. Folder Structure (16 Files Total)

```text
swynex-task02-write-verilog/
├── Input/                         # 6 untouched original Task 02 files from Swynex
│   ├── data-dictionary.csv        # Field names, examples, and meanings
│   ├── learning-guide.pdf         # Walkthrough guide
│   ├── practice-data.csv          # 16 records, 6 fields (synthetic practice input)
│   ├── submission-checklist.pdf   # Pre-submission verification checklist
│   ├── task-brief.pdf             # Assignment brief and rubric
│   └── validation-template.csv    # Original blank validation template
├── Work/                          # 4 working files (Task 01 baseline + Task 02 RTL/TB)
│   ├── truth-table.csv            # Copied Task 01 baseline (16 rows + behavior_note)
│   ├── synthetic-edge-cases.csv   # Labeled synthetic edge cases (SYN-T01 to SYN-T03)
│   ├── digital_controller.v       # Synthesizable Verilog-2001 RTL module
│   └── tb_digital_controller.v    # Self-checking Verilog testbench (sim-only constructs)
├── Output/                        # 1 results CSV + 4 evidence files
│   ├── validation-results.csv     # Completed validation table (T01-T05)
│   └── Evidence/
│       ├── sim_console.log        # Captured XSim simulation console log
│       ├── waveform_overview.png  # Clean waveform screenshot (6 core signals)
│       ├── rtl_schematic.png      # Vivado Elaborated Design RTL schematic
│       └── synth_utilization.txt  # Vivado Synthesis utilization & get_cells report
└── README.md                      # This report
```

### Original-to-Output Workflow
- **`Input/` files:** Preserved unchanged.
- **`Work/truth-table.csv` & `Work/synthetic-edge-cases.csv`:** Brought forward from Task 01 to keep input-to-RTL traceability intact without modifying `Input/practice-data.csv`.
- **`Work/digital_controller.v`:** Synthesizable subset only (no `initial`, `#` delays, `1'bx`, `$display`, or `$finish`). Uses non-blocking (`<=`) assignments inside `always @(posedge clk)` with complete `if / else if / else` coverage.
- **`Work/tb_digital_controller.v`:** Keeps all simulation-only constructs isolated, checks all 16 practice rows plus `VAL-T01`–`VAL-T03`, and formats timestamps cleanly via `$timeformat(-9, 0, "ns", 1)`.
- **`Output/validation-results.csv`:** Populated from `Input/validation-template.csv` (`T01`–`T03`), plus `T04` (exhaustive 16-row sweep) and `T05` (RTL elaboration & synthesis check).

## 4. Data Dictionary & Modeling Assumptions

### Field Definitions (from `Input/data-dictionary.csv`)

| Field | Example | Type / Unit | Description |
| :--- | :---: | :--- | :--- |
| `case_id` | `T01` | Text identifier | Synthetic identifier; preserved as text (`T01`–`T16`) |
| `reset` | `0` | 1-bit logic `{0, 1}` | Active-high reset control; fictional practice value |
| `enable` | `0` | 1-bit logic `{0, 1}` | Active-high enable control; fictional practice value |
| `input_a` | `0` | 1-bit logic `{0, 1}` | Controller input A; fictional practice value |
| `input_b` | `0` | 1-bit logic `{0, 1}` | Controller input B; fictional practice value |
| `expected_output` | `0` | 1-bit logic `{0, 1}` | Expected controller output; fictional practice value |

### Clock, Reset & Data Assumptions
- **Logic equation:** `out <= (~reset) & enable & input_a & input_b` on `posedge clk`.
- **Reset priority:** Active-high synchronous reset (`reset = 1` forces `out <= 1'b0`, overriding `enable`, `input_a`, and `input_b`, matching `T09`–`T16`).
- **Disable behavior:** When `reset = 0` and `enable = 0`, `out` is driven to `1'b0` rather than holding its prior value (matching `T01`–`T04`).
- **Clock assumption:** `practice-data.csv` does not define a clock. A synthetic `10 ns` (`100 MHz`) rising-edge clock (`clk`, `posedge clk`, 1-cycle latency) is added for RTL implementation and testbench verification. Inputs are driven on `negedge clk` and checked `1 ns` after `posedge clk`.
- **Missing-value policy:** Blank/missing entries are never silently coerced to `0`. `SYN-T02` leaves `input_a` blank and is modeled in simulation only as `1'bx` (with `input_b = 1'b1`) so `out` propagates to `1'bx`.

## 5. Truth Table Baseline (`Work/truth-table.csv`)

Exhaustive coverage of all $2^4 = 16$ input combinations from `Input/practice-data.csv` (1 row outputs `1`, 15 rows output `0`).

| case_id | reset | enable | input_a | input_b | expected_output | behavior_note |
| :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| T01 | 0 | 0 | 0 | 0 | 0 | Disabled - output forced to 0 |
| T02 | 0 | 0 | 0 | 1 | 0 | Disabled - output forced to 0 |
| T03 | 0 | 0 | 1 | 0 | 0 | Disabled - output forced to 0 |
| T04 | 0 | 0 | 1 | 1 | 0 | Disabled - output forced to 0 |
| T05 | 0 | 1 | 0 | 0 | 0 | Enabled - AND evaluates to 0 |
| T06 | 0 | 1 | 0 | 1 | 0 | Enabled - AND evaluates to 0 |
| T07 | 0 | 1 | 1 | 0 | 0 | Enabled - AND evaluates to 0 |
| T08 | 0 | 1 | 1 | 1 | 1 | Enabled - AND evaluates to 1 |
| T09 | 1 | 0 | 0 | 0 | 0 | Active-high reset - output forced to 0 |
| T10 | 1 | 0 | 0 | 1 | 0 | Active-high reset - output forced to 0 |
| T11 | 1 | 0 | 1 | 0 | 0 | Active-high reset - output forced to 0 |
| T12 | 1 | 0 | 1 | 1 | 0 | Active-high reset - output forced to 0 |
| T13 | 1 | 1 | 0 | 0 | 0 | Active-high reset overrides enable - output forced to 0 |
| T14 | 1 | 1 | 0 | 1 | 0 | Active-high reset overrides enable - output forced to 0 |
| T15 | 1 | 1 | 1 | 0 | 0 | Active-high reset overrides enable - output forced to 0 |
| T16 | 1 | 1 | 1 | 1 | 0 | Active-high reset overrides enable - output forced to 0 |

## 6. How to Reproduce

### Option A: Xilinx Vivado 2023.2 (Simulation + Synthesis)
1. Create a new RTL project in a local directory outside `Input/` targeting `xc7a12ticsg325-1L` (Vivado's default Artix-7 part).
2. Add `Work/digital_controller.v` as a **Design Source** (top module: `digital_controller`).
3. Add `Work/tb_digital_controller.v` as a **Simulation Source** (simulation top: `tb_digital_controller`).
4. **Behavioral Simulation:** Click **Run Simulation → Run Behavioral Simulation**. Execution finishes at **`206 ns`** (`$finish`). Verify `[PRACTICE-T01]`–`[PRACTICE-T16]` and `[VAL-T01]`–`[VAL-T03]` in the Tcl Console, and keep the 6 core signals (`clk`, `reset`, `enable`, `input_a`, `input_b`, `out`) visible with **Zoom Fit**.
5. **RTL Elaboration:** Click **RTL Analysis → Open Elaborated Design → Schematic** and click **Zoom Fit**.
6. **Synthesis Check:** Click **Synthesis → Run Synthesis**, open the **Synthesized Design**, and run `report_utilization` and `get_cells` in the Tcl Console.

### Option B: Icarus Verilog (Simulation Only)
```bash
iverilog -o sim.out Work/digital_controller.v Work/tb_digital_controller.v
vvp sim.out
```
Generates `dump.vcd` for inspection in GTKWave or EPWave.

## 7. Synthesis Utilization Summary (`Output/Evidence/synth_utilization.txt`)

Post-synthesis results from Vivado v2023.2 on `xc7a12ticsg325-1L` (`Design State: Synthesized`):

| Resource / Primitive | Used | Available | Util% | Instances / Notes |
| :--- | :---: | :---: | :---: | :--- |
| Slice LUTs (`LUT2`) | 2 | 8000 | 0.03% | `out_i_1`, `out_i_2` |
| Slice Registers — Flip-Flop (`FDRE`) | 1 | 16000 | <0.01% | `out_reg` (Clock Enable: Yes, Synchronous Reset) |
| Slice Registers — Latch | 0 | 16000 | 0.00% | Zero inferred latches |
| Bonded IOB (`5 IBUF` + `1 OBUF`) | 6 | 150 | 4.00% | `clk`, `reset`, `enable`, `input_a`, `input_b`, `out` |
| Clock Buffer (`BUFG`) | 1 | 32 | 3.13% | `clk_IBUF_BUFG_inst` |
| Tie-high constant (`VCC`) | 1 | — | — | Constant cell in leaf netlist |
| BRAM / DSP / Black Boxes | 0 / 0 / 0 | — | 0.00% | Pure single-bit logic |

Total synthesized leaf cells reported by `get_cells`: **11** (`VCC`, `clk_IBUF_BUFG_inst`, `clk_IBUF_inst`, `enable_IBUF_inst`, `input_a_IBUF_inst`, `input_b_IBUF_inst`, `out_OBUF_inst`, `out_i_1`, `out_i_2`, `out_reg`, `reset_IBUF_inst`) with **16 nets**.

## 8. Validation Summary (`Output/validation-results.csv`)

Evidence files: [`Output/Evidence/sim_console.log`](Output/Evidence/sim_console.log), [`Output/Evidence/waveform_overview.png`](Output/Evidence/waveform_overview.png), [`Output/Evidence/rtl_schematic.png`](Output/Evidence/rtl_schematic.png), and [`Output/Evidence/synth_utilization.txt`](Output/Evidence/synth_utilization.txt).

| test_id | test_case | Expected | Observed | Result | Evidence |
| :---: | :--- | :--- | :--- | :---: | :--- |
| T01 | Normal input | `out=1` for `rst=0 en=1 a=1 b=1` (practice `T08`) | `out=1 \| MATCH` at `176ns` | Pass | `sim_console.log` `[VAL-T01]`, `waveform_overview.png` |
| T02 | Missing or empty input | Flagged missing (not coerced to `0`); `out=x` for `rst=0 en=1 a=x b=1` (`SYN-T02`) | `out=x \| MATCH` at `186ns` | Pass | `sim_console.log` `[VAL-T02]`, `waveform_overview.png` |
| T03 | Constraint violation | Hardware forces `out=0`; bogus `exp=1` flagged as `MISMATCH` (`SYN-T03`) | `out=0` vs `exp=1 \| MISMATCH` flagged (negative test PASS) at `196ns` | Pass | `sim_console.log` `[VAL-T03]`, `waveform_overview.png` |
| T04 | Exhaustive practice sweep | All 16 rows `T01`–`T16` match `practice-data.csv` (only `T08` outputs `1`) | 16/16 `MATCH` from `16ns` to `166ns` | Pass | `sim_console.log` `[PRACTICE-T01..T16]`, `waveform_overview.png` |
| T05 | RTL elaboration & synthesis check | Synthesizable Verilog-2001 with 0 errors and 0 latches on `xc7a12ticsg325-1L` | `2 LUT2` + `1 FDRE` (`0` latches) + `5 IBUF` + `1 OBUF` + `1 BUFG` + `1 VCC` (11 leaf cells) | Pass | `rtl_schematic.png`, `synth_utilization.txt` |

*Note on `T03`:* Marking `T03` as `Pass` confirms the negative test worked—the controller kept `out = 0` under active-high reset and the testbench flagged the invalid `exp = 1` as a `MISMATCH`.

## 9. Limitations

- **Unconstrained synthesis only:** No `.xdc` pin or clock constraints file is included, so static timing analysis (STA), Fmax sign-off, power estimation, place-and-route, and board-level testing are outside Task 02 scope.
- **LUT combining / post-synthesis estimate:** Vivado flags that final LUT count after `opt_design` and full implementation is typically lower than the raw post-synthesis count (`2 LUT2`).
- **Source clock/timing omitted:** `practice-data.csv` does not specify clock frequency, reset synchrony, setup/hold budgets, or CDC requirements; the `100 MHz` (`10 ns`) synchronous clock is a documented modeling assumption.
- **Simulation-only unknown handling:** `input_a = 1'bx` models a missing/blank CSV input in digital simulation only and does not represent analog open-pin voltage or metastability.
- **Hard-coded testbench vectors:** Vectors are driven directly in `tb_digital_controller.v` rather than parsed dynamically from CSV at runtime.