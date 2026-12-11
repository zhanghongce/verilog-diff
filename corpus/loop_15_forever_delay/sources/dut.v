module forever_delay_dut(output reg q);
  initial begin
    q = 1'b0;
  end

  always begin
    #5 q = ~q;
  end
endmodule
