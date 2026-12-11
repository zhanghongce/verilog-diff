module tb;
  reg start;
  wire value;

  cross_process_nba_dut u_dut(.start(start), .value(value));

  initial begin
    start = 1'b0;
    #1 start = 1'b1;
    #1 begin
    $display("OBS cross_process_nba value=%b", value);
    $finish;
    end
  end
endmodule
