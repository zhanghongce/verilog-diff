module tb;
  reg [3:0] value;

  initial begin
    value = 4'b10xz;

    case (value)
      4'b1000: $display("OBS case=known_pattern");
      default: $display("OBS case=default");
    endcase

    casez (value)
      4'b1000: $display("OBS casez=known_pattern");
      default: $display("OBS casez=default");
    endcase

    casex (value)
      4'b1000: $display("OBS casex=known_pattern");
      default: $display("OBS casex=default");
    endcase
    $finish;
  end
endmodule
