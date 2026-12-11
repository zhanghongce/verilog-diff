module strength_conflict_dut(output wire y);
  assign (supply0, supply1) y = 1'b0;
  assign (strong0, strong1) y = 1'b1;
endmodule
