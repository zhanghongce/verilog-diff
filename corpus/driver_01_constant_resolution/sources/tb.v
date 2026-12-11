module tb;
  wire y00;
  wire y11;
  wire y01;
  wire y10;
  wire yz0;
  wire yz1;
  wire yzz;
  wire y0z;

  constant_resolution_dut u_dut(
    .y00(y00),
    .y11(y11),
    .y01(y01),
    .y10(y10),
    .yz0(yz0),
    .yz1(yz1),
    .yzz(yzz),
    .y0z(y0z)
  );

  initial begin
    #0 begin
      $display("OBS constants y00=%b", y00);
      $display("OBS constants y11=%b", y11);
      $display("OBS constants y01=%b", y01);
      $display("OBS constants y10=%b", y10);
      $display("OBS constants yz0=%b", yz0);
      $display("OBS constants yz1=%b", yz1);
      $display("OBS constants yzz=%b", yzz);
      $display("OBS constants y0z=%b", y0z);
    end
    $finish;
  end
endmodule
