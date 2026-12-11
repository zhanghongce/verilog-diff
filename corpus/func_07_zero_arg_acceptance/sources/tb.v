module tb;
  function [7:0] constant_function;
    begin
      constant_function = 8'ha5;
    end
  endfunction

  reg [7:0] result;

  initial begin
    result = constant_function();
    $display("OBS zero_arg result=%h", result);
`ifndef YOSYS
    $finish;
`endif
  end
endmodule
