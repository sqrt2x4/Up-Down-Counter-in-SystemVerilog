// up_down_counter_if.sv
//
// Bundles every up_down_counter signal into one interface so the DUT
// and the testbench always agree on direction/width, and so adding a
// signal later only means touching one place.

interface up_down_counter_if (input logic clk);
  logic       rst_n;
  logic       en;
  logic       up_down;
  logic       load;
  logic [3:0] load_val;
  logic [3:0] count;

  modport dut (
    input  clk, rst_n, en, up_down, load, load_val,
    output count
  );

  modport tb (
    input  clk, count,
    output rst_n, en, up_down, load, load_val
  );

  // Read-only view for passive observers (scoreboards, monitors):
  // never drives anything, so it can safely coexist with the tb modport.
  modport monitor (
    input clk, rst_n, en, up_down, load, load_val, count
  );

endinterface : up_down_counter_if
