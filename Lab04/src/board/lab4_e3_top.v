`timescale 1ns/1ps
// lab4_e3_top: Experiment 3 - PC = PC + 4 on DE10-Standard
//   KEY0 = one step (when SW9 = 0)
//   SW9  = 1: run mode (1 step per second), 0: step mode
//   KEY1 = reset (PC = 0)
//   HEX5-3 = pc[11:0]   HEX2-0 = pcplus4[11:0]
//   LEDR7-0 = pc[7:0]   LEDR9 = blink (toggles on every step)
module lab4_e3_top (
  input        CLOCK_50,
  input  [3:0] KEY,
  input  [9:0] SW,
  output [9:0] LEDR,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  wire        step, tick, en;
  wire [31:0] pc, pcplus4;
  reg         blink = 1'b0;

  key_pulse          kp (.clk(CLOCK_50), .rst_n(KEY[1]), .key_n(KEY[0]), .pulse(step), .pressed());
  tick_gen #(50_000_000) tg (.clk(CLOCK_50), .rst_n(KEY[1]), .tick(tick));
  assign en = SW[9] ? tick : step;

  pc_inc pcu (.clk(CLOCK_50), .reset(~KEY[1]), .en(en), .pc(pc), .pcplus4(pcplus4));

  always @(posedge CLOCK_50) if (en) blink <= ~blink;

  assign LEDR = {blink, 1'b0, pc[7:0]};

  hex7seg h5 (.hex(pc[11:8]),      .seg(HEX5));
  hex7seg h4 (.hex(pc[7:4]),       .seg(HEX4));
  hex7seg h3 (.hex(pc[3:0]),       .seg(HEX3));
  hex7seg h2 (.hex(pcplus4[11:8]), .seg(HEX2));
  hex7seg h1 (.hex(pcplus4[7:4]),  .seg(HEX1));
  hex7seg h0 (.hex(pcplus4[3:0]),  .seg(HEX0));
endmodule
