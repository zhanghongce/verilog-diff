module full_case_block_dut(
  input wire [1:0] select,
  input wire a,
  input wire b,
  output reg y_plain,
  output reg y_comment,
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
      /* synopsys full_case */
      2'd0: y_comment = a;
      2'd1: y_comment = b;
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
