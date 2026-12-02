`timescale 1ns / 1ps
module cla4 (
    input      [3:0] a,
    input      [3:0] b,
    input            cin,
    output reg [3:0] sum,
    output reg       cout
);
    reg [3:0] p, g;
    reg [4:0] c;

    always @(*) begin
        p = a ^ b;
        g = a & b;

        c[0] = cin;
        c[1] = g[0] | (p[0] & c[0]);
        c[2] = g[1] | (p[1] & g[0]) | (p[1] & p[0] & c[0]);
        c[3] = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0])
                    | (p[2] & p[1] & p[0] & c[0]);
        c[4] = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1])
                    | (p[3] & p[2] & p[1] & g[0])
                    | (p[3] & p[2] & p[1] & p[0] & c[0]);

        sum  = p ^ c[3:0];
        cout = c[4];
    end
endmodule
module cla4_reg (
    input            clk,
    input      [3:0] a,
    input      [3:0] b,
    input            cin,
    output reg [3:0] sum,
    output reg       cout
);
    reg  [3:0] a_q, b_q;
    reg        cin_q;
    wire [3:0] s;
    wire       co;

    always @(posedge clk) begin
        a_q   <= a;
        b_q   <= b;
        cin_q <= cin;
    end

    cla4 u_cla (.a(a_q), .b(b_q), .cin(cin_q), .sum(s), .cout(co));

    always @(posedge clk) begin
        sum  <= s;
        cout <= co;
    end
endmodule
module simd8 (
    input  [7:0] a,
    input  [7:0] b,
    input        cin0,
    input        simd_mode,
    output [7:0] sum,
    output       cout0,
    output       cout1
);
    wire cin1;

    cla4 cla0 (.a(a[3:0]), .b(b[3:0]), .cin(cin0), .sum(sum[3:0]), .cout(cout0));

    assign cin1 = ~(~cout0 | simd_mode);

    cla4 cla1 (.a(a[7:4]), .b(b[7:4]), .cin(cin1), .sum(sum[7:4]), .cout(cout1));
endmodule

module simd8_reg (
    input            clk,
    input      [7:0] a,
    input      [7:0] b,
    input       cin0,
    input       simd_mode,
    output reg [7:0] sum,
    output reg       cout0,
    output reg       cout1
);
    reg  [7:0] a_q, b_q;
    reg        cin0_q, mode_q;
    wire [7:0] s;
    wire       c0, c1;

    always @(posedge clk) begin
        a_q    <= a;
        b_q    <= b;
        cin0_q <= cin0;
        mode_q <= simd_mode;
    end

    simd8 u_simd (.a(a_q), .b(b_q), .cin0(cin0_q), .simd_mode(mode_q),
                  .sum(s), .cout0(c0), .cout1(c1));

    always @(posedge clk) begin
        sum   <= s;
        cout0 <= c0;
        cout1 <= c1;
    end
endmodule
