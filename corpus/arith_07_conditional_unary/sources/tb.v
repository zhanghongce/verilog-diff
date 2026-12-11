module tb;
  reg select;
  reg [7:0] a;
  reg [7:0] b;
  wire [15:0] cond_both_signed;
  wire [15:0] cond_mixed;
  wire [15:0] unary_context;
  wire [15:0] unary_self;
  wire [15:0] unary_signed_context;

  conditional_unary_dut u_dut(
    .select(select),
    .a(a),
    .b(b),
    .cond_both_signed(cond_both_signed),
    .cond_mixed(cond_mixed),
    .unary_context(unary_context),
    .unary_self(unary_self),
    .unary_signed_context(unary_signed_context)
  );

  initial begin
    a = 8'h80;
    b = 8'h01;
    select = 1'b0;
    #1 begin
      $display("OBS select_a cond_both_signed=%h", cond_both_signed);
      $display("OBS select_a cond_mixed=%h", cond_mixed);
      $display("OBS select_a unary_context=%h", unary_context);
      $display("OBS select_a unary_self=%h", unary_self);
      $display("OBS select_a unary_signed_context=%h", unary_signed_context);
    end
    select = 1'b1;
    #1 begin
      $display("OBS select_b cond_both_signed=%h", cond_both_signed);
      $display("OBS select_b cond_mixed=%h", cond_mixed);
      $display("OBS select_b unary_context=%h", unary_context);
      $display("OBS select_b unary_self=%h", unary_self);
      $display("OBS select_b unary_signed_context=%h", unary_signed_context);
    end
    $finish;
  end
endmodule
