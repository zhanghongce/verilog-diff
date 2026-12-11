module tb;
  reg signed [7:0] s_a;
  reg signed [7:0] s_b;
  reg [7:0] u_a;
  reg [7:0] u_b;
  wire [15:0] div_context16;
  wire [7:0] div_8;
  wire [15:0] mod_context16;
  wire [15:0] mixed_div;
  wire [15:0] unsigned_div;
  wire [7:0] min_div_minus_one_8;

  division_edge_dut u_dut(
    .s_a(s_a),
    .s_b(s_b),
    .u_a(u_a),
    .u_b(u_b),
    .div_context16(div_context16),
    .div_8(div_8),
    .mod_context16(mod_context16),
    .mixed_div(mixed_div),
    .unsigned_div(unsigned_div),
    .min_div_minus_one_8(min_div_minus_one_8)
  );

  initial begin
    s_a = 8'h80;
    s_b = 8'hff;
    u_a = 8'h80;
    u_b = 8'hff;
    #1 begin
      $display("OBS min_over_minus_one div_context16=%h", div_context16);
      $display("OBS min_over_minus_one div_8=%h", div_8);
      $display("OBS min_over_minus_one mod_context16=%h", mod_context16);
      $display("OBS min_over_minus_one mixed_div=%h", mixed_div);
      $display("OBS min_over_minus_one unsigned_div=%h", unsigned_div);
      $display("OBS min_over_minus_one min_div_minus_one_8=%h", min_div_minus_one_8);
    end

    s_a = 8'hff;
    s_b = 8'h02;
    u_a = 8'hff;
    u_b = 8'h02;
    #1 begin
      $display("OBS minus_one_over_two div_context16=%h", div_context16);
      $display("OBS minus_one_over_two div_8=%h", div_8);
      $display("OBS minus_one_over_two mod_context16=%h", mod_context16);
      $display("OBS minus_one_over_two mixed_div=%h", mixed_div);
      $display("OBS minus_one_over_two unsigned_div=%h", unsigned_div);
      $display("OBS minus_one_over_two min_div_minus_one_8=%h", min_div_minus_one_8);
    end
    $finish;
  end
endmodule
