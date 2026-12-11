module tb;
  reg [7:0] state;
  reg [7:0] first;
  reg [7:0] second;

  function [7:0] bump;
    input [7:0] unused;
    begin
      state = state + 8'd1;
      bump = state;
    end
  endfunction

  initial begin
    state = 8'd0;
    first = bump(8'd0);
    second = bump(8'd0);
    $display("OBS global_side_effect first=%h second=%h state=%h", first, second, state);
    $finish;
  end
endmodule
