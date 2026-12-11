module review_only(
  input wire [1:0] select,
  input wire a,
  input wire b,
  output reg y
);
  always @* begin
    case (select)
      2'd0: y = a;
      2'd1: y = b;
    endcase
  end
endmodule
