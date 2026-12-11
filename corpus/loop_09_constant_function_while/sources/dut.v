module constant_while_function_dut(output wire [7:0] y);
  function [7:0] reverse_constant;
    input [7:0] value;
    integer i;
    begin
      reverse_constant = 8'h00;
      i = 0;
      while (i < 8) begin
        reverse_constant[i] = value[7-i];
        i = i + 1;
      end
    end
  endfunction

  assign y = reverse_constant(8'h96);
endmodule
