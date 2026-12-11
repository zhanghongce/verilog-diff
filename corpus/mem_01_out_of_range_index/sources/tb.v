module tb;
  reg [2:0] address;
  wire [7:0] data;
  reg done;

  memory_dut u_dut(.address(address), .data(data));

  initial begin
    address = 3'd4;
    done = 1'b0;
    done <= 1'b1;
  end

  always @(posedge done) begin
    $display("OBS out_of_range_memory data=%h", data);
    $finish;
  end
endmodule
