module cross_process_nba_dut(
  input wire start,
  output reg value
);
  initial begin
    value = 1'b0;
  end

  always @(posedge start) begin
    value <= 1'b0;
  end

  always @(posedge start) begin
    value <= 1'b1;
  end
endmodule
