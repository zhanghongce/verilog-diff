module tb;
  reg [7:0] a;
  reg [3:0] b;
  wire [7:0] y_disjoint;
  wire [7:0] y_overlap;

  slice_driver_dut u_dut(.a(a), .b(b), .y_disjoint(y_disjoint), .y_overlap(y_overlap));

  initial begin
    a = 8'ha5;
    b = 4'h3;
    #0 begin
      $display("OBS slices y_disjoint=%h", y_disjoint);
      $display("OBS slices y_overlap=%h", y_overlap);
    end
    $finish;
  end
endmodule
