module use_before_wire_dut(
  input wire [7:0] a,
  output wire [7:0] y
);
  assign y = temporary;
  wire [7:0] temporary;
  assign temporary = a;
endmodule
