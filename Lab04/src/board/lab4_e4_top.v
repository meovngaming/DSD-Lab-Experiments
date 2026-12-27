`timescale 1ns/1ps
// lab4_e4_top: Experiment 4 - instruction memory (64 words) on DE10-Standard
//   SW5-0 = word number (0 ... 63)
//   SW9   = 0 -> show lower half instr[15:0] on HEX3-0
//           1 -> show upper half instr[31:16] on HEX3-0
//   HEX5-4 = word number SW5-0
module lab4_e4_top (
  input        CLOCK_50,
  input  [3:0] KEY,
  input  [9:0] SW,
  output [9:0] LEDR,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire [31:0] instr;
  imem #(.FILE("lab4_prog.dat")) im (.a(SW[5:0]), .rd(instr));

  wire [15:0] half = SW[9] ? instr[31:16] : instr[15:0];
  assign LEDR = SW;

  hex7seg h5 (.hex({2'b0, SW[5:4]}), .seg(HEX5));
  hex7seg h4 (.hex(SW[3:0]),        .seg(HEX4));
  hex7seg h3 (.hex(half[15:12]),    .seg(HEX3));
  hex7seg h2 (.hex(half[11:8]),     .seg(HEX2));
  hex7seg h1 (.hex(half[7:4]),      .seg(HEX1));
  hex7seg h0 (.hex(half[3:0]),      .seg(HEX0));
endmodule
