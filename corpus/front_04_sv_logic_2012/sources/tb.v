module dut(input logic a, output logic y);
  assign y = a;
endmodule

module tb;
  logic a;
  wire y;
  reg done;

  dut u_dut(.a(a), .y(y));

  initial begin
    a = 1'b1;
    done = 1'b0;
    done <= 1'b1;
`ifndef YOSYS
  end

  always @(posedge done) begin
    $display("OBS logic_mode y=%b", y);
    $finish;
`endif
  end
endmodule
