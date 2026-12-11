module tb;
  reg [15:0] result;

  task automatic factorial;
    input [7:0] value;
    output [15:0] factorial_result;
    reg [15:0] sub_result;
    begin
      if (value <= 1)
        factorial_result = 16'd1;
      else begin
        factorial(value - 1, sub_result);
        factorial_result = value * sub_result;
      end
    end
  endtask

  initial begin
    result = 16'd0;
    factorial(8'd5, result);
    $display("OBS recursive_task result=%h", result);
    $finish;
  end
endmodule
