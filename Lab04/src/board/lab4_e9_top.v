`timescale 1ns/1ps
// lab4_e9_top: Experiment 9 - data memory (64 words) on DE10-Standard
//   SW5-0 = word number (0 ... 63)
//   KEY2  = latch address addr <= SW5-0
//   SW7-0 = data to write
//   SW9   = write enable (we_sw)
//   KEY0  = write pulse (we = pulse & SW9)
//   HEX3-0 = rd[15:0] (ReadData at current addr)
//   HEX5-4 = addr[5:0]
//   LEDR9 = SW9 (write enable active)
module lab4_e9_top (
  input        CLOCK_50,
  input  [3:0] KEY,
  input  [9:0] SW,
  output [9:0] LEDR,
  output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
  reg  [5:0]  addr = 6'd0;
  wire        pulse_addr, wr;
  wire [31:0] rd;

  key_pulse kp_a (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[2]), .pulse(pulse_addr), .pressed());
  key_pulse kp_w (.clk(CLOCK_50), .rst_n(1'b1), .key_n(KEY[0]), .pulse(wr),         .pressed());

  always @(posedge CLOCK_50) begin
    if (pulse_addr) addr <= SW[5:0];
  end

  dmem dm (.clk(CLOCK_50), .we(wr & SW[9]), .a({24'b0, addr, 2'b00}),
           .wd({24'b0, SW[7:0]}), .rd(rd), .a2(6'd0), .rd2());

  assign LEDR = {SW[9], 3'b0, addr};

  hex7seg h5 (.hex({2'b0, addr[5:4]}), .seg(HEX5));
  hex7seg h4 (.hex(addr[3:0]),         .seg(HEX4));
  hex7seg h3 (.hex(rd[15:12]),         .seg(HEX3));
  hex7seg h2 (.hex(rd[11:8]),          .seg(HEX2));
  hex7seg h1 (.hex(rd[7:4]),           .seg(HEX1));
  hex7seg h0 (.hex(rd[3:0]),           .seg(HEX0));
endmodule
