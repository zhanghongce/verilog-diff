module generate_dut #(
  parameter integer N = 4
) (
  input wire [N-1:0] a,
  output wire [N-1:0] y
);
  genvar i;
  generate
    for (i = 0; i < N; i = i + 1) begin : g_reverse
      assign y[i] = a[N-1-i];
    end
  endgenerate
endmodule
