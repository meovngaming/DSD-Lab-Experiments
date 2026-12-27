// ============================================================================
//  Self-checking testbench for Bonus Countdown Timer (lab2_bonus_countdown)
// ============================================================================
`timescale 1ns/1ps
module tb_bonus_countdown;
  reg         clk = 0;
  reg  [3:0]  KEY = 4'hF;
  reg  [17:0] SW  = 18'b0;
  wire [17:0] LEDR;
  wire [8:0]  LEDG;
  wire [6:0]  H0, H1, H2, H3, H4, H5, H6, H7;
  integer err = 0;
  integer flashes = 0;
  reg prev_led = 0;

  always #10 clk = ~clk;   // 50 MHz

  // Use CLK_HZ = 200 -> 1 Hz tick = 200 clks, 100 Hz tick = 2 clks, 4 Hz tick = 50 clks
  lab2_bonus_countdown #(.CLK_HZ(200), .STUDENT_ID(16'h2009)) dut (
    .CLOCK_50(clk), .KEY(KEY), .SW(SW),
    .LEDR(LEDR), .LEDG(LEDG),
    .HEX0(H0), .HEX1(H1), .HEX2(H2), .HEX3(H3),
    .HEX4(H4), .HEX5(H5), .HEX6(H6), .HEX7(H7)
  );

  function integer dec7(input [6:0] s);
    begin
      case (s)
        7'b1000000: dec7 = 0; 7'b1111001: dec7 = 1; 7'b0100100: dec7 = 2; 7'b0110000: dec7 = 3;
        7'b0011001: dec7 = 4; 7'b0010010: dec7 = 5; 7'b0000010: dec7 = 6; 7'b1111000: dec7 = 7;
        7'b0000000: dec7 = 8; 7'b0010000: dec7 = 9;
        default:    dec7 = -1;
      endcase
    end
  endfunction

  initial begin
    $dumpfile("bonus_countdown.vcd");
    $dumpvars(0, tb_bonus_countdown);

    // 1. Async reset
    KEY[3] = 0; #55; KEY[3] = 1;
    @(posedge clk); #1;
    if (dec7(H3)!=0 || dec7(H2)!=0 || dec7(H1)!=0 || dec7(H0)!=0 || LEDG[1]!=0) err = err + 1;
    if (dec7(H7)!=2 || dec7(H6)!=0 || dec7(H5)!=0 || dec7(H4)!=9) err = err + 1;
    $display("Step 1 reset     : time=%0d%0d:%0d%0d ID=%0d%0d%0d%0d alarm=%0d err=%0d",
             dec7(H3), dec7(H2), dec7(H1), dec7(H0), dec7(H7), dec7(H6), dec7(H5), dec7(H4), LEDG[1], err);

    // 2. Load 01:05 (fast mode = 1, run = 0)
    SW[15:0] = 16'h0105; SW[16] = 0; SW[17] = 1;
    KEY[0] = 0; @(posedge clk); @(posedge clk); KEY[0] = 1; #1;
    if (dec7(H3)!=0 || dec7(H2)!=1 || dec7(H1)!=0 || dec7(H0)!=5) err = err + 1;
    $display("Step 2 load 01:05: time=%0d%0d:%0d%0d err=%0d", dec7(H3), dec7(H2), dec7(H1), dec7(H0), err);

    // 3. Run for 7 seconds (fast mode: 2 clks/tick) -> 01:05 -> 00:58 (tests minute borrow!)
    SW[16] = 1;
    repeat (14) @(posedge clk); #1;
    if (dec7(H3)!=0 || dec7(H2)!=0 || dec7(H1)!=5 || dec7(H0)!=8) err = err + 1;
    $display("Step 3 borrow    : after 7s time=%0d%0d:%0d%0d (expect 00:58) err=%0d",
             dec7(H3), dec7(H2), dec7(H1), dec7(H0), err);

    // 4. Pause for 20 clocks -> must stay 00:58
    SW[16] = 0;
    repeat (20) @(posedge clk); #1;
    if (dec7(H3)!=0 || dec7(H2)!=0 || dec7(H1)!=5 || dec7(H0)!=8) err = err + 1;
    $display("Step 4 pause     : time=%0d%0d:%0d%0d (expect 00:58) err=%0d",
             dec7(H3), dec7(H2), dec7(H1), dec7(H0), err);

    // 5. Resume down to 00:00 (58 more ticks = 116 clocks + margin)
    SW[16] = 1;
    repeat (130) @(posedge clk); #1;
    if (dec7(H3)!=0 || dec7(H2)!=0 || dec7(H1)!=0 || dec7(H0)!=0 || LEDG[1]!=1) err = err + 1;
    $display("Step 5 zero+alarm: time=%0d%0d:%0d%0d alarm=%0d LEDR=%h err=%0d",
             dec7(H3), dec7(H2), dec7(H1), dec7(H0), LEDG[1], LEDR, err);

    // 6. Verify LEDR flashes while alarm=1 (watch 200 clocks -> 4 toggles at 50-clk period)
    prev_led = LEDR[0];
    flashes = 0;
    repeat (200) begin
      @(posedge clk); #1;
      if (LEDR[0] !== prev_led) flashes = flashes + 1;
      if (LEDR !== 18'h00000 && LEDR !== 18'h3FFFF) err = err + 1;
      prev_led = LEDR[0];
    end
    if (flashes < 3) err = err + 1;
    $display("Step 6 LED flash : toggles=%0d (expect 4) err=%0d", flashes, err);

    // 7. Clamp invalid BCD 0x9999 -> 59:59 and clear alarm
    SW[16] = 0; SW[15:0] = 16'h9999;
    KEY[0] = 0; @(posedge clk); @(posedge clk); KEY[0] = 1; #1;
    if (dec7(H3)!=5 || dec7(H2)!=9 || dec7(H1)!=5 || dec7(H0)!=9 || LEDG[1]!=0 || LEDR!=18'b0) err = err + 1;
    $display("Step 7 clamp+clr : time=%0d%0d:%0d%0d alarm=%0d LEDR=%h err=%0d",
             dec7(H3), dec7(H2), dec7(H1), dec7(H0), LEDG[1], LEDR, err);

    $display("BONUS RESULT: %0d errors -> %s", err, err ? "FAIL" : "PASS");
    $finish;
  end
endmodule
