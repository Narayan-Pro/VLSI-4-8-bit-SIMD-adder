`timescale 1ns / 1ps
module tb_cla4;
    reg        clk = 0;
    reg  [3:0] a = 0, b = 0;
    reg        cin = 0;
    wire [3:0] sum;
    wire       cout;

    cla4_reg dut (.clk(clk), .a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    always #5 clk = ~clk;

    reg [8:0] op1, op2;
    reg [4:0] exp1, exp2;
    reg [1:0] valid   = 0;
    integer   checks = 0, errors = 0;

    always @(posedge clk) begin
        op1   <= {cin, b, a};
        exp1  <= a + b + cin;
        op2   <= op1;
        exp2  <= exp1;
        valid <= {valid[0], 1'b1};
    end

    always @(negedge clk) if (valid[1]) begin
        checks = checks + 1;
        if ({cout, sum} !== exp2) begin
            errors = errors + 1;
            $display("ERROR %4d ns | a=%b b=%b cin=%b | got cout=%b sum=%b, expected cout=%b sum=%b",
                     $time, op2[3:0], op2[7:4], op2[8], cout, sum, exp2[4], exp2[3:0]);
        end else
            $display("%4d ns | a=%b b=%b cin=%b | cout=%b sum=%b | PASS",
                     $time, op2[3:0], op2[7:4], op2[8], cout, sum);
    end

    task apply (input [3:0] ta, input [3:0] tb, input tc);
        begin
            @(negedge clk);
            a = ta; b = tb; cin = tc;
        end
    endtask

    initial begin
        $dumpfile("tb_cla4.vcd");
        $dumpvars(0, tb_cla4);

        $display("=== Directed test vectors (result appears 2 clock edges after input) ===");
        apply(4'b0000, 4'b0000, 0);
        apply(4'b1111, 4'b0000, 0);
        apply(4'b1111, 4'b0000, 1);
        apply(4'b1111, 4'b0000, 0);
        apply(4'b0111, 4'b0001, 0);
        apply(4'b1000, 4'b1000, 0);
        apply(4'b0101, 4'b1010, 1);
        apply(4'b1111, 4'b1111, 1);
        apply(4'b0110, 4'b0011, 0);
        apply(4'b0000, 4'b0000, 0);
        repeat (2) @(negedge clk);

        $display("RESULT: %0d checks, %0d errors -> %s",
                 checks, errors, (errors == 0) ? "ALL PASS" : "FAIL");
        $finish;
    end
endmodule
