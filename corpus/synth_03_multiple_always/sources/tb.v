module tb;
  reg a;
  wire y;
  reg done;

  multi_always_dut u_dut(.a(a), .y(y));

  initial begin
    a = 1'b1;
    done = 1'b0;
    done <= 1'b1;
  end

  always @(posedge done) begin
    $display("OBS multiple_always y=%b", y);
    $finish;
  end
endmodule
