module tb;
  reg value;
  reg done;

  initial begin
    value = 1'b0;
    done = 1'b0;
    value <= 1'b0;
    value <= 1'b1;
    done <= 1'b1;
    $display("OBS active value=%b", value);
  end

  always @(posedge done) begin
    $display("OBS settled value=%b", value);
    $finish;
  end
endmodule
