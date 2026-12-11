module tb;
  reg [7:0] x;
  wire [15:0] unsigned_arg_return;
  wire [15:0] signed_arg_return;
  wire [15:0] signed_narrow_arg_return;

  function_sign_dut u_dut(
    .x(x),
    .unsigned_arg_return(unsigned_arg_return),
    .signed_arg_return(signed_arg_return),
    .signed_narrow_arg_return(signed_narrow_arg_return)
  );

  initial begin
    x = 8'h88;
    #0 begin
      $display("OBS signedness unsigned_arg_return=%h", unsigned_arg_return);
      $display("OBS signedness signed_arg_return=%h", signed_arg_return);
      $display("OBS signedness signed_narrow_arg_return=%h", signed_narrow_arg_return);
    end
    $finish;
  end
endmodule
