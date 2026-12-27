`timescale 1ns/1ps
// lab4_e7_top: Experiment 7 - the register file on DE10-Standard
//   SW4-0 = register address (0 ... 31)
//   KEY2  = latch address A (ra1, wa3) <= SW4-0
//   KEY3  = latch address B (ra2)      <= SW4-0
//   SW7-0 = data to write (8-bit)
//   KEY0  = write: R[A] <= SW7-0
//   HEX5-3 = R[A][11:0]   HEX2-0 = R[B][11:0]
//   LEDR4-0 = A   LEDR9-5 = B
module lab4_e7_top (
  input        CLOCK_50,
  input  [3:0] KEY,
  input  [9:0] SW,
  output [9:0] LEDR,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  reg  [4:0]  addr_a = 5'd0;
  reg  [4:0]  addr_b = 5'd0;
  wire        pulse_a, pulse_b, wr;
  wire [31:0] rd1, rd2;

  key_pulse kp_a (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[2]), .pulse(pulse_a), .pressed());
  key_pulse kp_b (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[3]), .pulse(pulse_b), .pressed());
  key_pulse kp_w (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[0]), .pulse(wr),      .pressed());

  always @(posedge CLOCK_50) begin
    if (pulse_a) addr_a <= SW[4:0];
    if (pulse_b) addr_b <= SW[4:0];
  end

  regfile rf (.clk(CLOCK_50), .we3(wr), .ra1(addr_a), .ra2(addr_b), .wa3(addr_a),
              .wd3({24'b0, SW[7:0]}), .rd1(rd1), .rd2(rd2), .ra3(5'd0), .rd3());

  assign LEDR = {addr_b, addr_a};

  hex7seg h5 (.hex(rd1[11:8]), .seg(HEX5));
  hex7seg h4 (.hex(rd1[7:4]),  .seg(HEX4));
  hex7seg h3 (.hex(rd1[3:0]),  .seg(HEX3));
  hex7seg h2 (.hex(rd2[11:8]), .seg(HEX2));
  hex7seg h1 (.hex(rd2[7:4]),  .seg(HEX1));
  hex7seg h0 (.hex(rd2[3:0]),  .seg(HEX0));
endmodule
