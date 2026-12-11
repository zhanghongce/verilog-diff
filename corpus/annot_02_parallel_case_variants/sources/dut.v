module parallel_case_variants_dut(
  input wire [1:0] select,
  input wire a,
  input wire b,
  output reg y_plain,
  output reg y_synopsys,
  output reg y_attribute
);
  always @* begin
    y_plain = 1'b0;
    casez (select)
      2'b?1: y_plain = a;
      2'b1?: y_plain = b;
    endcase
  end

  always @* begin
    y_synopsys = 1'b0;
    casez (select)
      // synopsys parallel_case
      2'b?1: y_synopsys = a;
      2'b1?: y_synopsys = b;
    endcase
  end

  always @* begin
    y_attribute = 1'b0;
    (* parallel_case *)
    casez (select)
      2'b?1: y_attribute = a;
      2'b1?: y_attribute = b;
    endcase
  end
endmodule
