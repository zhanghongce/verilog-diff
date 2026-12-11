module tb;
  wire y;
  reg done;

  multi_driver_dut u_dut(.y(y));

  initial begin
    done = 1'b0;
    done <= 1'b1;
  end

  always @(posedge done) begin
    $display("OBS conflicting_drivers y=%b", y);
    $finish;
  end
endmodule
