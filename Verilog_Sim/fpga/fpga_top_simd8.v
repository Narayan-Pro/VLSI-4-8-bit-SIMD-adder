`timescale 1ns / 1ps
module fpga_top_simd8 (
    input         clk_100mhz,
    input  [15:0] sw,
    input  [2:0]  btn,
    output [15:0] led,
    output [4:0]  ja,
    output [7:0]  jb
);
    reg [5:0] div = 0;
    reg       clk_add = 0;
    always @(posedge clk_100mhz)
        if (div == 6'd49) begin div <= 0; clk_add <= ~clk_add; end
        else              div <= div + 1'b1;

    reg [11:0] cnt = 0;
    reg [2:0]  btn_q = 0;
    reg        simd_mode = 0, cin_man = 0, auto_en = 0;
    always @(posedge clk_add) begin
        cnt <= cnt + 1'b1;
        if (cnt == 0) begin
            btn_q <= btn;
            if (btn[0] & ~btn_q[0]) simd_mode <= ~simd_mode;
            if (btn[1] & ~btn_q[1]) cin_man   <= ~cin_man;
            if (btn[2] & ~btn_q[2]) auto_en   <= ~auto_en;
        end
    end
    wire cin0 = auto_en ? cnt[3] : cin_man;

    wire [7:0] sum;
    wire       cout0, cout1;
    simd8_reg u_simd (.clk(clk_add), .a(sw[7:0]), .b(sw[15:8]), .cin0(cin0),
                      .simd_mode(simd_mode), .sum(sum), .cout0(cout0), .cout1(cout1));

    assign led = {simd_mode, cin0, auto_en, 3'b000, cout1, cout0, sum};
    assign ja  = {cout1, cout0, simd_mode, cin0, clk_add};
    assign jb  = sum;
endmodule
