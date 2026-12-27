// top_de2: Lab 13 top level for the Altera/Terasic DE2 (Cyclone II EP2C35F672C6, 50 MHz)
//   Compatible with Lab 7 Manual Table 13.1 (DE10-Lite mapping) + DE2 Cyclone II pinout
//   CLOCK_50 : 50 MHz board clock
//   KEY[0]   : reset (active low)
//   KEY[1]   : step  (active low, one press = one CPU clock cycle when SW[9] = 0)
//   SW[9]    : run (0 = manual step, 1 = slow ~3 Hz clock)
//   SW[8]    : 0 = lower 16 bits on HEX3..HEX0, 1 = upper 16 bits
//   SW[7:5]  : sel (000 PCF, 001 InstrD, 010 ALUOutM, 011 R[addr], 100 Mem[addr*4],
//                   101 cycles, 110 DataAdrM, 111 WriteDataM)
//   SW[4:0]  : addr (register number or data memory word address)
//   HEX3..0  : 16-bit half of selected value
//   HEX4     : {ForwardAE, ForwardBE}
//   HEX5     : sel
//   HEX7..6  : off (active low)
//   LEDR[0]  : StallD,  LEDR[1] : FlushE,   LEDR[2] : FlushD, LEDR[3] : ForwardAD | ForwardBD
//   LEDR[7]  : cpu_clk, LEDR[8] : MemWrite, LEDR[9] : done
module top_de2 (input         CLOCK_50,
                input  [1:0]  KEY,
                input  [17:0] SW,
                output [17:0] LEDR,
                output [6:0]  HEX0, HEX1, HEX2, HEX3,
                output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire [31:0] value;
  wire [7:0]  hz;
  wire        mw, done, cclk;

  cpu_board #(.DIV(23), .DB(19)) board (
    CLOCK_50, ~KEY[0], ~KEY[1], SW[9], SW[7:5], SW[4:0],
    value, hz, mw, done, cclk
  );

  wire [15:0] half = SW[8] ? value[31:16] : value[15:0];
  hex7seg h0 (half[3:0],           HEX0);
  hex7seg h1 (half[7:4],           HEX1);
  hex7seg h2 (half[11:8],          HEX2);
  hex7seg h3 (half[15:12],         HEX3);
  hex7seg h4 ({hz[4:3], hz[6:5]},  HEX4);   // {ForwardAE, ForwardBE}
  hex7seg h5 ({1'b0, SW[7:5]},     HEX5);   // sel
  assign HEX6 = 7'b1111111;                 // off (active low)
  assign HEX7 = 7'b1111111;                 // off (active low)

  assign LEDR[9:0]   = {done, mw, cclk, 3'b0, hz[7], hz[2:0]};
  assign LEDR[17:10] = 8'b0;
endmodule
