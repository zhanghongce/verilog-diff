`default_nettype none
module excluded_features(
  input wire [7:0] a,
  input wire [3:0] count,
  output reg [7:0] y
);
  wire first_driver;
  wire second_driver;
  reg initialized_reg = 1'b0;
  assign first_driver = 1'b0;
  assign second_driver = 1'b1;

  initial begin
    y = 8'bxxxxxxxx;
  end

  always @* begin
    y = 8'h00;
    for (integer i = 0; i < count; i = i + 1) begin
      y[i] = a[i];
    end
    // synopsys parallel_case
    casez (a[3:0])
      4'b?001: y[3:0] = 4'h1;
      4'b01??: y[3:0] = 4'h2;
    endcase
    #1 y[7] = first_driver | second_driver;
  end
endmodule
