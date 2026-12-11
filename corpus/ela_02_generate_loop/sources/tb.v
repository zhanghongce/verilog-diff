module tb;
  reg [3:0] a;
  wire [3:0] y;
  reg done;

  generate_dut u_dut(.a(a), .y(y));

  initial begin
    a = 4'b1101;
    done = 1'b0;
    done <= 1'b1;
  end

  always @(posedge done) begin
    $display("OBS generate_reverse y=%b", y);
    $finish;
  end
endmodule
