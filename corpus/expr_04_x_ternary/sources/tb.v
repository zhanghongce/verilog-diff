module tb;
  reg condition;
  reg [3:0] result;

  initial begin
    condition = 1'bx;
    result = condition ? 4'b1010 : 4'b0101;
    $display("OBS ternary_unknown result=%b", result);
    $finish;
  end
endmodule
