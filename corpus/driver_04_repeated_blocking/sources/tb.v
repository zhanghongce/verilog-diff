module tb;
  reg [7:0] a;
  wire [7:0] y_chain;
  wire [7:0] y_final;
  wire [7:0] y_partial;

  repeated_blocking_dut u_dut(
    .a(a),
    .y_chain(y_chain),
    .y_final(y_final),
    .y_partial(y_partial)
  );

  initial begin
    a = 8'h01;
    #1 begin
      $display("OBS a_one y_chain=%h", y_chain);
      $display("OBS a_one y_final=%h", y_final);
      $display("OBS a_one y_partial=%h", y_partial);
    end
    a = 8'h00;
    #1 begin
      $display("OBS a_zero y_chain=%h", y_chain);
      $display("OBS a_zero y_final=%h", y_final);
      $display("OBS a_zero y_partial=%h", y_partial);
    end
    $finish;
  end
endmodule
