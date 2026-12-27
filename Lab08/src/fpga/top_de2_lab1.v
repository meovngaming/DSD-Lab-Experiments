`timescale 1ns/1ps
// top_de2_lab1: Lab Exercise 1 on Altera DE2 Cyclone II (flopenrc & floprc on STEP button)
//   SW[5:0]=d, SW[8]=en, SW[9]=clear, KEY[0]=reset, KEY[1]=STEP
//   Right-click this file in Quartus II -> "Set as Top-Level Entity" -> Compile
module top_de2_lab1 (input         CLOCK_50,
                     input  [1:0]  KEY,
                     input  [17:0] SW,
                     output [17:0] LEDR,
                     output [6:0]  HEX0, HEX1, HEX2, HEX3,
                     output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire        reset, step;
  wire [15:0] half;
  wire [9:0]  leds;

  debounce #(19) dbr (CLOCK_50, ~KEY[0], reset);
  debounce #(19) dbs (CLOCK_50, ~KEY[1], step);
  lab1_demo d (step, reset, SW[9:0], half, leds);

  assign LEDR[9:0]   = leds;
  assign LEDR[17:10] = 8'b0;

  hex7seg h0 (half[3:0],   HEX0);
  hex7seg h1 (half[7:4],   HEX1);
  hex7seg h2 (half[11:8],  HEX2);
  hex7seg h3 (half[15:12], HEX3);
  hex7seg h4 (4'h0,        HEX4);
  hex7seg h5 (4'h1,        HEX5);
  assign HEX6 = 7'b1111111;
  assign HEX7 = 7'b1111111;
endmodule
