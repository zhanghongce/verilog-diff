module tb;
  reg [1:0] select;
  reg a;
  reg b;
  wire y_plain;
  wire y_synopsys;
  wire y_attribute;

  parallel_case_variants_dut u_dut(
    .select(select),
    .a(a),
    .b(b),
    .y_plain(y_plain),
    .y_synopsys(y_synopsys),
    .y_attribute(y_attribute)
  );

  initial begin
    select = 2'd3;
    a = 1'b1;
    b = 1'b0;
    #0 $display("OBS parallel_case plain=%b synopsys=%b attribute=%b",
                y_plain, y_synopsys, y_attribute);
    $finish;
  end
endmodule
