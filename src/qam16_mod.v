// 16-QAM: 4 bits/symbol. bits_in[3:2] -> I, bits_in[1:0] -> Q
// Gray levels: 00=-90, 01=-30, 11=+30, 10=+90
module qam16_mod (
    input  wire              clk,
    input  wire              rst,
    input  wire [3:0]        bits_in,
    output reg signed [7:0]  i_out,
    output reg signed [7:0]  q_out
);
    function signed [7:0] level;
        input [1:0] b;
        begin
            case (b)
                2'b00:   level = -8'sd90;
                2'b01:   level = -8'sd30;
                2'b11:   level =  8'sd30;
                default: level =  8'sd90;   // 2'b10
            endcase
        end
    endfunction

    always @(posedge clk) begin
        if (rst) begin
            i_out <= 8'sd0;
            q_out <= 8'sd0;
        end else begin
            i_out <= level(bits_in[3:2]);
            q_out <= level(bits_in[1:0]);
        end
    end
endmodule
