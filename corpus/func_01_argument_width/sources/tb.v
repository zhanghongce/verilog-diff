module tb;
  reg [7:0] x;
  wire [7:0] y;
  reg done;

  function_dut u_dut(.x(x), .y(y));

  initial begin
    x = 8'ha5;
    done = 1'b0;
    done <= 1'b1;
  end

  always @(posedge done) begin
    $display("OBS function_result y=%h", y);
    $finish;
  end
endmodule
