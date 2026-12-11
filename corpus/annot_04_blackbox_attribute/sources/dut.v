(* blackbox *)
module annotated_inverter(
  input wire a,
  output wire y
);
  assign y = ~a;
endmodule

module blackbox_top(
  input wire a,
  output wire y
);
  annotated_inverter u_inverter(.a(a), .y(y));
endmodule
