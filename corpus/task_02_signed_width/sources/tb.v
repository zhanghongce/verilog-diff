module tb;
  reg [7:0] source;
  reg [15:0] unsigned_result;
  reg [15:0] signed_result;

  task unsigned_argument;
    input [3:0] value;
    output [15:0] result;
    begin
      result = value;
    end
  endtask

  task signed_argument;
    input signed [3:0] value;
    output signed [15:0] result;
    begin
      result = value;
    end
  endtask

  initial begin
    source = 8'h88;
    unsigned_argument(source, unsigned_result);
    signed_argument(source, signed_result);
    $display("OBS width signed_width unsigned=%h signed=%h", unsigned_result, signed_result);
    $finish;
  end
endmodule
