module tb;
  reg [1:0] select;
  reg a;
  reg b;
  wire y;
  reg done;

  case_dut u_dut(.select(select), .a(a), .b(b), .y(y));

  initial begin
    select = 2'd2;
    a = 1'b1;
    b = 1'b0;
    done = 1'b0;
    done <= 1'b1;
  end

  always @(posedge done) begin
    $display("OBS case_without_default y=%b", y);
    $finish;
  end
endmodule
