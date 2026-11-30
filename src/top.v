// Static region: two reconfigurable partitions (u_rp1, u_rp2), each can hold BPSK / QPSK / 16-QAM
module top (
    input  wire        clk,
    input  wire        btnC,     // reset
    input  wire [3:0]  sw,       // symbol bits
    input  wire        sel_q,    // 0: show I on LEDs, 1: show Q
    output wire [15:0] led       // [7:0] = RP1 output, [15:8] = RP2 output
);
    reg [1:0] rst_sr = 2'b11;
    always @(posedge clk) rst_sr <= {rst_sr[0], btnC};
    wire rst = rst_sr[1];

    wire [7:0] i1, q1, i2, q2;

    bpsk_mod u_rp1 (.clk(clk), .rst(rst), .bits_in(sw), .i_out(i1), .q_out(q1));
    bpsk_mod u_rp2 (.clk(clk), .rst(rst), .bits_in(sw), .i_out(i2), .q_out(q2));

    reg [15:0] led_r = 16'd0;
    always @(posedge clk) led_r <= sel_q ? {q2, q1} : {i2, i1};
    assign led = led_r;
endmodule
