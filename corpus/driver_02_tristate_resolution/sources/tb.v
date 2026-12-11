module tb;
  reg enable0;
  reg enable1;
  reg data0;
  reg data1;
  wire y;

  tristate_resolution_dut u_dut(
    .enable0(enable0),
    .enable1(enable1),
    .data0(data0),
    .data1(data1),
    .y(y)
  );

  initial begin
    enable0 = 0;
    enable1 = 0;
    data0 = 0;
    data1 = 1;
    #1 $display("OBS both_off y=%b", y);

    enable0 = 1;
    enable1 = 0;
    data0 = 0;
    #1 $display("OBS zero_and_z y=%b", y);

    data0 = 1;
    #1 $display("OBS one_and_z y=%b", y);

    enable1 = 1;
    data0 = 0;
    data1 = 1;
    #1 $display("OBS zero_one y=%b", y);

    data0 = 1;
    data1 = 0;
    #1 $display("OBS one_zero y=%b", y);

    data0 = 0;
    data1 = 0;
    #1 $display("OBS both_zero y=%b", y);

    data0 = 1;
    data1 = 1;
    #1 $display("OBS both_one y=%b", y);
    $finish;
  end
endmodule
