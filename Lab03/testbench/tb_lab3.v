// ============================================================================
//  DSD Lab 3 - Self-Checking Testbench (Experiments 1 to 5)
//  Student : Tran Huynh Trong Dai - EEEEIU22009
//  Tests   :
//    [EX1] key_pulse synchronizer & falling-edge detector
//    [EX2] seq1011_moore & seq1011_mealy on 11-bit overlapping stream 10110111011
//    [EX3] tl_timer + tl_fsm full 22 s cycle + pedestrian shortening + edge cases
//    [EX4] msg_rom + scroller ("HELLO dSd LAb3 - EEEEIU22009   ", LEN = 31)
//    [EX5] ram16x8 + recorder (record 3C/A5/81, play loop, append 0F, full=16, clear)
// ============================================================================
`timescale 1ns/1ps

module tb_lab3;
  reg clk = 1'b0;
  always #10 clk = ~clk;  // 50 MHz (20 ns period)

  integer total_errors = 0;

  // --------------------------------------------------------------------------
  // EX1 signals: key_pulse
  // --------------------------------------------------------------------------
  reg  ex1_rst_n = 1'b0, ex1_key_n = 1'b1;
  wire ex1_pulse, ex1_pressed;
  key_pulse u_ex1 (.clk(clk), .rst_n(ex1_rst_n), .key_n(ex1_key_n),
                   .pulse(ex1_pulse), .pressed(ex1_pressed));

  // --------------------------------------------------------------------------
  // EX2 signals: seq1011_moore & seq1011_mealy
  // --------------------------------------------------------------------------
  reg  ex2_rst_n = 1'b0, ex2_en = 1'b0, ex2_x = 1'b0;
  wire ex2_zm, ex2_zy;
  wire [2:0] ex2_stm;
  wire [1:0] ex2_sty;
  seq1011_moore u_ex2m (.clk(clk), .rst_n(ex2_rst_n), .en(ex2_en), .x(ex2_x),
                        .z(ex2_zm), .state(ex2_stm));
  seq1011_mealy u_ex2y (.clk(clk), .rst_n(ex2_rst_n), .en(ex2_en), .x(ex2_x),
                        .z(ex2_zy), .state(ex2_sty));

  // --------------------------------------------------------------------------
  // EX3 signals: tl_timer + tl_fsm
  // --------------------------------------------------------------------------
  reg  ex3_rst_n = 1'b0, ex3_tick = 1'b0, ex3_ped = 1'b0;
  wire ex3_load, ex3_dec, ex3_last, ex3_req;
  wire [3:0] ex3_t, ex3_load_val;
  wire [2:0] ex3_ns, ex3_ew, ex3_st;
  tl_timer u_ex3_dp  (.clk(clk), .rst_n(ex3_rst_n), .load(ex3_load),
                      .load_val(ex3_load_val), .dec(ex3_dec),
                      .t(ex3_t), .last(ex3_last));
  tl_fsm   u_ex3_fsm (.clk(clk), .rst_n(ex3_rst_n), .tick(ex3_tick), .ped(ex3_ped),
                      .t(ex3_t), .last(ex3_last), .load(ex3_load),
                      .load_val(ex3_load_val), .dec(ex3_dec),
                      .ns(ex3_ns), .ew(ex3_ew), .state(ex3_st), .req(ex3_req));

  // --------------------------------------------------------------------------
  // EX4 signals: msg_rom + scroller (LEN = 31)
  // --------------------------------------------------------------------------
  reg  ex4_rst_n = 1'b0, ex4_step = 1'b0;
  wire [55:0] ex4_disp;
  wire [4:0]  ex4_addr;
  scroller #(.LEN(5'd31)) u_ex4 (.clk(clk), .rst_n(ex4_rst_n), .step(ex4_step),
                                 .disp(ex4_disp), .addr_o(ex4_addr));

  // --------------------------------------------------------------------------
  // EX5 signals: ram16x8 + recorder
  // --------------------------------------------------------------------------
  reg  ex5_rst_n = 1'b0, ex5_mode = 1'b0, ex5_store = 1'b0, ex5_clear = 1'b0, ex5_tick = 1'b0;
  reg  [7:0] ex5_din = 8'h00;
  wire ex5_we;
  wire [3:0] ex5_addr;
  wire [4:0] ex5_len;
  wire [1:0] ex5_st;
  wire [7:0] ex5_dout;
  recorder u_ex5_ctl (.clk(clk), .rst_n(ex5_rst_n), .mode(ex5_mode),
                      .store(ex5_store), .clear(ex5_clear), .tick(ex5_tick),
                      .we(ex5_we), .addr(ex5_addr), .len(ex5_len), .state(ex5_st));
  ram16x8  u_ex5_ram (.clk(clk), .we(ex5_we), .addr(ex5_addr),
                      .din(ex5_din), .dout(ex5_dout));

  // Helper task for EX3 one fast tick (1 clock wide, separated by 4 clocks)
  task ex3_do_tick;
    begin
      @(negedge clk); ex3_tick = 1'b1;
      @(negedge clk); ex3_tick = 1'b0;
      repeat (2) @(negedge clk);
    end
  endtask

  // Helper task for EX5 store one byte
  task ex5_do_store(input [7:0] val);
    begin
      @(negedge clk); ex5_din = val; ex5_store = 1'b1;
      @(negedge clk); ex5_store = 1'b0;
      repeat (2) @(negedge clk);
    end
  endtask

  // Helper task for EX5 play tick
  task ex5_do_tick;
    begin
      @(negedge clk); ex5_tick = 1'b1;
      @(negedge clk); ex5_tick = 1'b0;
      repeat (2) @(negedge clk);
    end
  endtask

  integer i, err, pcnt, ex2_hits;
  reg [10:0] stream;
  reg [2:0]  exp_m_st [0:10];
  reg [1:0]  exp_y_st [0:10];
  reg        exp_m_z  [0:10];
  reg        exp_y_z  [0:10];
  reg [6:0]  exp_hello [0:4];
  reg [7:0]  exp_play  [0:5];

  initial begin
    $dumpfile("tb_lab3.vcd");
    $dumpvars(0, tb_lab3);

    $display("======================================================================");
    $display(" DSD Lab 3 Self-Checking Testbench - Tran Huynh Trong Dai (EEEEIU22009)");
    $display("======================================================================");

    // ========================================================================
    // TEST 1: EX1 - key_pulse
    // ========================================================================
    err = 0; pcnt = 0;
    ex1_rst_n = 1'b0; ex1_key_n = 1'b1;
    repeat (3) @(negedge clk);
    ex1_rst_n = 1'b1;
    repeat (2) @(negedge clk);

    // Press #1 (hold for 6 cycles)
    #3 ex1_key_n = 1'b0;  // asynchronous press mid-cycle
    for (i = 0; i < 8; i = i + 1) begin
      @(posedge clk); #1;
      if (ex1_pulse) pcnt = pcnt + 1;
    end
    if (!ex1_pressed) begin
      $display("  [EX1 FAIL] pressed should be 1 while KEY held"); err = err + 1;
    end
    // Release #1 (hold released for 5 cycles)
    #4 ex1_key_n = 1'b1;
    for (i = 0; i < 6; i = i + 1) begin
      @(posedge clk); #1;
      if (ex1_pulse) pcnt = pcnt + 1;
    end
    if (ex1_pressed) begin
      $display("  [EX1 FAIL] pressed should be 0 after KEY released"); err = err + 1;
    end
    // Press #2 (hold for 10 cycles)
    #5 ex1_key_n = 1'b0;
    for (i = 0; i < 10; i = i + 1) begin
      @(posedge clk); #1;
      if (ex1_pulse) pcnt = pcnt + 1;
    end
    ex1_key_n = 1'b1;
    repeat (4) @(posedge clk);

    if (pcnt !== 2) begin
      $display("  [EX1 FAIL] expected 2 pulses for 2 presses, got %0d", pcnt);
      err = err + 1;
    end
    if (err == 0) $display("[PASS] EX1 key_pulse: 2 presses -> exactly %0d one-clock pulses, pressed OK", pcnt);
    else          $display("[FAIL] EX1 key_pulse: %0d errors", err);
    total_errors = total_errors + err;

    // ========================================================================
    // TEST 2: EX2 - seq1011_moore and seq1011_mealy (11-bit stream: 10110111011)
    // ========================================================================
    err = 0; ex2_hits = 0;
    // Bit #1..11 from manual table: 1,0,1,1,0,1,1,1,0,1,1
    stream = 11'b10110111011;
    exp_y_z[0]=0;  exp_m_st[0]=1;  exp_m_z[0]=0;  exp_y_st[0]=1;
    exp_y_z[1]=0;  exp_m_st[1]=2;  exp_m_z[1]=0;  exp_y_st[1]=2;
    exp_y_z[2]=0;  exp_m_st[2]=3;  exp_m_z[2]=0;  exp_y_st[2]=3;
    exp_y_z[3]=1;  exp_m_st[3]=4;  exp_m_z[3]=1;  exp_y_st[3]=1;
    exp_y_z[4]=0;  exp_m_st[4]=2;  exp_m_z[4]=0;  exp_y_st[4]=2;
    exp_y_z[5]=0;  exp_m_st[5]=3;  exp_m_z[5]=0;  exp_y_st[5]=3;
    exp_y_z[6]=1;  exp_m_st[6]=4;  exp_m_z[6]=1;  exp_y_st[6]=1;
    exp_y_z[7]=0;  exp_m_st[7]=1;  exp_m_z[7]=0;  exp_y_st[7]=1;
    exp_y_z[8]=0;  exp_m_st[8]=2;  exp_m_z[8]=0;  exp_y_st[8]=2;
    exp_y_z[9]=0;  exp_m_st[9]=3;  exp_m_z[9]=0;  exp_y_st[9]=3;
    exp_y_z[10]=1; exp_m_st[10]=4; exp_m_z[10]=1; exp_y_st[10]=1;

    ex2_rst_n = 1'b0; ex2_en = 1'b0; ex2_x = 1'b0;
    repeat (2) @(negedge clk);
    ex2_rst_n = 1'b1;
    @(negedge clk);

    $display("  EX2 Trace (11-bit stream 10110111011):");
    $display("  Bit | x | Mealy_z(pre) | Moore_st | Moore_z | Mealy_st");
    for (i = 0; i < 11; i = i + 1) begin
      ex2_x = stream[10 - i];
      #2; // check Mealy output BEFORE clock edge
      if (ex2_zy !== exp_y_z[i]) begin
        $display("  [EX2 FAIL] bit %0d pre-edge Mealy z=%b expected %b", i+1, ex2_zy, exp_y_z[i]);
        err = err + 1;
      end
      // clock one step
      ex2_en = 1'b1;
      @(posedge clk); #1;
      ex2_en = 1'b0;
      if (ex2_zm) ex2_hits = ex2_hits + 1;
      $display("   %2d | %b |      %b       |    %0d     |    %b    |    %0d",
               i+1, ex2_x, exp_y_z[i], ex2_stm, ex2_zm, ex2_sty);
      if (ex2_stm !== exp_m_st[i] || ex2_zm !== exp_m_z[i] || ex2_sty !== exp_y_st[i]) begin
        $display("  [EX2 FAIL] bit %0d mismatch: got M(%0d,%b) Y(%0d), exp M(%0d,%b) Y(%0d)",
                 i+1, ex2_stm, ex2_zm, ex2_sty, exp_m_st[i], exp_m_z[i], exp_y_st[i]);
        err = err + 1;
      end
      @(negedge clk);
    end
    if (ex2_hits !== 3) begin
      $display("  [EX2 FAIL] expected 3 detections, got %0d", ex2_hits);
      err = err + 1;
    end
    if (err == 0) $display("[PASS] EX2 seq1011 Moore & Mealy: 11/11 steps matched, %0d overlapping detections", ex2_hits);
    else          $display("[FAIL] EX2 seq1011: %0d errors", err);
    total_errors = total_errors + err;

    // ========================================================================
    // TEST 3: EX3 - Traffic-Light Controller (full 22 s cycle + pedestrian)
    // ========================================================================
    err = 0;
    ex3_rst_n = 1'b0; ex3_tick = 1'b0; ex3_ped = 1'b0;
    repeat (2) @(negedge clk);
    ex3_rst_n = 1'b1;
    @(posedge clk); #1; // first clock loads NS_G (8 s)

    // Verify full 22-second cycle: 8(NS_G) + 2(NS_Y) + 1(ALL_R1) + 8(EW_G) + 2(EW_Y) + 1(ALL_R2)
    for (i = 0; i < 22; i = i + 1) begin
      // Safety invariant: never both green/yellow, exactly 1 lamp per road
      if ((ex3_ns[0] || ex3_ns[1]) && (ex3_ew[0] || ex3_ew[1])) begin
        $display("  [EX3 FAIL] safety violation at s=%0d: ns=%b ew=%b", i, ex3_ns, ex3_ew);
        err = err + 1;
      end
      if ((ex3_ns != 3'b100 && ex3_ns != 3'b010 && ex3_ns != 3'b001) ||
          (ex3_ew != 3'b100 && ex3_ew != 3'b010 && ex3_ew != 3'b001)) begin
        $display("  [EX3 FAIL] invalid lamp encoding at s=%0d: ns=%b ew=%b", i, ex3_ns, ex3_ew);
        err = err + 1;
      end
      if (i == 0  && (ex3_st !== 3'd0 || ex3_t !== 4'd8)) err = err + 1;
      if (i == 8  && (ex3_st !== 3'd1 || ex3_t !== 4'd2)) err = err + 1;
      if (i == 10 && (ex3_st !== 3'd2 || ex3_t !== 4'd1)) err = err + 1;
      if (i == 11 && (ex3_st !== 3'd3 || ex3_t !== 4'd8)) err = err + 1;
      if (i == 19 && (ex3_st !== 3'd4 || ex3_t !== 4'd2)) err = err + 1;
      if (i == 21 && (ex3_st !== 3'd5 || ex3_t !== 4'd1)) err = err + 1;
      ex3_do_tick;
    end
    // Should wrap back to NS_G with t = 8
    if (ex3_st !== 3'd0 || ex3_t !== 4'd8) begin
      $display("  [EX3 FAIL] wrap failed: st=%0d t=%0d", ex3_st, ex3_t);
      err = err + 1;
    end

    // Pedestrian shortening test: advance 1 s (t=7 in NS_G), press ped
    ex3_do_tick; // now t=7 in NS_G
    if (ex3_t !== 4'd7) begin $display("  [EX3 FAIL] expected t=7, got %0d", ex3_t); err = err + 1; end
    @(negedge clk); ex3_ped = 1'b1;
    @(negedge clk); ex3_ped = 1'b0;
    if (!ex3_req) begin $display("  [EX3 FAIL] req should be 1 after ped"); err = err + 1; end
    ex3_do_tick; // should jump from 7 to T_SHORT=2
    if (ex3_st !== 3'd0 || ex3_t !== 4'd2 || !ex3_req) begin
      $display("  [EX3 FAIL] expected shortening to t=2 in NS_G, got st=%0d t=%0d req=%b", ex3_st, ex3_t, ex3_req);
      err = err + 1;
    end
    ex3_do_tick; // t=1
    ex3_do_tick; // enters NS_Y, req cleared!
    if (ex3_st !== 3'd1 || ex3_t !== 4'd2 || ex3_req !== 1'b0) begin
      $display("  [EX3 FAIL] expected NS_Y with req=0, got st=%0d t=%0d req=%b", ex3_st, ex3_t, ex3_req);
      err = err + 1;
    end
    // Advance to EW_G with t=2 and test no shortening when t<=2
    repeat (9) ex3_do_tick; // NS_Y(2)+ALL_R1(1)+EW_G(8->2 = 6 ticks) = 9 ticks -> EW_G, t=2
    if (ex3_st !== 3'd3 || ex3_t !== 4'd2) begin
      $display("  [EX3 FAIL] expected EW_G t=2, got st=%0d t=%0d", ex3_st, ex3_t);
      err = err + 1;
    end
    @(negedge clk); ex3_ped = 1'b1;
    @(negedge clk); ex3_ped = 1'b0;
    ex3_do_tick; // should decrement normally to t=1 (not stay at 2!)
    if (ex3_st !== 3'd3 || ex3_t !== 4'd1) begin
      $display("  [EX3 FAIL] expected EW_G t=1 (no shortening), got st=%0d t=%0d", ex3_st, ex3_t);
      err = err + 1;
    end
    ex3_do_tick; // enters EW_Y, req cleared
    if (ex3_st !== 3'd4 || ex3_req !== 1'b0) begin
      $display("  [EX3 FAIL] expected EW_Y req=0, got st=%0d req=%b", ex3_st, ex3_req);
      err = err + 1;
    end

    if (err == 0) $display("[PASS] EX3 traffic-light controller: 22 s cycle, safety invariants, ped shortening & t<=2 OK");
    else          $display("[FAIL] EX3 traffic-light controller: %0d errors", err);
    total_errors = total_errors + err;

    // ========================================================================
    // TEST 4: EX4 - ROM Scroller ("HELLO dSd LAb3 - EEEEIU22009   ", LEN=31)
    // ========================================================================
    err = 0;
    exp_hello[0] = 7'b0001001; // H
    exp_hello[1] = 7'b0000110; // E
    exp_hello[2] = 7'b1000111; // L
    exp_hello[3] = 7'b1000111; // L
    exp_hello[4] = 7'b1000000; // O

    ex4_rst_n = 1'b0; ex4_step = 1'b0;
    repeat (2) @(negedge clk);
    ex4_rst_n = 1'b1;
    repeat (2) @(negedge clk); // let sync ROM latch addr=0 (cH)

    if (ex4_disp !== {8{7'b1111111}}) begin
      $display("  [EX4 FAIL] display not blank after reset"); err = err + 1;
    end
    // Step 5 times -> HEX4..HEX0 = H E L L O
    for (i = 0; i < 5; i = i + 1) begin
      @(negedge clk); ex4_step = 1'b1;
      @(negedge clk); ex4_step = 1'b0;
      @(negedge clk);
    end
    if (ex4_disp[34:28] !== exp_hello[0] || ex4_disp[27:21] !== exp_hello[1] ||
        ex4_disp[20:14] !== exp_hello[2] || ex4_disp[13:7]  !== exp_hello[3] ||
        ex4_disp[6:0]   !== exp_hello[4]) begin
      $display("  [EX4 FAIL] HEX4..HEX0 != HELLO after 5 steps"); err = err + 1;
    end
    // Step 26 more times (total 31 steps) -> addr wraps back to 0!
    for (i = 0; i < 26; i = i + 1) begin
      @(negedge clk); ex4_step = 1'b1;
      @(negedge clk); ex4_step = 1'b0;
      @(negedge clk);
      // After step 28 (i=22, total steps = 28), HEX7..HEX0 holds "EIU22009" (indices 20..27)
      if (i == 22) begin
        // Check last 4 digits of student ID "22009" -> HEX4..HEX0 = 2 2 0 0 9
        if (ex4_disp[34:28] !== 7'b0100100 || ex4_disp[27:21] !== 7'b0100100 ||
            ex4_disp[20:14] !== 7'b1000000 || ex4_disp[13:7]  !== 7'b1000000 ||
            ex4_disp[6:0]   !== 7'b0010000) begin
          $display("  [EX4 FAIL] Student ID digits 22009 mismatch at step 28"); err = err + 1;
        end
      end
    end
    if (ex4_addr !== 5'd0) begin
      $display("  [EX4 FAIL] addr did not wrap to 0 after 31 steps (addr=%0d)", ex4_addr);
      err = err + 1;
    end
    if (err == 0) $display("[PASS] EX4 ROM scroller: HELLO + EEEEIU22009 + 31-char wrap verified");
    else          $display("[FAIL] EX4 ROM scroller: %0d errors", err);
    total_errors = total_errors + err;

    // ========================================================================
    // TEST 5: EX5 - RAM Recorder & Player
    // ========================================================================
    err = 0;
    ex5_rst_n = 1'b0; ex5_mode = 1'b0; ex5_store = 1'b0; ex5_clear = 1'b0; ex5_tick = 1'b0;
    repeat (2) @(negedge clk);
    ex5_rst_n = 1'b1;
    repeat (2) @(negedge clk);

    // Record 3C, A5, 81
    ex5_do_store(8'h3C);
    ex5_do_store(8'hA5);
    ex5_do_store(8'h81);
    if (ex5_len !== 5'd3 || ex5_addr !== 4'd3) begin
      $display("  [EX5 FAIL] after 3 stores: len=%0d addr=%0d", ex5_len, ex5_addr);
      err = err + 1;
    end

    // Switch to PLAY mode and check loop: 3C, A5, 81, 3C, A5, 81
    exp_play[0] = 8'h3C; exp_play[1] = 8'hA5; exp_play[2] = 8'h81;
    exp_play[3] = 8'h3C; exp_play[4] = 8'hA5; exp_play[5] = 8'h81;
    @(negedge clk); ex5_mode = 1'b1;
    repeat (2) @(negedge clk); // 1 clk REC->PLAY (addr=0), 1 clk sync RAM read -> 3C
    for (i = 0; i < 6; i = i + 1) begin
      if (ex5_st !== 2'd2 || ex5_dout !== exp_play[i]) begin
        $display("  [EX5 FAIL] play[%0d] st=%0d dout=%02X exp=%02X", i, ex5_st, ex5_dout, exp_play[i]);
        err = err + 1;
      end
      ex5_do_tick;
    end

    // Switch back to REC, append 0F, play and verify 4th word = 0F
    @(negedge clk); ex5_mode = 1'b0;
    repeat (2) @(negedge clk);
    ex5_do_store(8'h0F);
    if (ex5_len !== 5'd4) begin
      $display("  [EX5 FAIL] append 0F: len=%0d expected 4", ex5_len); err = err + 1;
    end
    @(negedge clk); ex5_mode = 1'b1;
    repeat (2) @(negedge clk);
    repeat (3) ex5_do_tick; // addr 0 -> 1 -> 2 -> 3
    if (ex5_dout !== 8'h0F) begin
      $display("  [EX5 FAIL] appended word at addr 3 = %02X expected 0F", ex5_dout);
      err = err + 1;
    end

    // Return to REC, fill to 16 words, verify extra store ignored
    @(negedge clk); ex5_mode = 1'b0;
    repeat (2) @(negedge clk);
    for (i = 4; i < 16; i = i + 1)
      ex5_do_store(8'h10 + i[7:0]);
    if (ex5_len !== 5'd16) begin
      $display("  [EX5 FAIL] full len=%0d expected 16", ex5_len); err = err + 1;
    end
    ex5_do_store(8'hFF); // should be ignored
    if (ex5_len !== 5'd16) begin
      $display("  [EX5 FAIL] len exceeded 16 (%0d)", ex5_len); err = err + 1;
    end

    // Clear memory, then try PLAY -> must stay in REC
    @(negedge clk); ex5_clear = 1'b1;
    @(negedge clk); ex5_clear = 1'b0;
    @(negedge clk); ex5_mode  = 1'b1;
    repeat (3) @(negedge clk);
    if (ex5_len !== 5'd0 || ex5_st !== 2'd0) begin
      $display("  [EX5 FAIL] after clear & mode=1: len=%0d st=%0d (exp 0, 0)", ex5_len, ex5_st);
      err = err + 1;
    end
    if (err == 0) $display("[PASS] EX5 RAM recorder & player: record/play/append/full(16)/clear OK");
    else          $display("[FAIL] EX5 RAM recorder & player: %0d errors", err);
    total_errors = total_errors + err;

    $display("======================================================================");
    if (total_errors == 0)
      $display(" ALL LAB 3 EXPERIMENTS PASSED (0 errors)!");
    else
      $display(" LAB 3 SIMULATION FAILED (%0d total errors)!", total_errors);
    $display("======================================================================");
    $finish;
  end
endmodule
