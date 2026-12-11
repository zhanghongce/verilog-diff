module exclusive_always_dut(
  input wire select,
  input wire [7:0] a,
  input wire [7:0] b,
  output reg [7:0] y
);
  always @* begin
    if (select)
      y = a;
  end

  always @* begin
    if (!select)
      y = b;
  end
endmodule
