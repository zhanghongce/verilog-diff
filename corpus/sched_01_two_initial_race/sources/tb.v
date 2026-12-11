module tb;
  reg value;
  reg done;

  initial begin
    value = 1'b0;
    done = 1'b0;
    done <= 1'b1;
  end

  initial begin
    value = 1'b1;
  end

  always @(posedge done) begin
    $display("OBS after_active value=%b", value);
    $finish;
  end
endmodule
