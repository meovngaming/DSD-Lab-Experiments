`timescale 1ns/1ps
// lab4_e1_top: Experiment 1 - the PC register (flopenr) on DE10-Standard
//   SW9-0 = value to load   KEY0 = load (one clock enable pulse)   KEY1 = reset (PC = 0)
//   HEX5-0 = q[23:0] (the register output)   LEDR = SW   LEDR9 = held (lights while KEY0 is held)
module lab4_e1_top (
  input        CLOCK_50,
  input  [3:0] KEY,
  input  [9:0] SW,
  output [9:0] LEDR,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire        load, held;
  wire [31:0] q;
  key_pulse     kp   (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[0]), .pulse(load), .pressed(held));
  flopenr #(32) pcreg (.clk(CLOCK_50), .reset(~KEY[1]), .en(load), .d({22'b0, SW}), .q(q));
  assign LEDR = {held, SW[8:0]};

  // ---- six hex displays: HEX5 (left) ... HEX0 (right) show q[23:0]
  hex7seg h5 (.hex(q[23:20]), .seg(HEX5));
  hex7seg h4 (.hex(q[19:16]), .seg(HEX4));
  hex7seg h3 (.hex(q[15:12]), .seg(HEX3));
  hex7seg h2 (.hex(q[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(q[7:4]),   .seg(HEX1));
  hex7seg h0 (.hex(q[3:0]),   .seg(HEX0));
endmodule
