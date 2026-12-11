module tb;
  reg a;
  reg b;
  wire y_and;
  wire y_or;
  reg done;

  wired_dut u_dut(.a(a), .b(b), .y_and(y_and), .y_or(y_or));

  initial begin
    a = 1'b0;
    b = 1'b1;
    done = 1'b0;
    done <= 1'b1;
  end

  always @(posedge done) begin
    $display("OBS wired_and=%b wired_or=%b", y_and, y_or);
    $finish;
  end
endmodule
