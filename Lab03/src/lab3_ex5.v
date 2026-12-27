// ============================================================================
//  DSD Lab 3 - Experiment 5 : RAM - pattern recorder and player
//  A small digital system: controller FSM + address/length registers + RAM
//  Board   : Altera DE2 (Cyclone II EP2C35F672C6) / DE2-115
//  Student : Tran Huynh Trong Dai - EEEEIU22009
// ============================================================================

// ---------------------------------------------------------------------------
// ram16x8 : single-port RAM, synchronous write and synchronous read
//           (read-first: dout shows the OLD word during a write)
//           Quartus infers an embedded memory block (M4K on Cyclone II, M9K on Cyclone IV).
// ---------------------------------------------------------------------------
module ram16x8 (input clk, input we, input [3:0] addr, input [7:0] din,
                output reg [7:0] dout);
  reg [7:0] mem [0:15];

  always @(posedge clk) begin
    if (we)
      mem[addr] <= din;                // synchronous write
    dout <= mem[addr];                 // synchronous read (read-first / old data)
  end
endmodule

// ---------------------------------------------------------------------------
// recorder : controller FSM
//   REC   : wait for a 'store' pulse (KEY1) -> WRITE; or mode=1 & len>0 -> PLAY
//   WRITE : one clock with we = 1, then addr+1, len+1 -> REC
//   PLAY  : on every tick show the next stored word, loop over 0..len-1
//   mode = 0 record, 1 play; clear empties the memory (len = 0)
// ---------------------------------------------------------------------------
module recorder (input clk, input rst_n, input mode, input store, input clear,
                 input tick, output reg we, output reg [3:0] addr,
                 output reg [4:0] len, output [1:0] state);
  localparam [1:0] REC = 2'd0, WRITE = 2'd1, PLAY = 2'd2;
  reg [1:0] st;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      st   <= REC;
      we   <= 1'b0;
      addr <= 4'd0;
      len  <= 5'd0;
    end else if (clear) begin          // clear has highest priority
      st   <= REC;
      we   <= 1'b0;
      addr <= 4'd0;
      len  <= 5'd0;
    end else begin
      we <= 1'b0;                      // default: write enable asserted only for WRITE
      case (st)
        REC: begin
          if (mode && (len > 5'd0)) begin
            st   <= PLAY;
            addr <= 4'd0;
          end else if (store && (len < 5'd16)) begin
            st   <= WRITE;
            we   <= 1'b1;              // asserted during the single WRITE clock cycle
          end
        end

        WRITE: begin
          st   <= REC;
          addr <= addr + 4'd1;
          len  <= len + 5'd1;
        end

        PLAY: begin
          if (!mode) begin
            st   <= REC;
            addr <= len[3:0];          // resume appending at next free slot
          end else if (tick) begin
            if ({1'b0, addr} >= (len - 5'd1))
              addr <= 4'd0;
            else
              addr <= addr + 4'd1;
          end
        end

        default: begin
          st   <= REC;
          addr <= 4'd0;
          len  <= 5'd0;
        end
      endcase
    end
  end

  assign state = st;
endmodule

// ---------------------------------------------------------------------------
// Top level
//   SW[7:0] = data to record   SW[17] = mode (0 record, 1 play)
//   KEY[1] = store (record one word)   KEY[0] = clear memory   KEY[3] = reset
//   LEDR[7:0] = played word (play) or switch data (record)
//   HEX1-HEX0 = RAM output    HEX5-HEX4 = address    HEX7-HEX6 = length
//   LEDG[0] = REC, LEDG[1] = PLAY, LEDG[2] = memory full
// ---------------------------------------------------------------------------
module lab3_ex5 #(parameter integer CLK_HZ = 50_000_000)
  (input CLOCK_50, input [3:0] KEY, input [17:0] SW,
   output [17:0] LEDR, output [8:0] LEDG,
   output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5, HEX6, HEX7);

  wire clk = CLOCK_50, rst_n = KEY[3];
  wire tick, store, clear, h1, h0, we;
  wire [3:0] addr;
  wire [4:0] len;
  wire [1:0] st;
  wire [7:0] q;

  tick_gen #(.N(CLK_HZ / 2)) g2 (.clk(clk), .rst_n(rst_n), .tick(tick));     // 2 words/s
  key_pulse k1 (.clk(clk), .rst_n(rst_n), .key_n(KEY[1]), .pulse(store), .pressed(h1));
  key_pulse k0 (.clk(clk), .rst_n(rst_n), .key_n(KEY[0]), .pulse(clear), .pressed(h0));

  recorder u_ctl (.clk(clk), .rst_n(rst_n), .mode(SW[17]), .store(store), .clear(clear),
                  .tick(tick), .we(we), .addr(addr), .len(len), .state(st));
  ram16x8  u_ram (.clk(clk), .we(we), .addr(addr), .din(SW[7:0]), .dout(q));

  assign LEDR = {10'b0, (st == 2'd2) ? q : SW[7:0]};
  assign LEDG = {6'b0, len == 5'd16, st == 2'd2, st != 2'd2};
  hex7seg h_0 (.hex(q[3:0]),         .seg(HEX0));
  hex7seg h_1 (.hex(q[7:4]),         .seg(HEX1));
  hex7seg h_4 (.hex(addr),           .seg(HEX4));
  hex7seg h_5 (.hex(4'd0),           .seg(HEX5));
  hex7seg h_6 (.hex(len[3:0]),       .seg(HEX6));
  hex7seg h_7 (.hex({3'b0, len[4]}), .seg(HEX7));
  assign HEX2 = 7'h7F, HEX3 = 7'h7F;
endmodule
