`timescale 1ns/1ps
// imem: instruction memory (ROM), 64 words, loaded from a hex file
//   word address = byte address / 4  ->  a = pc[7:2]
//   FILE: the program; Quartus and the simulators both accept $readmemh
module imem #(parameter FILE = "memfile.dat")
            (input  [5:0]  a,
             output [31:0] rd);
  reg [31:0] RAM [0:63];
`ifdef QUARTUS
  // Quartus II 9.0 requires a string literal for $readmemh (Error 10853)
  generate
    if (FILE == "memfile.dat") begin : g_memfile
      initial $readmemh("memfile.dat", RAM);
    end else if (FILE == "fib.dat") begin : g_fib
      initial $readmemh("fib.dat", RAM);
    end else if (FILE == "test_ext.dat") begin : g_test_ext
      initial $readmemh("test_ext.dat", RAM);
    end else begin : g_default
      initial $readmemh("memfile.dat", RAM);
    end
  endgenerate
`else
  initial $readmemh(FILE, RAM);      // the .dat file has exactly 64 words (unused words = 0 = nop)
`endif
  assign rd = RAM[a];
endmodule
