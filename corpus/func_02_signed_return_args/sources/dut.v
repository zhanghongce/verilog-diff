module function_sign_dut(
  input wire [7:0] x,
  output wire [15:0] unsigned_arg_return,
  output wire [15:0] signed_arg_return,
  output wire [15:0] signed_narrow_arg_return
);
  function [15:0] unsigned_arg;
    input [7:0] arg;
    begin
      unsigned_arg = arg;
    end
  endfunction

  function signed [15:0] signed_arg;
    input signed [7:0] arg;
    begin
      signed_arg = arg;
    end
  endfunction

  function signed [15:0] signed_narrow_arg;
    input signed [3:0] arg;
    begin
      signed_narrow_arg = arg;
    end
  endfunction

  assign unsigned_arg_return = unsigned_arg(x);
  assign signed_arg_return = signed_arg(x);
  assign signed_narrow_arg_return = signed_narrow_arg(x);
endmodule
