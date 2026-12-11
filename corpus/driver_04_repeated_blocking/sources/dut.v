module repeated_blocking_dut(
  input wire [7:0] a,
  output reg [7:0] y_chain,
  output reg [7:0] y_final,
  output reg [7:0] y_partial
);
  always @* begin
    y_chain = 8'h00;
    y_chain = a;
    y_chain = ~a;
  end

  always @* begin
    y_final = a;
    y_final = 8'h5a;
  end

  always @* begin
    y_partial = 8'h00;
    y_partial[3:0] = a[3:0];
  end
endmodule
