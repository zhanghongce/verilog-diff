module common_core #(
  parameter integer WIDTH = 8
) (
  input wire clk,
  input wire [WIDTH-1:0] data_in,
  output reg [WIDTH-1:0] data_out
);
  function automatic [WIDTH-1:0] reverse_bits;
    input [WIDTH-1:0] value;
    integer i;
    begin
      reverse_bits = {WIDTH{1'b0}};
      for (i = 0; i < WIDTH; i = i + 1) begin
        reverse_bits[i] = value[WIDTH-1-i];
      end
    end
  endfunction

  task automatic load_reversed;
    input [WIDTH-1:0] value;
    output [WIDTH-1:0] result;
    begin
      result = reverse_bits(value);
    end
  endtask

  always @(posedge clk) begin
    load_reversed(data_in, data_out);
  end
endmodule
