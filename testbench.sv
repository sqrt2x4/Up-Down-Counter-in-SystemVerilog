// testbench.sv
//
// Top-level testbench: generates the clock, instantiates the
// interface and DUT, and wires in the passive scoreboard and the
// stimulus generator. This is the file to set as top in EDA
// Playground, alongside the real (possibly buggy) design.sv.

`timescale 1ns/1ps
`include "golden_package.sv"
`include "interface.sv"
`include "scoreboard.sv"
`include "stimulus.sv"

module up_down_counter_tb_top;

  logic clk = 0;
  always #5 clk = ~clk;   // 100 MHz

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, up_down_counter_tb_top);
  end

  up_down_counter_if dut_if (.clk(clk));

  // DUT instance - adjust instance/port names if yours differ.
  up_down_counter dut (
    .clk      (dut_if.clk),
    .rst_n    (dut_if.rst_n),
    .en       (dut_if.en),
    .up_down  (dut_if.up_down),
    .load     (dut_if.load),
    .load_val (dut_if.load_val),
    .count    (dut_if.count)
  );

  up_down_counter_scoreboard scoreboard (.dut_if(dut_if.monitor));
  up_down_counter_stimulus   stimulus   (.dut_if(dut_if.tb));

endmodule : up_down_counter_tb_top
