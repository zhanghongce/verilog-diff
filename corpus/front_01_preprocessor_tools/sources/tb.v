module tb;
`ifdef YOSYS
  localparam integer TOOL_ID = 3;
`elsif VERILATOR
  localparam integer TOOL_ID = 2;
`elsif __ICARUS__
  localparam integer TOOL_ID = 1;
`else
  localparam integer TOOL_ID = 0;
`endif

  initial begin
`ifdef YOSYS
    $display("OBS tool_id=%0d tool_name=yosys", TOOL_ID);
`elsif VERILATOR
    $display("OBS tool_id=%0d tool_name=verilator", TOOL_ID);
`elsif __ICARUS__
    $display("OBS tool_id=%0d tool_name=iverilog", TOOL_ID);
`else
    $display("OBS tool_id=%0d tool_name=unknown", TOOL_ID);
`endif
`ifndef YOSYS
    $finish;
`endif
  end
endmodule
