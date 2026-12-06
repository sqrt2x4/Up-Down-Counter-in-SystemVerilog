# 4-Bit Up/Down Counter Verification

SystemVerilog counter design and directed testbench for a 4-bit counter with synchronous reset, load, enable, and selectable count direction.

## Behavior

At each rising edge of `clk`, the counter applies this priority:

1. `rst_n == 0`: clear `count` to 0.
2. `load == 1`: load `load_val`, regardless of `en`.
3. `en == 1` and `up_down == 1`: increment, wrapping 15 to 0.
4. `en == 1` and `up_down == 0`: decrement, wrapping 0 to 15.
5. Otherwise: hold the current value.

Reset is synchronous and active-low.

## Files

| File | Purpose |
| --- | --- |
| `design.sv` | Counter DUT. The active implementation is fixed; the original buggy implementation is retained in comments. |
| `testbench.sv` | Top-level testbench, clock and VCD generation. Includes the helper source files. |
| `golden_package.sv` | Reference `next_count` model used by the scoreboard. |
| `interface.sv` | DUT/testbench interface and modports. |
| `scoreboard.sv` | Cycle-by-cycle comparison against the reference model. |
| `stimulus.sv` | Directed reset, priority, direction, load, hold, and wrap tests. |
| `verification_plan.docx` | Verification plan draft. Export the final plan as PDF and add simulation screenshots before submission. |

The testbench top module is `up_down_counter_tb_top`.

## Run on EDA Playground

1. Create a SystemVerilog playground and select **Verilator**.
2. Put the contents of `design.sv` in the Design pane and `testbench.sv` in the Testbench pane.
3. Add `golden_package.sv`, `interface.sv`, `scoreboard.sv`, and `stimulus.sv` as additional files. The includes in `testbench.sv` must match those filenames.
4. Run the simulation. The fixed design should print `=== ALL CHECKS PASSED ===`.
5. Enable **Open EPWave after run** to view `dump.vcd`. In EPWave, add `clk`, `rst_n`, `en`, `up_down`, `load`, `load_val`, and `count` with **Get Signals**.
6. Enable **Download files after run** to download the source and simulation output as a ZIP.

To demonstrate the original bug, replace the fixed DUT in the Design pane with the commented-out buggy version from `design.sv`. The down-wrap check should fail with `count=0 expected=15`. Restore the fixed DUT and rerun for the passing log.

## Run Locally

Requires Verilator 5 or later and a C++ compiler. From the project directory:

```sh
verilator --binary --timing --trace -Wno-fatal \
  --top-module up_down_counter_tb_top \
  --Mdir /tmp/up_down_counter_obj \
  design.sv testbench.sv

cd /tmp
/tmp/up_down_counter_obj/Vup_down_counter_tb_top
```

The simulation writes `dump.vcd` in the working directory and prints `=== ALL CHECKS PASSED ===` for the fixed design.

## Test Coverage

- Reset at startup and during counting; reset priority over load and enable.
- Load priority over enable in both directions, including minimum, maximum, middle, and current values.
- Up/down counting, direction changes, and both wraparound boundaries.
- Hold behavior while disabled.
- Scoreboard prediction and comparison on every clock cycle.
