module eight_bit_source(output wire [7:0] value);
  assign value = 8'ha5;
endmodule

module implicit_port_top(output wire [7:0] y);
  eight_bit_source u_source(.value(bus));
  assign y = bus;
endmodule
