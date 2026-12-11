module tb;
  initial begin
    $display("OBS eq_xx=%b", 4'b10xz == 4'b10xz);
    $display("OBS neq_xx=%b", 4'b10xz != 4'b10xz);
    $display("OBS ceq_xx=%b", 4'b10xz === 4'b10xz);
    $display("OBS cne_xx=%b", 4'b10xz !== 4'b10xz);
    $display("OBS ceq_known=%b", 4'b10xz === 4'b1000);
    $display("OBS cne_known=%b", 4'b10xz !== 4'b1000);
`ifndef YOSYS
    $finish;
`endif
  end
endmodule
