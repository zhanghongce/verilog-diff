module tb;
  reg [1:0] select;
  reg a;
  reg b;
  wire y_plain;
  wire y_synopsys;
  wire y_synthesis;
  wire y_attribute;

  full_case_variants_dut u_dut(
    .select(select),
    .a(a),
    .b(b),
    .y_plain(y_plain),
    .y_synopsys(y_synopsys),
    .y_synthesis(y_synthesis),
    .y_attribute(y_attribute)
  );

  initial begin
    select = 2'd2;
    a = 1'b1;
    b = 1'b0;
    #0 begin
      $display("OBS full_case plain=%b synopsys=%b synthesis=%b attribute=%b",
               y_plain, y_synopsys, y_synthesis, y_attribute);
    end
    $finish;
  end
endmodule
