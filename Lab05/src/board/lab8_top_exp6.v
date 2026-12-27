`timescale 1ns/1ps
// ============================================================================
//  lab8_top_exp6: Experiment 6 DE2 wrapper (PROG0 = memfile.dat, PROG1 = test_ext.dat)
//  Uses the extended processor (exp6/: + bne, ori) with identical DE2 I/O mapping.
// ============================================================================
module lab8_top_exp6 #(parameter PROG0  = "memfile.dat",
                       parameter PROG1  = "test_ext.dat",
                       parameter N_SLOW = 25_000_000,
                       parameter N_FAST = 1_000_000)
  (input         CLOCK_50,
   input  [3:0]  KEY,
   input  [17:0] SW,
   output [17:0] LEDR,
   output [8:0]  LEDG,
   output [6:0]  HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);

  lab8_top #(.PROG0(PROG0), .PROG1(PROG1), .N_SLOW(N_SLOW), .N_FAST(N_FAST)) u_top (
    .CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR), .LEDG(LEDG),
    .HEX0(HEX0), .HEX1(HEX1), .HEX2(HEX2), .HEX3(HEX3),
    .HEX4(HEX4), .HEX5(HEX5), .HEX6(HEX6), .HEX7(HEX7)
  );
endmodule
