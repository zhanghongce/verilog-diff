module delay_dut(
  input wire a,
  output wire y
);
  assign #5 y = a;
endmodule
