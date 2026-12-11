module function_dut(
  input wire [7:0] x,
  output wire [7:0] y
);
  function [3:0] low_nibble;
    input [3:0] arg;
    begin
      low_nibble = arg;
    end
  endfunction

  assign y = low_nibble(x);
endmodule
