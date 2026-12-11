module tb;
  integer value;

  initial begin
    value = 0;
    fork
      begin
        value = value + 1;
        $display("OBS fork_first value=%0d", value);
      end
      begin
        value = value + 10;
        $display("OBS fork_second value=%0d", value);
      end
    join
    $display("OBS fork_final value=%0d", value);
`ifndef YOSYS
    $finish;
`endif
  end
endmodule
