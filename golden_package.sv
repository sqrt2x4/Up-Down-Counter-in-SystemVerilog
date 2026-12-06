// up_down_counter_ref_model_pkg.sv
//
// Golden reference model for the up/down counter. Mirrors the
// priority rules from the spec exactly:
//   rst_n > load > (en & up_down) > (en & !up_down) > hold
//
// Kept in its own package so the scoreboard (and nothing else) can
// import just this one function, independent of any interface or
// module hierarchy.

package up_down_counter_ref_model_pkg;

  function automatic logic [3:0] next_count(
    input logic       rst_n_i,
    input logic       load_i,
    input logic [3:0] load_val_i,
    input logic       en_i,
    input logic       up_down_i,
    input logic [3:0] current_i
  );
    if (!rst_n_i)                 next_count = 4'h0;
    else if (load_i)               next_count = load_val_i;
    else if (en_i && up_down_i)    next_count = current_i + 4'h1;
    else if (en_i && !up_down_i)   next_count = current_i - 4'h1;
    else                            next_count = current_i;
  endfunction

endpackage : up_down_counter_ref_model_pkg
