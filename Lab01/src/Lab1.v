============================================================================
// EXPERIMENT 1: ALL LOGIC GATES
// ============================================================================
module allgate_DF (input a, b, output yand, yor, ynot, ynand, ynor, yxor, yxnor);
    assign yand  = a & b;
    assign yor   = a | b;
    assign ynot  = ~a;
    assign ynand = ~(a & b);
    assign ynor  = ~(a | b);
    assign yxor  = a ^ b;
    assign yxnor = ~(a ^ b);
endmodule

module allgate_BH (input a, b, output reg yand, yor, ynot, ynand, ynor, yxor, yxnor);
    always @(*) begin
        yand  = a & b;
        yor   = a | b;
        ynot  = ~a;
        ynand = ~(a & b);
        ynor  = ~(a | b);
        yxor  = a ^ b;
        yxnor = ~(a ^ b);
    end
endmodule

module allgate_GL (input a, b, output yand, yor, ynot, ynand, ynor, yxor, yxnor);
    and  G1(yand, a, b);
    or   G2(yor, a, b);
    not  G3(ynot, a);
    nand G4(ynand, a, b);
    nor  G5(ynor, a, b);
    xor  G6(yxor, a, b);
    xnor G7(yxnor, a, b);
endmodule

// Top-level Exp 1: SW[1]=a, SW[2]=b | LEDG[6:0] = 7 c?ng logic
module lab1_ex1(input [17:0] SW, output [7:0] LEDG, output [17:0] LEDR);
    assign LEDR = SW;
    // Ð?i allgate_DF thành allgate_BH ho?c allgate_GL khi test ki?u khác
    allgate_DF DUT (
        .a(SW[1]), .b(SW[2]),
        .yand(LEDG[6]), .yor(LEDG[5]), .ynot(LEDG[4]),
        .ynand(LEDG[3]), .ynor(LEDG[2]), .yxor(LEDG[1]), .yxnor(LEDG[0])
    );
endmodule


// ============================================================================
// EXPERIMENT 2: HALF ADDER
// ============================================================================
module half_adder_dataflow(input a, b, output s, Cout);
    assign s    = a ^ b;
    assign Cout = a & b;
endmodule

module half_adder_behavior(input a, b, output reg sum, carry);
    always @(*) begin
        sum   = a ^ b;
        carry = a & b;
    end
endmodule

module half_adder_structeral(input a, b, output s, Cout);
    xor G1(s, a, b);
    and G2(Cout, a, b);
endmodule

// Top-level Exp 2: SW[0]=a, SW[1]=b | LEDG[0]=Sum, LEDG[1]=Carry
module lab1_ex2(input [17:0] SW, output [7:0] LEDG, output [17:0] LEDR);
    assign LEDR[1:0] = SW[1:0];
    // Có th? thay b?ng half_adder_behavior(.a, .b, .sum, .carry) ho?c half_adder_structeral
    half_adder_dataflow DUT (
        .a(SW[0]), .b(SW[1]),
        .s(LEDG[0]), .Cout(LEDG[1])
    );
endmodule


// ============================================================================
// EXPERIMENT 3: FULL ADDER (Dùng chung cho c? Experiment 4)
// ============================================================================
module full_adder_DF(input a, b, cin, output S, Cout);
    assign S    = a ^ b ^ cin;
    assign Cout = (a & b) | (b & cin) | (a & cin);
endmodule

module full_adder_BH_case(input A, B, Cin, output reg S, Cout);
    always @(*) begin
        case ({A, B, Cin})
            3'b000: begin S = 0; Cout = 0; end
            3'b001: begin S = 1; Cout = 0; end
            3'b010: begin S = 1; Cout = 0; end
            3'b011: begin S = 0; Cout = 1; end
            3'b100: begin S = 1; Cout = 0; end
            3'b101: begin S = 0; Cout = 1; end
            3'b110: begin S = 0; Cout = 1; end
            3'b111: begin S = 1; Cout = 1; end
        endcase
    end
endmodule

