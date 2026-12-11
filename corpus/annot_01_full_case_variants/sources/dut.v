module full_case_variants_dut(
  input wire [1:0] select,
  input wire a,
  input wire b,
  output reg y_plain,
  output reg y_synopsys,
  output reg y_synthesis,
  output reg y_attribute
);
  always @* begin
    case (select)
      2'd0: y_plain = a;
      2'd1: y_plain = b;
    endcase
  end

  always @* begin
    case (select)
      // synopsys full_case
      2'd0: y_synopsys = a;
      2'd1: y_synopsys = b;
    endcase
  end

  always @* begin
    case (select)
      // synthesis full_case
      2'd0: y_synthesis = a;
      2'd1: y_synthesis = b;
    endcase
  end

  always @* begin
    (* full_case *)
    case (select)
      2'd0: y_attribute = a;
      2'd1: y_attribute = b;
    endcase
  end
endmodule
