module tb;
  reg [7:0] in;
  wire [7:0] out;
  reg done;

  defparam_top u_dut(.in(in), .out(out));

  initial begin
    in = 8'ha5;
    done = 1'b0;
    done <= 1'b1;
  end

  always @(posedge done) begin
    $display("OBS defparam_width out=%h", out);
    $finish;
  end
endmodule
