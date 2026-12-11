module tb;
  reg [7:0] r;

  initial begin
    r = 4'b1000;
    $display("OBS literal_to_8=%h", r);
    r = $signed(4'b1000);
    $display("OBS signed_literal_to_8=%h", r);
    $display("OBS add_self_4=%h", 4'b1111 + 4'b0001);
    $display("OBS add_context_8=%h", 8'd0 + 4'b1111 + 4'b0001);
    $display("OBS shift_unsized=%h", 4'd1 << 4);
    $finish;
  end
endmodule
