// up_down_counter_scoreboard.sv
//
// Passive checker: never drives the DUT, only observes it through the
// interface's `monitor` modport. Every rising edge it compares the
// counter's current value against the prediction made from the
// previous cycle's inputs, using the golden reference model.

import up_down_counter_ref_model_pkg::*;

module up_down_counter_scoreboard (
  up_down_counter_if.monitor dut_if
);

  logic [3:0] prev_expected;
  bit         checking = 0; // gates off the very first edge (no prior prediction yet)
  int         errors   = 0;

  always @(posedge dut_if.clk) begin
    if (checking && dut_if.count !== prev_expected) begin
      errors++;
      $error("[%0t] MISMATCH: dut.count=%0d expected=%0d  (rst_n=%0b load=%0b load_val=%0d en=%0b up_down=%0b)",
             $time, dut_if.count, prev_expected,
             dut_if.rst_n, dut_if.load, dut_if.load_val, dut_if.en, dut_if.up_down);
    end
    prev_expected = next_count(dut_if.rst_n, dut_if.load, dut_if.load_val,
                                dut_if.en, dut_if.up_down, dut_if.count);
    checking = 1;
  end

  final begin
    if (errors == 0) $display("=== ALL CHECKS PASSED ===");
    else             $display("=== %0d CHECK(S) FAILED ===", errors);
  end

endmodule : up_down_counter_scoreboard
