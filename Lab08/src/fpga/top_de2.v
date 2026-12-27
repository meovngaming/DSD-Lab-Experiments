`timescale 1ns/1ps
// top_de2: Altera/Terasic DE2 (Cyclone II EP2C35F672C6, 50 MHz) top level for DSD Lab 8 (Pipelined RISC-V)
//
// Select the design by leaving exactly ONE of the following macro lines active
// (or override via Quartus Verilog Macro: LAB0, LAB1, LAB2, LAB3, LAB5, or LAB17):
`ifndef LAB0
 `ifndef LAB1
  `ifndef LAB2
   `ifndef LAB3
    `ifndef LAB5
     `ifndef LAB17
      `define LAB17
     `endif
    `endif
   `endif
  `endif
 `endif
`endif
//
//   LAB17 (complete pipelined RISC-V processor):
//     CLOCK_50 : 50 MHz board clock
//     KEY[0]   : reset (active low)
//     KEY[1]   : step  (active low, 1 press = 1 CPU cycle when SW[9] = 0)
//     SW[9]    : run   (0 = manual step, 1 = slow ~3 Hz automatic clock)
//     SW[8]    : 0 = lower 16 bits on HEX3..HEX0, 1 = upper 16 bits on HEX3..HEX0
//     SW[7:5]  : sel   (000 PCF, 001 InstrD, 010 ALUResultM, 011 x[addr],
//                       100 Mem[addr*4], 101 cycles, 110 ResultW, 111 WriteDataM)
//     SW[4:0]  : addr  (register number 0..31 or DMEM word address 0..31)
//     HEX3..0  : 16-bit half of selected 32-bit value
//     HEX4     : {ForwardAE[1:0], ForwardBE[1:0]}
//     HEX5     : sel (SW[7:5])
//     HEX7..6  : off (active low)
//     LEDR[0]  : StallD (= StallF), LEDR[1]: FlushD, LEDR[2]: FlushE
//     LEDR[7]  : cpu_clk,           LEDR[8]: MemWriteM, LEDR[9]: done (M[100] == 25)
//
//   LAB0, LAB1, LAB2, LAB3, LAB5 (building-block demos from fpga/lab_demos.v):
//     SW[9:0] inputs, LEDR[9:0] and HEX3..HEX0 outputs (KEY[0]=reset, KEY[1]=STEP for LAB1)
module top_de2 (input         CLOCK_50,
                input  [1:0]  KEY,
                input  [17:0] SW,
                output [17:0] LEDR,
                output [6:0]  HEX0, HEX1, HEX2, HEX3,
                output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire [15:0] half;
  wire [3:0]  d4, d5;
`ifdef LAB17
  wire [31:0] value;
  wire [6:0]  hz;
  wire        mw, done, cclk;
  cpu_board #(.DIV(23), .DB(19), .MEMFILE("riscvtest64.txt"))
    board (CLOCK_50, ~KEY[0], ~KEY[1], SW[9], SW[7:5], SW[4:0], value, hz, mw, done, cclk);
  assign half        = SW[8] ? value[31:16] : value[15:0];
  assign d4          = hz[6:3];             // {ForwardAE, ForwardBE}
  assign d5          = {1'b0, SW[7:5]};     // sel
  assign LEDR[9:0]   = {done, mw, cclk, 4'b0, hz[2], hz[1], hz[0]};
  assign LEDR[17:10] = 8'b0;
`else
  wire [9:0] leds;
  wire       reset, step;
  debounce #(19) dbr (CLOCK_50, ~KEY[0], reset);
  debounce #(19) dbs (CLOCK_50, ~KEY[1], step);
 `ifdef LAB0
  lab0_demo d (SW[9:0], half, leds);
  assign d5 = 4'h0;
 `elsif LAB1
  lab1_demo d (step, reset, SW[9:0], half, leds);
  assign d5 = 4'h1;
 `elsif LAB2
  lab2_demo d (SW[9:0], half, leds);
  assign d5 = 4'h2;
 `elsif LAB3
  lab3_demo d (SW[9:0], half, leds);
  assign d5 = 4'h3;
 `else
  lab5_demo d (SW[9:0], half, leds);
  assign d5 = 4'h5;
 `endif
  assign d4          = 4'h0;
  assign LEDR[9:0]   = leds;
  assign LEDR[17:10] = 8'b0;
`endif

  hex7seg h0 (half[3:0],   HEX0);
  hex7seg h1 (half[7:4],   HEX1);
  hex7seg h2 (half[11:8],  HEX2);
  hex7seg h3 (half[15:12], HEX3);
  hex7seg h4 (d4,          HEX4);
  hex7seg h5 (d5,          HEX5);
  assign HEX6 = 7'b1111111;                 // off (active low)
  assign HEX7 = 7'b1111111;                 // off (active low)
endmodule
