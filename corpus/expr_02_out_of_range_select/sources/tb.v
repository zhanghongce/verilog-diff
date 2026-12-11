module tb;
  reg [7:0] value;
  reg selected;
  reg [3:0] selected_slice;

  initial begin
    value = 8'ha5;
    selected = value[8];
    selected_slice = value[11:8];
    $display("OBS out_of_range_bit=%b", selected);
    $display("OBS out_of_range_slice=%b", selected_slice);
    $finish;
  end
endmodule
