// QPSK: 2 bits/symbol (bits_in[1:0]) -> I,Q = +/-70 (Gray mapped)
module qpsk_mod (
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
            i_out <= bits_in[0] ? -8'sd70 : 8'sd70;
            q_out <= bits_in[1] ? -8'sd70 : 8'sd70;
        end
    end
endmodule
