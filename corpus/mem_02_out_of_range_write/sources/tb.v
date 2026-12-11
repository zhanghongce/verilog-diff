module tb;
  wire [7:0] data;
  reg done;

  memory_write_dut u_dut(.data(data));

  initial begin
    done = 1'b0;
    #0 $display("OBS out_of_range_write data=%h", data);
    $finish;
  end
endmodule
