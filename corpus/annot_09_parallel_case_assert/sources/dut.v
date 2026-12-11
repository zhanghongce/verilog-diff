module parallel_case_assert_dut(
  input wire [1:0] select,
  input wire a,
  input wire b,
  output reg y
);
  always @* begin
    y = 1'b0;
    casez (select)
      // synopsys parallel_case
      2'b?1: y = a;
      2'b1?: y = b;
    endcase
  end
endmodule
