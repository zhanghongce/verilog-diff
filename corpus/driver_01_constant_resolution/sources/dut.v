module constant_resolution_dut(
  output wire y00,
  output wire y11,
  output wire y01,
  output wire y10,
  output wire yz0,
  output wire yz1,
  output wire yzz,
  output wire y0z
);
  assign y00 = 1'b0;
  assign y00 = 1'b0;
  assign y11 = 1'b1;
  assign y11 = 1'b1;
  assign y01 = 1'b0;
  assign y01 = 1'b1;
  assign y10 = 1'b1;
  assign y10 = 1'b0;
  assign yz0 = 1'bz;
  assign yz0 = 1'b0;
  assign yz1 = 1'bz;
  assign yz1 = 1'b1;
  assign yzz = 1'bz;
  assign yzz = 1'bz;
  assign y0z = 1'b0;
  assign y0z = 1'bz;
endmodule
