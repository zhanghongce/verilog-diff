module forward_function_dut(
  input wire [7:0] a,
  output wire [7:0] y
);
  assign y = invert_byte(a);

  function [7:0] invert_byte;
    input [7:0] value;
    begin
      invert_byte = ~value;
    end
  endfunction
endmodule
