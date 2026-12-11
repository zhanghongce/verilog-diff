module wire_reg_conflict_dut(output wire [7:0] y);
  wire [7:0] signal;
  reg [7:0] signal;
  assign signal = 8'ha5;
  assign y = signal;
endmodule
