module procedural_inference_dut(
  input wire [7:0] a,
  output reg [7:0] y
);
  always @* begin
    hidden_variable = a;
    y = hidden_variable;
  end
endmodule
