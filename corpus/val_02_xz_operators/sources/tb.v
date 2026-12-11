module tb;
  reg [3:0] v;

  initial begin
    v = 4'b10xz;
    $display("OBS value=%b", v);
    $display("OBS not=%b", ~v);
    $display("OBS and_ones=%b", v & 4'b1111);
    $display("OBS or_zeros=%b", v | 4'b0000);
    $display("OBS xor_ones=%b", v ^ 4'b1111);
    $display("OBS reduce_and=%b", &v);
    $display("OBS reduce_or=%b", |v);
    $display("OBS reduce_xor=%b", ^v);
    $display("OBS logical_not=%b", !v);
    if (v[0])
      $display("OBS condition=true");
    else
      $display("OBS condition=false");
`ifndef YOSYS
    $finish;
`endif
  end
endmodule
