module tb;
  reg [1:0] select;
  reg a;
  reg b;
  wire y;

  parallel_case_assert_dut u_dut(.select(select), .a(a), .b(b), .y(y));

  initial begin
    select = 2'd3;
    a = 1'b1;
    b = 1'b0;
    #0 $display("OBS parallel_case_assert y=%b", y);
    $finish;
  end
endmodule
