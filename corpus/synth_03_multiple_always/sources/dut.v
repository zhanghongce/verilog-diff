module multi_always_dut(
  input wire a,
  output reg y
);
  always @* begin
    y = a;
  end

  always @* begin
    y = ~a;
  end
endmodule
