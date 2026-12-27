// imem_fpga: Quartus II 9.0-compatible instruction memory (64 words, combinational read)
//   Quartus II 9.0 requires a string literal as the filename argument to $readmemh (Error 10853).
//   Use this file in Quartus II projects instead of src/imem.v; keep mipstest.hex in the project root.
module imem #(parameter MEMFILE = "mipstest.hex")
             (input  [5:0]  a,
              output [31:0] rd);
  reg [31:0] RAM [0:63];
  integer i;
  initial begin
    for (i = 0; i < 64; i = i + 1) RAM[i] = 32'h00000000;   // nop (sll $0, $0, 0)
    $readmemh("mipstest.hex", RAM);
  end
  assign rd = RAM[a];
endmodule
