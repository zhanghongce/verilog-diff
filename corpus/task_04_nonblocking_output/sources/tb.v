module tb;
  reg [7:0] input_value;
  reg [7:0] output_value;

  task add_one_nba;
    input [7:0] source;
    output [7:0] result;
    begin
      result <= source + 8'd1;
    end
  endtask

  initial begin
    input_value = 8'h05;
    output_value = 8'h00;
    add_one_nba(input_value, output_value);
    $display("OBS task_nba immediate=%h", output_value);
    #1 $display("OBS task_nba settled=%h", output_value);
    $finish;
  end
endmodule
