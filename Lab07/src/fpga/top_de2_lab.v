// top_de2_lab: Labs 0-4 FPGA demos for the Altera/Terasic DE2 (Cyclone II EP2C35F672C6, 50 MHz)
//   Change parameter LAB (0, 1, 2, 3, or 4) to select the Lab Exercise demo:
//     LAB = 0 : Tool flow check (SW[9:0] -> LEDR[9:0], HEX3..0)
//     LAB = 1 : flopenrc 8-bit register (SW[7:0]=d, SW[8]=en, SW[9]=clear, KEY[1]=step, KEY[0]=reset)
//     LAB = 2 : mux3 + adder + eqcmp (SW[3:0]=a, SW[7:4]=b, SW[9:8]=sel)
//     LAB = 3 : 32-bit ALU with 4-bit signed inputs (SW[3:0]=a, SW[7:4]=b, SW[9:8]=op)
//     LAB = 4 : Control Unit decoders (SW[3:0]=instruction 0..9 -> LEDR[9:0], HEX3..0)
module top_de2_lab #(parameter LAB = 4)
                   (input         CLOCK_50,
                    input  [1:0]  KEY,
                    input  [17:0] SW,
                    output [17:0] LEDR,
                    output [6:0]  HEX0, HEX1, HEX2, HEX3,
                    output [6:0]  HEX4, HEX5, HEX6, HEX7);
  wire        rst, step;
  wire [15:0] hex;

  debounce #(19) d1 (CLOCK_50, ~KEY[0], rst);   // keys are active low
  debounce #(19) d2 (CLOCK_50, ~KEY[1], step);

  lab_demos #(LAB) demo (CLOCK_50, rst, step, SW[9:0], LEDR[9:0], hex);
  assign LEDR[17:10] = 8'b0;

  hex7seg h0 (hex[3:0],   HEX0);
  hex7seg h1 (hex[7:4],   HEX1);
  hex7seg h2 (hex[11:8],  HEX2);
  hex7seg h3 (hex[15:12], HEX3);
  assign HEX4 = 7'b1111111;                     // off
  assign HEX5 = 7'b1111111;                     // off
  assign HEX6 = 7'b1111111;                     // off
  assign HEX7 = 7'b1111111;                     // off
endmodule
