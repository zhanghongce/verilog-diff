module tb;
  reg [7:0] static_value;
  reg [7:0] automatic_value;

  task static_counter;
    input initialize;
    output [7:0] result;
    reg [7:0] count;
    begin
      if (initialize)
        count = 8'd0;
      count = count + 8'd1;
      result = count;
    end
  endtask

  task automatic automatic_counter;
    input initialize;
    output [7:0] result;
    reg [7:0] count;
    begin
      if (initialize)
        count = 8'd0;
      count = count + 8'd1;
      result = count;
    end
  endtask

  initial begin
    static_counter(1'b1, static_value);
    $display("OBS static_task call1=%h", static_value);
    static_counter(1'b0, static_value);
    $display("OBS static_task call2=%h", static_value);
    static_counter(1'b0, static_value);
    $display("OBS static_task call3=%h", static_value);

    automatic_counter(1'b1, automatic_value);
    $display("OBS automatic_task call1=%h", automatic_value);
    automatic_counter(1'b1, automatic_value);
    $display("OBS automatic_task call2=%h", automatic_value);
    $finish;
  end
endmodule
