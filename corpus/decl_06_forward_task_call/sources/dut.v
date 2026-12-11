module forward_task_dut(
  input wire [7:0] a,
  output reg [7:0] y
);
  always @* begin
    invert_task(a, y);
  end

  task invert_task;
    input [7:0] value;
    output [7:0] result;
    begin
      result = ~value;
    end
  endtask
endmodule
