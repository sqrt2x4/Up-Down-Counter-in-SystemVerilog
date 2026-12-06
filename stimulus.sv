// up_down_counter_stimulus.sv
//
// Directed test sequence for the up/down counter. Owns the `tb`
// modport (the only block allowed to drive the DUT's inputs) and
// applies every scenario from the verification plan: reset (held
// >= 2 cycles), priority collisions, up/down counting, direction
// changes, both wrap boundaries, hold behaviour, and a variety of
// loaded values.
//
// Inputs are driven on the falling edge of clk, half a cycle away
// from the rising edge that samples them, to avoid race conditions.

module up_down_counter_stimulus (
  up_down_counter_if.tb dut_if
);

  task automatic drive(
    logic       rst_n_i,
    logic       en_i,
    logic       up_down_i,
    logic       load_i,
    logic [3:0] load_val_i
  );
    @(negedge dut_if.clk);
    dut_if.rst_n    = rst_n_i;
    dut_if.en       = en_i;
    dut_if.up_down  = up_down_i;
    dut_if.load     = load_i;
    dut_if.load_val = load_val_i;
  endtask

  task automatic check_count(logic [3:0] expected, string message);
    @(posedge dut_if.clk);
    #1;
    assert (dut_if.count === expected)
      else $error("%s: count=%0d expected=%0d", message, dut_if.count, expected);
  endtask

  initial begin
    $display("=== up_down_counter_stimulus start ===");

    // Safe defaults asserted from time 0, so even the very first
    // rising edge (before any negedge has occurred) sees reset
    // active rather than X/undefined inputs.
    dut_if.rst_n    = 0;
    dut_if.en       = 0;
    dut_if.up_down  = 1;
    dut_if.load     = 0;
    dut_if.load_val = 4'h0;

    // 1) Reset held for (at least) 2 full clock cycles before use.
    drive(0, 0, 1, 0, 0); // covers 2nd reset cycle
    check_count(4'h0, "count not 0 after reset");

    // release reset, still disabled -> holds at 0
    drive(1, 0, 1, 0, 0);

    // 2) Basic count up
    drive(1, 1, 1, 0, 0);
    drive(1, 1, 1, 0, 0);
    drive(1, 1, 1, 0, 0);

    // 3) Basic count down
    drive(1, 1, 0, 0, 0);
    drive(1, 1, 0, 0, 0);

    // 4) Change direction between cycles
    drive(1, 1, 1, 0, 0);
    drive(1, 1, 0, 0, 0);
    drive(1, 1, 1, 0, 0);

    // 5) Load a variety of values: min, max, mid, current
    drive(1, 0, 1, 1, 4'h0);
    drive(1, 0, 1, 1, 4'hF);
    drive(1, 0, 1, 1, 4'h5);
    drive(1, 0, 1, 1, dut_if.count); // load == current value

    // 6) Priority: load must win over en, both directions
    drive(1, 1, 1, 1, 4'hA);
    check_count(4'hA, "load did not win over en (up)");
    drive(1, 1, 0, 1, 4'h3);
    check_count(4'h3, "load did not win over en (down)");

    // 7) Boundary: wrap up, 15 -> 0
    drive(1, 0, 1, 1, 4'hF);
    drive(1, 1, 1, 0, 0);
    check_count(4'h0, "up-wrap from 15 failed");

    // 8) Boundary: wrap down, 0 -> 15
    drive(1, 0, 1, 1, 4'h0);
    drive(1, 1, 0, 0, 0);
    check_count(4'hF, "down-wrap from 0 failed");

    // 9) Hold behaviour: en=0 must freeze count regardless of other inputs
    begin
      logic [3:0] held = dut_if.count;
      drive(1, 0, 1, 0, 0);
      drive(1, 0, 0, 0, 0); // up_down toggles but en=0 -> must still hold
      check_count(held, "counter changed while disabled");
    end

    // 10) Reset wins even with load and en both asserted
    drive(1, 1, 1, 0, 0);
    drive(0, 1, 1, 1, 4'hC);
    check_count(4'h0, "reset did not take top priority");

    // hold reset for 2 full cycles here too, per convention
    drive(0, 1, 1, 1, 4'hC);

    repeat (3) @(posedge dut_if.clk);

    $display("=== up_down_counter_stimulus done ===");
    $finish;
  end

endmodule : up_down_counter_stimulus
