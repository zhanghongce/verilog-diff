module one_output_dut(output wire y);
  assign y = 1'b1;
endmodule

module module_output_conflict_dut(output wire y);
  assign y = 1'b0;
  one_output_dut u_driver(.y(y));
endmodule
