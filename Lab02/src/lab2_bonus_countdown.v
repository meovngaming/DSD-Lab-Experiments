// ============================================================================
//  DSD Lab 2 - Additional Exercise (Bonus) : MM:SS Countdown Timer with Alarm
//  Reuses tick_gen (Exp 4) and hex7seg (Exp 1). Uses parameterized
//  down-counting BCD counters with gated borrow outputs on a single 50 MHz clk.
//  Student : Tran Huynh Trong Dai - EEEEIU22009 (STUDENT_ID = 16'h2009)
// ============================================================================

// ---------------------------------------------------------------------------
// bcd_down_counter : counts MAX..0 when en = 1, synchronous load (clamped to
//                    MAX for invalid BCD > MAX), gated borrow out bo.
//                    bo = 1 while q == 0 and en = 1 (will wrap to MAX).
// ---------------------------------------------------------------------------
module bcd_down_counter #(parameter [3:0] MAX = 4'd9)
  (input clk, input rst_n, input load, input [3:0] load_val, input en,
   output reg [3:0] q, output bo);

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      q <= 4'd0;
    end else if (load) begin
      q <= (load_val > MAX) ? MAX : load_val;
    end else if (en) begin
      if (q == 4'd0) q <= MAX;
      else           q <= q - 4'd1;
    end
  end

  assign bo = en && (q == 4'd0);
endmodule

// ---------------------------------------------------------------------------
// Top level: MM:SS Countdown Timer with Alarm
//   SW[15:0] = BCD load time: {min_tens[15:12], min_ones[11:8],
//                              sec_tens[7:4],   sec_ones[3:0]}
//   SW[16]   = run (1) / pause (0)
//   SW[17]   = fast mode (100 Hz) for quick minute verification
//   KEY[0]   = load MM:SS from SW[15:0] (clears alarm)
//   KEY[3]   = asynchronous reset (00:00, alarm off)
//   HEX3..HEX0 = remaining MM:SS        HEX7..HEX4 = Student ID (2009)
//   LEDR[17:0] = flashes all 18 LEDs at 2 Hz when alarm is active
//   LEDG[0]    = run, LEDG[1] = alarm active, LEDG[2] = fast mode
// ---------------------------------------------------------------------------
module lab2_bonus_countdown #(parameter integer CLK_HZ = 50_000_000,
                              parameter [15:0] STUDENT_ID = 16'h2009)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);

  wire clk   = CLOCK_50;
  wire rst_n = KEY[3];
  wire load  = ~KEY[0];
  wire run   = SW[16];
  wire tick_1hz, tick_100hz, tick_4hz, tick;
  wire [3:0] s0, s1, m0, m1;
  wire b0, b1, b2, b3;
  wire is_zero;
  wire count_en;
  reg  alarm;
  reg  flash;

  tick_gen #(.N(CLK_HZ))       t1   (.clk(clk), .rst_n(rst_n), .tick(tick_1hz));
  tick_gen #(.N(CLK_HZ / 100)) t100 (.clk(clk), .rst_n(rst_n), .tick(tick_100hz));
  tick_gen #(.N(CLK_HZ / 4))   t4   (.clk(clk), .rst_n(rst_n), .tick(tick_4hz));

  assign tick     = SW[17] ? tick_100hz : tick_1hz;
  assign is_zero  = (m1 == 4'd0) && (m0 == 4'd0) && (s1 == 4'd0) && (s0 == 4'd0);
  assign count_en = tick && run && !is_zero && !load;

  // Cascade four down-counting BCD stages with borrow chain
  bcd_down_counter #(.MAX(4'd9)) u_s0 (
    .clk(clk), .rst_n(rst_n), .load(load), .load_val(SW[3:0]),   .en(count_en), .q(s0), .bo(b0)
  );
  bcd_down_counter #(.MAX(4'd5)) u_s1 (
    .clk(clk), .rst_n(rst_n), .load(load), .load_val(SW[7:4]),   .en(b0),       .q(s1), .bo(b1)
  );
  bcd_down_counter #(.MAX(4'd9)) u_m0 (
    .clk(clk), .rst_n(rst_n), .load(load), .load_val(SW[11:8]),  .en(b1),       .q(m0), .bo(b2)
  );
  bcd_down_counter #(.MAX(4'd5)) u_m1 (
    .clk(clk), .rst_n(rst_n), .load(load), .load_val(SW[15:12]), .en(b2),       .q(m1), .bo(b3)
  );

  // Trigger alarm when counting down from 00:01 -> 00:00 (or running at 00:00)
  wire reaching_zero = count_en && (m1 == 4'd0) && (m0 == 4'd0) && (s1 == 4'd0) && (s0 == 4'd1);

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      alarm <= 1'b0;
      flash <= 1'b0;
    end else begin
      if (load) begin
        alarm <= 1'b0;
        flash <= 1'b0;
      end else if (reaching_zero) begin
        alarm <= 1'b1;
        flash <= 1'b1;
      end else if (alarm && tick_4hz) begin
        flash <= ~flash;                       // toggles at 4 Hz -> 2 Hz blink
      end
    end
  end

  assign LEDR = alarm ? {18{flash}} : 18'b0;
  assign LEDG = {6'b0, SW[17], alarm, run};

  hex7seg h0 (.hex(s0), .seg(HEX0));
  hex7seg h1 (.hex(s1), .seg(HEX1));
  hex7seg h2 (.hex(m0), .seg(HEX2));
  hex7seg h3 (.hex(m1), .seg(HEX3));
  hex7seg h4 (.hex(STUDENT_ID[3:0]),   .seg(HEX4));
  hex7seg h5 (.hex(STUDENT_ID[7:4]),   .seg(HEX5));
  hex7seg h6 (.hex(STUDENT_ID[11:8]),  .seg(HEX6));
  hex7seg h7 (.hex(STUDENT_ID[15:12]), .seg(HEX7));
endmodule
