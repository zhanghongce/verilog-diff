module tb;
  reg [1:0] select;
  reg a;
  reg b;
  wire y_plain;
  wire y_comment;
  wire y_attribute;

  full_case_block_dut u_dut(
    .select(select),
    .a(a),
    .b(b),
    .y_plain(y_plain),
    .y_comment(y_comment),
    .y_attribute(y_attribute)
  );

  initial begin
    select = 2'd2;
    a = 1'b1;
    b = 1'b0;
    #0 $display("OBS full_case_block plain=%b comment=%b attribute=%b",
                y_plain, y_comment, y_attribute);
    $finish;
  end
endmodule
