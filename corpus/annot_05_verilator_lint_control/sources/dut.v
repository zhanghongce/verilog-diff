/* verilator lint_off DECLFILENAME */
/* verilator lint_off WIDTH */
module lint_control_dut(
  input wire [7:0] a,
  output wire [7:0] y
);
  assign y = a[3:0];
endmodule
/* verilator lint_on WIDTH */
/* verilator lint_on DECLFILENAME */
