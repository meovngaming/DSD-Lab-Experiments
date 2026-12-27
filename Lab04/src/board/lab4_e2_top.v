`timescale 1ns/1ps
// lab4_e2_top: Experiment 2 - 32-bit adder on DE10-Standard
//   SW7-0 = data input (8-bit two's complement, -128 ... 127)
//   KEY2  = latch operand a <= SW7-0 (sign-extended to 32 bits)
//   KEY3  = latch operand b <= SW7-0 (sign-extended to 32 bits)
//   SW9   = display select: 0 -> show a, b, and y[7:0]
//                           1 -> show full 24-bit sum y[23:0]
//   HEX5-4 = a[7:0] (when SW9=0) or y[23:16] (when SW9=1)
//   HEX3-2 = b[7:0] (when SW9=0) or y[15:8]  (when SW9=1)
//   HEX1-0 = y[7:0]
module lab4_e2_top (
  input        CLOCK_50,
  input  [3:0] KEY,
  input  [9:0] SW,
  output [9:0] LEDR,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  reg  [7:0] reg_a = 8'd0;
  reg  [7:0] reg_b = 8'd0;
  wire       pulse_a, pulse_b;

  key_pulse kp_a (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[2]), .pulse(pulse_a), .pressed());
  key_pulse kp_b (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[3]), .pulse(pulse_b), .pressed());

  always @(posedge CLOCK_50) begin
    if (pulse_a) reg_a <= SW[7:0];
    if (pulse_b) reg_b <= SW[7:0];
  end

  wire [31:0] a = {{24{reg_a[7]}}, reg_a};
  wire [31:0] b = {{24{reg_b[7]}}, reg_b};
  wire [31:0] y;
  adder add (.a(a), .b(b), .y(y));

  wire [23:0] show = SW[9] ? y[23:0] : {reg_a, reg_b, y[7:0]};
  assign LEDR = SW;

  hex7seg h5 (.hex(show[23:20]), .seg(HEX5));
  hex7seg h4 (.hex(show[19:16]), .seg(HEX4));
  hex7seg h3 (.hex(show[15:12]), .seg(HEX3));
  hex7seg h2 (.hex(show[11:8]),  .seg(HEX2));
  hex7seg h1 (.hex(show[7:4]),   .seg(HEX1));
  hex7seg h0 (.hex(show[3:0]),   .seg(HEX0));
endmodule
