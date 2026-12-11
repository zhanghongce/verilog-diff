module tb;
  reg [7:0] counter;

  function [7:0] next_value;
    input [7:0] unused;
    begin
      counter = counter + 8'd1;
      next_value = counter;
    end
  endfunction

  task show_arguments;
    input [7:0] first;
    input [7:0] second;
    begin
      $display("OBS argument_order first=%h second=%h counter=%h", first, second, counter);
    end
  endtask

  initial begin
    counter = 8'd0;
    show_arguments(next_value(8'd0), next_value(8'd0));
    $finish;
  end
endmodule
