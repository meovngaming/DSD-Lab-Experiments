`timescale 1ns/1ps
// lab4_e10_top: Experiment 10 - register file + ALU on DE10-Standard
//   SW4-0 = register address / operand
//   KEY3  = latch rs <= SW4-0
//   KEY1  = latch rt <= SW4-0
//   KEY2  = load start value into R[rd]: R[rd] <= {24'b0, SW7-0} (rd = SW4-0)
//   SW9-7 = ALUControl (3 bits)
//   KEY0  = execute: R[rd] <= R[rs] op R[rt] (rd = SW4-0)
//   HEX3-0 = aluout[15:0] (result before pressing KEY0)
//   HEX5-4 = rdval[7:0] (value stored in R[rd])
//   LEDR0  = zero flag
//   LEDR9-7 = ALUControl
module lab4_e10_top (
  input        CLOCK_50,
  input  [3:0] KEY,
  input  [9:0] SW,
  output [9:0] LEDR,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  reg  [4:0]  rs = 5'd0;
  reg  [4:0]  rt = 5'd0;
  wire        pulse_rs, pulse_rt, exec, load;
  wire [31:0] srca, srcb, aluout, rdval;
  wire        zero;

  key_pulse kp_rs (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[3]), .pulse(pulse_rs), .pressed());
  key_pulse kp_rt (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[1]), .pulse(pulse_rt), .pressed());
  key_pulse kp_ex (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[0]), .pulse(exec),     .pressed());
  key_pulse kp_ld (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[2]), .pulse(load),     .pressed());

  always @(posedge CLOCK_50) begin
    if (pulse_rs) rs <= SW[4:0];
    if (pulse_rt) rt <= SW[4:0];
  end

  rtype_dp dp (.clk(CLOCK_50), .we(exec | load), .load(load),
               .rs(rs), .rt(rt), .rd(SW[4:0]), .alucontrol(SW[9:7]),
               .imm({24'b0, SW[7:0]}), .srca(srca), .srcb(srcb), .aluout(aluout),
               .rdval(rdval), .zero(zero));

  assign LEDR = {SW[9:7], 6'b0, zero};

  hex7seg h5 (.hex(rdval[7:4]),      .seg(HEX5));
  hex7seg h4 (.hex(rdval[3:0]),      .seg(HEX4));
  hex7seg h3 (.hex(aluout[15:12]),   .seg(HEX3));
  hex7seg h2 (.hex(aluout[11:8]),    .seg(HEX2));
  hex7seg h1 (.hex(aluout[7:4]),     .seg(HEX1));
  hex7seg h0 (.hex(aluout[3:0]),     .seg(HEX0));
endmodule
