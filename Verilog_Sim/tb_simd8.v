`timescale 1ns / 1ps
module tb_simd8;
    reg        clk = 0;
    reg  [7:0] a = 0, b = 0;
    reg        cin0 = 0, simd_mode = 0;
    wire [7:0] sum;
    wire       cout0, cout1;

    simd8_reg dut (.clk(clk), .a(a), .b(b), .cin0(cin0), .simd_mode(simd_mode),
                   .sum(sum), .cout0(cout0), .cout1(cout1));

    always #5 clk = ~clk;

    function [9:0] golden;
        input [7:0] x, y;
        input       c, m;
        reg   [4:0] lo, hi;
        begin
            lo = x[3:0] + y[3:0] + c;
            hi = x[7:4] + y[7:4] + (m ? 1'b0 : lo[4]);
            golden = {hi[4], lo[4], hi[3:0], lo[3:0]};
        end
    endfunction

    reg [17:0] op1, op2;
    reg [9:0]  exp1, exp2;
    reg [1:0]  valid   = 0;
    integer    checks = 0, errors = 0;

    always @(posedge clk) begin
        op1   <= {simd_mode, cin0, b, a};
        exp1  <= golden(a, b, cin0, simd_mode);
        op2   <= op1;
        exp2  <= exp1;
        valid <= {valid[0], 1'b1};
    end

    always @(negedge clk) if (valid[1]) begin
        checks = checks + 1;
        if ({cout1, cout0, sum} !== exp2) begin
            errors = errors + 1;
            $display("ERROR %4d ns | mode=%b A=%h B=%h cin0=%b | got c1=%b c0=%b SUM=%h, expected c1=%b c0=%b SUM=%h",
                     $time, op2[17], op2[7:0], op2[15:8], op2[16], cout1, cout0, sum,
                     exp2[9], exp2[8], exp2[7:0]);
        end else
            $display("%4d ns | mode=%b A=%h B=%h cin0=%b | cout1=%b cout0=%b SUM=%h | PASS",
                     $time, op2[17], op2[7:0], op2[15:8], op2[16], cout1, cout0, sum);
    end

    task apply (input m_in, input [7:0] ta, input [7:0] tb, input tc);
        begin
            @(negedge clk);
            simd_mode = m_in; a = ta; b = tb; cin0 = tc;
        end
    endtask

    initial begin
        $dumpfile("tb_simd8.vcd");
        $dumpvars(0, tb_simd8);

        $display("=== Directed test vectors (result appears 2 clock edges after input) ===");
        apply(0, 8'hFF, 8'h00, 0);
        apply(0, 8'hFF, 8'h00, 1);
        apply(0, 8'h2F, 8'h31, 0);
        apply(0, 8'h80, 8'h80, 0);
        apply(0, 8'hFF, 8'hFF, 1);
        apply(1, 8'hFF, 8'h00, 1);
        apply(1, 8'h2F, 8'h31, 0);
        apply(1, 8'h88, 8'h88, 1);
        apply(0, 8'h2F, 8'h31, 0);
        apply(0, 8'h00, 8'h00, 0);
        repeat (2) @(negedge clk);

        $display("RESULT: %0d checks, %0d errors -> %s",
                 checks, errors, (errors == 0) ? "ALL PASS" : "FAIL");
        $finish;
    end
endmodule
