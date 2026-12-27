`timescale 1ns/1ps
// lab4_e5_top: Experiment 5 - instruction fetch on DE10-Standard
//   KEY0 = one step (SW9 = 0)   SW9 = 1: run, 1 step/sec   KEY1 = reset
//   SW8  = 0: show instr, 1: show pc
//   SW7  = 0: show lower 16 bits [15:0], 1: show upper 16 bits [31:16]
//   HEX5-4 = pc[7:0]   HEX3-0 = selected half of instr or pc
//   LEDR7-0 = pc[7:0]
module lab4_e5_top (
  input        CLOCK_50,
  input  [3:0] KEY,
  input  [9:0] SW,
  output [9:0] LEDR,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire        step, tick, en;
  wire [31:0] pc, instr;
  reg         blink = 1'b0;

  key_pulse          kp (.clk(CLOCK_50), .rst_n(KEY[1]), .key_n(KEY[0]), .pulse(step), .pressed());
  tick_gen #(50_000_000) tg (.clk(CLOCK_50), .rst_n(KEY[1]), .tick(tick));
  assign en = SW[9] ? tick : step;

  fetch #(.FILE("lab4_prog.dat")) fu (.clk(CLOCK_50), .reset(~KEY[1]), .en(en), .pc(pc), .instr(instr));

  always @(posedge CLOCK_50) if (en) blink <= ~blink;

  wire [31:0] full = SW[8] ? pc : instr;
  wire [15:0] half = SW[7] ? full[31:16] : full[15:0];

  assign LEDR = {blink, SW[8], pc[7:0]};

  hex7seg h5 (.hex(pc[7:4]),     .seg(HEX5));
  hex7seg h4 (.hex(pc[3:0]),     .seg(HEX4));
  hex7seg h3 (.hex(half[15:12]), .seg(HEX3));
  hex7seg h2 (.hex(half[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(half[7:4]),   .seg(HEX1));
  hex7seg h0 (.hex(half[3:0]),   .seg(HEX0));
endmodule
