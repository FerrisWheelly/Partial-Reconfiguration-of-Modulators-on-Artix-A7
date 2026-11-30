`timescale 1ns/1ps
module tb;
    reg clk = 0, rst = 1; reg [3:0] d = 0;
    wire signed [7:0] bi, bq, qi, qq, ai, aq;
    bpsk_mod  b (clk, rst, d, bi, bq);
    qpsk_mod  q (clk, rst, d, qi, qq);
    qam16_mod a (clk, rst, d, ai, aq);
    always #5 clk = ~clk;
    integer k;
    initial begin
        #22 rst = 0;
        for (k = 0; k < 16; k = k + 1) begin
            d = k; #10; #10;
            $display("bits=%b  BPSK(%0d,%0d)  QPSK(%0d,%0d)  16QAM(%0d,%0d)", d, bi,bq, qi,qq, ai,aq);
        end
        $finish;
    end
endmodule
