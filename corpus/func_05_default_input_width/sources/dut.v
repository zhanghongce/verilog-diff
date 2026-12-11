module default_function_arg_dut(
  input wire [7:0] x,
  output wire [7:0] y
);
  function [7:0] one_bit_arg;
    input arg;
    begin
      one_bit_arg = {7'b0, arg};
    end
  endfunction

  assign y = one_bit_arg(x);
endmodule
