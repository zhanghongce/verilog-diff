module tb;
  reg [7:0] never_value;
  reg [7:0] conditional_value;

  task no_assignment;
    output [7:0] result;
    input [7:0] unused;
    begin
    end
  endtask

  task conditional_assignment;
    output [7:0] result;
    input take;
    begin
      if (take)
        result = 8'ha5;
    end
  endtask

  initial begin
    never_value = 8'h5a;
    no_assignment(never_value, 8'h00);
    $display("OBS unassigned never=%h", never_value);

    conditional_value = 8'h5a;
    conditional_assignment(conditional_value, 1'b0);
    $display("OBS conditional value=%h", conditional_value);
    $finish;
  end
endmodule
