module duplicate_wire_dut(output wire [7:0] y);
  wire [7:0] temporary;
  wire [7:0] temporary;
  assign temporary = 8'ha5;
  assign y = temporary;
endmodule
