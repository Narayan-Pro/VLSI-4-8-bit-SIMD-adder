`timescale 1ns / 1ps
module fpga_top_cla4 (
    input         clk_100mhz,
    input  [15:0] sw,
    output [4:0]  led,
    output [6:0]  ja
);
    reg [5:0] div = 0;
    reg       clk_add = 0;
    always @(posedge clk_100mhz)
        if (div == 6'd49) begin div <= 0; clk_add <= ~clk_add; end
        else              div <= div + 1'b1;

    reg [3:0] cnt = 0;
    always @(posedge clk_add) cnt <= cnt + 1'b1;
    wire cin = sw[15] ? cnt[3] : sw[8];

    wire [3:0] sum;
    wire       cout;
    cla4_reg u_cla (.clk(clk_add), .a(sw[3:0]), .b(sw[7:4]), .cin(cin),
                    .sum(sum), .cout(cout));

    assign led = {cout, sum};
    assign ja  = {sum, cout, cin, clk_add};
endmodule
