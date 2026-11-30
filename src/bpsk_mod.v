// BPSK: 1 bit/symbol (bits_in[0]) -> I = +/-100, Q = 0
module bpsk_mod (
    input  wire              clk,
    input  wire              rst,
    input  wire [3:0]        bits_in,
    output reg signed [7:0]  i_out,
    output reg signed [7:0]  q_out
);
    always @(posedge clk) begin
        if (rst) begin
            i_out <= 8'sd0;
            q_out <= 8'sd0;
        end else begin
            i_out <= bits_in[0] ? -8'sd100 : 8'sd100;
            q_out <= 8'sd0;
        end
    end
endmodule
