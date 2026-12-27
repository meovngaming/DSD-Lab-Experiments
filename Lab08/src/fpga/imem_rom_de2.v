`timescale 1ns/1ps
// imem_rom_de2: Quartus II 9.0-compatible 64-word instruction ROM for Altera DE2 Cyclone II
//   Quartus II 9.0 requires argument 0 of $readmemh to be a string literal (avoids Error 10853).
//   Use this file in Quartus II projects instead of fpga/imem_rom.v; keep riscvtest64.txt in LAB8/.
module imem_rom #(parameter MEMFILE = "riscvtest64.txt")
                 (input  [31:0] a,
                  output [31:0] rd);
  reg [31:0] ROM [0:63];
  initial $readmemh("riscvtest64.txt", ROM);
  assign rd = ROM[a[7:2]];
endmodule
