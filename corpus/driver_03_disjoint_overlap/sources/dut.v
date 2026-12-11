module slice_driver_dut(
  input wire [7:0] a,
  input wire [3:0] b,
  output wire [7:0] y_disjoint,
  output wire [7:0] y_overlap
);
  assign y_disjoint[7:4] = a[7:4];
  assign y_disjoint[3:0] = b;

  assign y_overlap = a;
  assign y_overlap[3:0] = b;
endmodule
