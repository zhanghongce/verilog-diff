module synth_task_dut(
  input wire [7:0] x,
  output reg [7:0] y,
  output reg [7:0] z
);
  task assign_signed;
    input signed [3:0] value;
    output [7:0] result;
    begin
      result = value;
    end
  endtask

  task assign_unsigned;
    input [3:0] value;
    output [7:0] result;
    begin
      result = value;
    end
  endtask

  always @* begin
    assign_signed(x[3:0], y);
    assign_unsigned(x[3:0], z);
  end
endmodule
