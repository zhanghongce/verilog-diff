module tb;
  reg [7:0] input_value;
  reg [7:0] output_value;
  reg [7:0] inout_value;
  reg [7:0] aliased;
  reg [7:0] first_output;
  reg [7:0] second_output;

  task add_one;
    input [7:0] source;
    output [7:0] result;
    begin
      result = source + 8'd1;
    end
  endtask

  task increment;
    inout [7:0] value;
    begin
      value = value + 8'd1;
    end
  endtask

  task two_outputs;
    input [7:0] source;
    output [7:0] first;
    output [7:0] second;
    begin
      first = source + 8'd1;
      second = source + 8'd2;
    end
  endtask

  initial begin
    input_value = 8'h05;
    output_value = 8'h00;
    add_one(input_value, output_value);
    $display("OBS basic input=%h output=%h", input_value, output_value);

    inout_value = 8'h05;
    increment(inout_value);
    $display("OBS inout value=%h", inout_value);

    aliased = 8'h05;
    add_one(aliased, aliased);
    $display("OBS alias value=%h", aliased);

    aliased = 8'h05;
    two_outputs(aliased, aliased, second_output);
    $display("OBS multi_alias first=%h second=%h", aliased, second_output);
    $finish;
  end
endmodule
