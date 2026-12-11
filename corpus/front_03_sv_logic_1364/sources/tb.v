module dut(input logic a, output logic y);
  assign y = a;
endmodule

module tb;
  logic a;
  wire y;

  dut u_dut(.a(a), .y(y));

  initial begin
    a = 1'b1;
    $strobe("OBS logic_mode y=%b", y);
`ifndef YOSYS
    $finish;
`endif
  end
endmodule