module full_adder_BH_ifelse(input A, B, Cin, output reg S, Cout);
    always @(*) begin
        if      (A==0 && B==0 && Cin==0) begin S = 0; Cout = 0; end
        else if (A==0 && B==0 && Cin==1) begin S = 1; Cout = 0; end
        else if (A==0 && B==1 && Cin==0) begin S = 1; Cout = 0; end
        else if (A==0 && B==1 && Cin==1) begin S = 0; Cout = 1; end
        else if (A==1 && B==0 && Cin==0) begin S = 1; Cout = 0; end
        else if (A==1 && B==0 && Cin==1) begin S = 0; Cout = 1; end
        else if (A==1 && B==1 && Cin==0) begin S = 0; Cout = 1; end
        else                             begin S = 1; Cout = 1; end
    end
endmodule

module full_adder_STRU(input A, B, Cin, output Sum, Carry);
    wire x, y, z;
    xor g1(x, A, B);
    xor g2(Sum, x, Cin);
    and g3(y, x, Cin);
    and g4(z, A, B);
    or  g5(Carry, y, z);
endmodule

// Top-level Exp 3: SW[0]=A, SW[1]=B, SW[2]=Cin | LEDG[0]=Sum, LEDG[1]=Carry
module lab1_ex3(input [17:0] SW, output [7:0] LEDG, output [17:0] LEDR);
    assign LEDR[2:0] = SW[2:0];
    // Có th? thay b?ng full_adder_DF, full_adder_BH_case ho?c full_adder_BH_ifelse
    full_adder_STRU DUT (
        .A(SW[0]), .B(SW[1]), .Cin(SW[2]),
        .Sum(LEDG[0]), .Carry(LEDG[1])
    );
endmodule


// ============================================================================
// EXPERIMENT 4: 4-BIT RIPPLE CARRY ADDER
// ============================================================================
module four_bit_adder_STRU(input cin, input [3:0] a, b, output [3:0] s, output cout);
    wire [2:0] w_carry;
    full_adder_STRU C1(a[0], b[0], cin,        s[0], w_carry[0]);
    full_adder_STRU C2(a[1], b[1], w_carry[0], s[1], w_carry[1]);
    full_adder_STRU C3(a[2], b[2], w_carry[1], s[2], w_carry[2]);
    full_adder_STRU C4(a[3], b[3], w_carry[2], s[3], cout);
endmodule

module Four_bit_Adder_DF(input [3:0] A, B, input Cin, output [3:0] Sum, output Cout);
    wire [4:0] temp;
    assign temp = A + B + Cin;
    assign Sum  = temp[3:0];
    assign Cout = temp[4];
endmodule

module Four_bit_Adder_BH(input [3:0] A, B, input Cin, output reg [3:0] Sum, output reg Cout);
    always @(*) begin
        {Cout, Sum} = A + B + Cin;
    end
endmodule

// Top-level Exp 4: SW[3:0]=A, SW[7:4]=B, SW[8]=Cin | LEDG[3:0]=Sum, LEDG[4]=Cout
module lab1_ex4(input [17:0] SW, output [7:0] LEDG, output [17:0] LEDR);
    assign LEDR[8:0] = SW[8:0];
    four_bit_adder_STRU DUT (
        .cin(SW[8]), .a(SW[3:0]), .b(SW[7:4]),
        .s(LEDG[3:0]), .cout(LEDG[4])
    );
endmodule


// ============================================================================
// EXPERIMENT 5: 2:1 MULTIPLEXER
// ============================================================================
module mux21_data_flow(input i0, i1, sel, output y);
    assign y = (i0 & (~sel)) | (i1 & sel);
endmodule

module mux21_Behavioural(input i0, i1, sel, output reg y);
    always @(*) begin
        if (sel == 0) y = i0;
        else          y = i1;
    end
endmodule

module mux21_structural(input i0, i1, sel, output y);
    wire net1, net2, net3;
    not g1(net1, sel);
    and g2(net2, i1, sel);
    and g3(net3, i0, net1);
    or  g4(y, net3, net2);
endmodule

// Top-level Exp 5: SW[0]=i0, SW[1]=i1, SW[2]=sel | LEDG[0]=y
module lab1_ex5(input [17:0] SW, output [7:0] LEDG, output [17:0] LEDR);
    assign LEDR[2:0] = SW[2:0];
    mux21_data_flow DUT (.i0(SW[0]), .i1(SW[1]), .sel(SW[2]), .y(LEDG[0]));
