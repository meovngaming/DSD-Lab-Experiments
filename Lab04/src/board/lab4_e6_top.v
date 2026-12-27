`timescale 1ns/1ps
// lab4_e6_top: Experiment 6 - sign extension, shift left 2, mux2 on DE10-Standard
//   SW7-0 = 8-bit input data
//   KEY2  = latch high byte imm[15:8] <= SW7-0
//   KEY3  = latch low byte  imm[7:0]  <= SW7-0
//   SW9   = mux select (0 -> SignImm, 1 -> SignImm << 2)
//   SW8   = display select (0 -> y[15:0], 1 -> y[31:16])
//   HEX5-4 = imm[7:0]   HEX3-0 = y[15:0] or y[31:16]
module lab4_e6_top (
  input        CLOCK_50,
  input  [3:0] KEY,
  input  [9:0] SW,
  output [9:0] LEDR,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  reg  [15:0] imm = 16'd0;
  wire        pulse_hi, pulse_lo;
  key_pulse kp_hi (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[2]), .pulse(pulse_hi), .pressed());
  key_pulse kp_lo (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[3]), .pulse(pulse_lo), .pressed());

  always @(posedge CLOCK_50) begin
    if (pulse_hi) imm[15:8] <= SW[7:0];
    if (pulse_lo) imm[7:0]  <= SW[7:0];
  end

  wire [31:0] signimm, signimmsh, y;
  signext    se  (.a(imm), .y(signimm));
  sl2        sh  (.a(signimm), .y(signimmsh));
  mux2 #(32) mux (.d0(signimm), .d1(signimmsh), .s(SW[9]), .y(y));

  wire [15:0] show_y = SW[8] ? y[31:16] : y[15:0];
  assign LEDR = SW;

  hex7seg h5 (.hex(imm[7:4]),       .seg(HEX5));
  hex7seg h4 (.hex(imm[3:0]),       .seg(HEX4));
  hex7seg h3 (.hex(show_y[15:12]),  .seg(HEX3));
  hex7seg h2 (.hex(show_y[11:8]),   .seg(HEX2));
  hex7seg h1 (.hex(show_y[7:4]),    .seg(HEX1));
  hex7seg h0 (.hex(show_y[3:0]),    .seg(HEX0));
endmodule
