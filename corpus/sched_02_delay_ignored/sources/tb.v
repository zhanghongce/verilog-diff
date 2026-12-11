module tb;
  initial begin
    $display("OBS before_delay time=%0d", $time);
    #10 $display("OBS after_delay time=%0d", $time);
    $finish;
  end
endmodule
