`timescale 1ns/1ps
// lab4_e8_top: Experiment 8 - the ALU on DE10-Standard
//   SW9-7 = ALUControl (3 bits)
//   SW6-0 = 7-bit two's complement operand input
//   KEY2  = latch a <= SW6-0 (sign-extended to 32 bits)
//   KEY3  = latch b <= SW6-0 (sign-extended to 32 bits)
//   HEX3-0 = result[15:0]
//   HEX5-4 = {1'b0, SW9-7, zero}
//   LEDR0  = zero flag (1 when result == 0)
//   LEDR9-7 = ALUControl
module lab4_e8_top (
  input        CLOCK_50,
  input  [3:0] KEY,
  input  [9:0] SW,
  output [9:0] LEDR,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  reg  [6:0] reg_a = 7'd0;
  reg  [6:0] reg_b = 7'd0;
  wire       pulse_a, pulse_b;

  key_pulse kp_a (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[2]), .pulse(pulse_a), .pressed());
  key_pulse kp_b (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[3]), .pulse(pulse_b), .pressed());

  always @(posedge CLOCK_50) begin
    if (pulse_a) reg_a <= SW[6:0];
    if (pulse_b) reg_b <= SW[6:0];
  end

  wire [31:0] a = {{25{reg_a[6]}}, reg_a};
  wire [31:0] b = {{25{reg_b[6]}}, reg_b};
  wire [31:0] result;
  wire        zero;

  alu alu_inst (.a(a), .b(b), .alucontrol(SW[9:7]), .result(result), .zero(zero));

  assign LEDR = {SW[9:7], 6'b0, zero};

  hex7seg h5 (.hex({1'b0, SW[9:7]}),   .seg(HEX5));
  hex7seg h4 (.hex({3'b0, zero}),      .seg(HEX4));
  hex7seg h3 (.hex(result[15:12]),     .seg(HEX3));
  hex7seg h2 (.hex(result[11:8]),      .seg(HEX2));
  hex7seg h1 (.hex(result[7:4]),       .seg(HEX1));
  hex7seg h0 (.hex(result[3:0]),       .seg(HEX0));
endmodule
