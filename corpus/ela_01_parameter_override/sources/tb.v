module tb;
  reg [7:0] i;
  wire [7:0] o;
  reg done;

  width_dut #(.WIDTH(8)) u_dut(.i(i), .o(o));

  initial begin
    i = 8'ha5;
    done = 1'b0;
    done <= 1'b1;
  end

  always @(posedge done) begin
    $display("OBS parameter_width o=%h", o);
    $finish;
  end
endmodule
