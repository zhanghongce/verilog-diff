module tb;
  reg [7:0] input_value;
  reg [7:0] output_value;
  reg [15:0] observed_time;

  task delayed_add;
    input [7:0] source;
    output [7:0] result;
    output [15:0] finish_time;
    begin
      #5 result = source + 8'd1;
      finish_time = $time;
    end
  endtask

  initial begin
    input_value = 8'h05;
    output_value = 8'h00;
    observed_time = 16'd0;
    delayed_add(input_value, output_value, observed_time);
    $display("OBS delayed_task output=%h time=%0d", output_value, observed_time);
    $finish;
  end
endmodule
