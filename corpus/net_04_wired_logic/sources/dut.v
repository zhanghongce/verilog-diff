module wired_dut(
  input wire a,
  input wire b,
  output wand y_and,
  output wor y_or
);
  assign y_and = a;
  assign y_and = b;
  assign y_or = a;
  assign y_or = b;
endmodule
