module memory_dut(
  input wire [2:0] address,
  output wire [7:0] data
);
  reg [7:0] memory [0:3];

  initial begin
    memory[0] = 8'ha5;
    memory[1] = 8'h5a;
    memory[2] = 8'h3c;
    memory[3] = 8'hc3;
  end

  assign data = memory[address];
endmodule
