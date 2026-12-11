module tb;
  wire [7:0] y;

  initial begin
    #0 $display("OBS undriven y=%b", y);
    $finish;
  end
endmodule
