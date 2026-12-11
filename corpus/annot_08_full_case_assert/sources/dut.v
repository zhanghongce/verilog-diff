module full_case_assert_dut(
  input wire [1:0] select,
  input wire a,
  input wire b,
  output reg y
);
  always @* begin
    case (select)
      // synopsys full_case
      2'd0: y = a;
      2'd1: y = b;
    endcase
  end
endmodule
