// 4-bit up/down counter with synchronous load.
// See design_spec.md, section 2.
//
// Bug fix: the down-count branch previously guarded on
// `count != 4'd0`, which made the counter hold at 0 instead of
// wrapping to 15 as the spec requires. Removing the guard lets the
// 4-bit unsigned subtraction wrap on its own (0 - 1 = 15), the same
// way the up-count branch already relies on overflow to wrap
// 15 -> 0.

// ===== FIXED =====
module up_down_counter (
  input logic clk,
  input logic rst_n,
  input logic en,
  input logic up_down,
  input logic load,
  input logic [3:0] load_val,
  output logic [3:0] count
);
  always_ff @(posedge clk) begin
    if (!rst_n) begin
      count <= 4'd0;
    end else if (load) begin
      count <= load_val;
    end else if (en) begin
      if (up_down)
        count <= count + 4'd1;
      else
        count <= count - 4'd1;
    end
  end
endmodule


// ===== ORIGINAL (buggy) =====
// module up_down_counter (
//   input logic clk,
//   input logic rst_n,
//   input logic en,
//   input logic up_down,
//   input logic load,
//   input logic [3:0] load_val,
//   output logic [3:0] count
// );
//   always_ff @(posedge clk) begin
//     if (!rst_n) begin
//       count <= 4'd0;
//     end else if (load) begin
//       count <= load_val;
//     end else if (en) begin
//       if (up_down)
//         count <= count + 4'd1;
//       else if (count != 4'd0)
//         count <= count - 4'd1;
//     end
//   end
// endmodule