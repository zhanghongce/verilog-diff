module tb;
  function [7:0] static_counter;
    input initialize;
    reg [7:0] count;
    begin
      if (initialize)
        count = 8'd0;
      count = count + 8'd1;
      static_counter = count;
    end
  endfunction

  function automatic [7:0] automatic_counter;
    input initialize;
    reg [7:0] count;
    begin
      if (initialize)
        count = 8'd0;
      count = count + 8'd1;
      automatic_counter = count;
    end
  endfunction

  initial begin
    $display("OBS static_call1=%h", static_counter(1'b1));
    $display("OBS static_call2=%h", static_counter(1'b0));
    $display("OBS static_call3=%h", static_counter(1'b0));
    $display("OBS automatic_call1=%h", automatic_counter(1'b1));
    $display("OBS automatic_call2=%h", automatic_counter(1'b1));
    $finish;
  end
endmodule
