module dut(
  input wire a,
  input wire b,
  output reg y
);
  always @* begin
    if (a)
      y = b;
  end
endmodule
