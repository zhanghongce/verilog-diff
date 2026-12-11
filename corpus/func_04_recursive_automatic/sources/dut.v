module recursive_function_dut(
  input wire [7:0] n,
  output wire [15:0] y
);
  function automatic [15:0] factorial;
    input [7:0] value;
    begin
      if (value <= 1)
        factorial = 16'd1;
      else
        factorial = value * factorial(value - 1);
    end
  endfunction

  assign y = factorial(n);
endmodule
