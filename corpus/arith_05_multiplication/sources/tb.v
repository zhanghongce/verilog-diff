module tb;
  reg [7:0] a;
  reg [7:0] b;
  wire [15:0] mul_context;
  wire [15:0] mul_self;
  wire [15:0] mul_wide;
  wire [15:0] mul_unsized;
  wire [15:0] mul_signed;

  multiply_dut u_dut(
    .a(a),
    .b(b),
    .mul_context(mul_context),
    .mul_self(mul_self),
    .mul_wide(mul_wide),
    .mul_unsized(mul_unsized),
    .mul_signed(mul_signed)
  );

  initial begin
    a = 8'hff;
    b = 8'hff;
    #1 begin
      $display("OBS ff_ff mul_context=%h", mul_context);
      $display("OBS ff_ff mul_self=%h", mul_self);
      $display("OBS ff_ff mul_wide=%h", mul_wide);
      $display("OBS ff_ff mul_unsized=%h", mul_unsized);
      $display("OBS ff_ff mul_signed=%h", mul_signed);
    end

    a = 8'h80;
    b = 8'h02;
    #1 begin
      $display("OBS 80_02 mul_context=%h", mul_context);
      $display("OBS 80_02 mul_self=%h", mul_self);
      $display("OBS 80_02 mul_wide=%h", mul_wide);
      $display("OBS 80_02 mul_unsized=%h", mul_unsized);
      $display("OBS 80_02 mul_signed=%h", mul_signed);
    end
    $finish;
  end
endmodule
