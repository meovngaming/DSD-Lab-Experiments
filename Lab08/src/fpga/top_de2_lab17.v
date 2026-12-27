`timescale 1ns/1ps
// top_de2_lab17: Lab Exercise 17 on Altera DE2 Cyclone II (Complete 5-Stage Pipelined RISC-V)
//   KEY[0]=reset, KEY[1]=STEP, SW[9]=run (~3Hz), SW[8]=upper 16b, SW[7:5]=sel, SW[4:0]=addr
//   HEX3..0=16-bit value, HEX4={ForwardAE,ForwardBE}, HEX5=sel
//   LEDR[0]=StallD, LEDR[1]=FlushD, LEDR[2]=FlushE, LEDR[7]=cpu_clk, LEDR[8]=MemWriteM, LEDR[9]=done
//   Right-click this file in Quartus II -> "Set as Top-Level Entity" -> Compile
module top_de2_lab17 (input         CLOCK_50,
                      input  [1:0]  KEY,
                      input  [17:0] SW,
                      output [17:0] LEDR,
                      output [6:0]  HEX0, HEX1, HEX2, HEX3,
                      output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire [31:0] value;
  wire [6:0]  hz;
  wire        mw, done, cclk;
  wire [15:0] half;

  cpu_board #(.DIV(23), .DB(19), .MEMFILE("riscvtest64.txt"))
    board (CLOCK_50, ~KEY[0], ~KEY[1], SW[9], SW[7:5], SW[4:0], value, hz, mw, done, cclk);

  assign half        = SW[8] ? value[31:16] : value[15:0];
  assign LEDR[9:0]   = {done, mw, cclk, 4'b0, hz[2], hz[1], hz[0]};
  assign LEDR[17:10] = 8'b0;

  hex7seg h0 (half[3:0],       HEX0);
  hex7seg h1 (half[7:4],       HEX1);
  hex7seg h2 (half[11:8],      HEX2);
  hex7seg h3 (half[15:12],     HEX3);
  hex7seg h4 (hz[6:3],         HEX4);       // {ForwardAE, ForwardBE}
  hex7seg h5 ({1'b0, SW[7:5]}, HEX5);       // sel
  assign HEX6 = 7'b1111111;                 // off (active low)
  assign HEX7 = 7'b1111111;                 // off (active low)
endmodule
