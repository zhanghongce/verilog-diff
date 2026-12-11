module division_edge_dut(
  input signed [7:0] s_a,
  input signed [7:0] s_b,
  input wire [7:0] u_a,
  input wire [7:0] u_b,
  output wire [15:0] div_context16,
  output wire [7:0] div_8,
  output wire [15:0] mod_context16,
  output wire [15:0] mixed_div,
  output wire [15:0] unsigned_div,
  output wire [7:0] min_div_minus_one_8
);
  assign div_context16 = s_a / s_b;
  assign div_8 = s_a / s_b;
  assign mod_context16 = s_a % s_b;
  assign mixed_div = s_a / u_b;
  assign unsigned_div = u_a / u_b;
  assign min_div_minus_one_8 = s_a / -8'sd1;
endmodule