endmodule


// ============================================================================
// EXPERIMENT 6: 4:1 MULTIPLEXER (Dùng chung cho c? Experiment 7)
// ============================================================================
module mux41_strutural(input i0, i1, i2, i3, s0, s1, output y);
    wire n_s0, n_s1, a0, a1, a2, a3;
    not g0(n_s0, s0);
    not g1(n_s1, s1);
    and g2(a0, i0, n_s0, n_s1);
    and g3(a1, i1, n_s1, s0);
    and g4(a2, i2, s1,   n_s0);
    and g5(a3, i3, s1,   s0);
    or  g6(y, a0, a1, a2, a3);
endmodule

module mux41_df(input i0, i1, i2, i3, s0, s1, output y);
    assign y = (i0 & (~s1) & (~s0)) |
               (i1 & (~s1) & s0)    |
               (i2 & s1    & (~s0)) |
               (i3 & s1    & s0);
endmodule

module mux41beh_v2(input [3:0] in, input [1:0] s, output reg y);
    always @(*) begin
        case (s)
            2'b00: y = in[0];
            2'b01: y = in[1];
            2'b10: y = in[2];
            2'b11: y = in[3];
        endcase
    end
endmodule

// Top-level Exp 6: SW[3:0]=i0..i3, SW[4]=s0, SW[5]=s1 | LEDG[0]=y
module lab1_ex6(input [17:0] SW, output [7:0] LEDG, output [17:0] LEDR);
    assign LEDR[5:0] = SW[5:0];
    mux41_df DUT (
        .i0(SW[0]), .i1(SW[1]), .i2(SW[2]), .i3(SW[3]),
        .s0(SW[4]), .s1(SW[5]),
        .y(LEDG[0])
    );
endmodule


// ============================================================================
// EXPERIMENT 7: 16:1 MULTIPLEXER (Ghép t? 5 b? 4:1 MUX)
// ============================================================================
module mux16to1_STRU(input [15:0] D, input [3:0] S, output Y);
    wire [3:0] w;
    // T?ng 1: 4 b? MUX 4:1 ch?n theo S[1:0]
    mux41_df M0 (.i0(D[0]),  .i1(D[1]),  .i2(D[2]),  .i3(D[3]),  .s0(S[0]), .s1(S[1]), .y(w[0]));
    mux41_df M1 (.i0(D[4]),  .i1(D[5]),  .i2(D[6]),  .i3(D[7]),  .s0(S[0]), .s1(S[1]), .y(w[1]));
    mux41_df M2 (.i0(D[8]),  .i1(D[9]),  .i2(D[10]), .i3(D[11]), .s0(S[0]), .s1(S[1]), .y(w[2]));
    mux41_df M3 (.i0(D[12]), .i1(D[13]), .i2(D[14]), .i3(D[15]), .s0(S[0]), .s1(S[1]), .y(w[3]));
    // T?ng 2: 1 b? MUX 4:1 ch?n theo S[3:2]
    mux41_df M4 (.i0(w[0]),  .i1(w[1]),  .i2(w[2]),  .i3(w[3]),  .s0(S[2]), .s1(S[3]), .y(Y));
endmodule

// Top-level Exp 7 trên kit DE2:
// - SW[15:0]  : 16 ngõ vào d? li?u D0..D15
// - SW[17:16] : 2 bit ch?n th?p S[1:0]
// - KEY[1:0]  : 2 bit ch?n cao S[3:2] (nh?n gi? KEY = m?c 1, th? ra = m?c 0)
// - LEDG[0]   : Ngõ ra Y
module lab1_ex7(input [17:0] SW, input [3:0] KEY, output [7:0] LEDG, output [17:0] LEDR);
    assign LEDR[15:0] = SW[15:0];
    mux16to1_STRU DUT (
        .D(SW[15:0]),
        .S({~KEY[1], ~KEY[0], SW[17], SW[16]}),
        .Y(LEDG[0])
    );
endmodule