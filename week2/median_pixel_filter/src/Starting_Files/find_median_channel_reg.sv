
import pixel_pkg::PIXEL_W;
import pixel_pkg::find_median_channel;

module find_median_channel_reg(
    input  logic clk,
    input  logic en,
    input  logic [PIXEL_W-1:0] value_0_i,
    input  logic [PIXEL_W-1:0] value_1_i,
    input  logic [PIXEL_W-1:0] value_2_i,
    input  logic [PIXEL_W-1:0] value_3_i,
    output logic median_channel_o
);

    logic [ PIXEL_W-1:0 ] value_0_q;
    logic [ PIXEL_W-1:0 ] value_1_q;
    logic [ PIXEL_W-1:0 ] value_2_q;
    logic [ PIXEL_W-1:0 ] value_3_q;

    logic [ PIXEL_W-1:0 ] median_channel_d, median_channel_q;    

    assign median_channel_o = median_channel_q;

    always_comb
    begin
        median_channel_d = find_median_channel(
            value_0_q, value_1_q, value_2_q, value_3_q
        );
    end

    always_ff @ ( posedge clk )
    begin
        if ( en )
        begin
            value_0_q <= value_0_i;
            value_1_q <= value_1_i;
            value_2_q <= value_2_i;
            value_3_q <= value_3_i;
 
            median_channel_q <= median_channel_d;
        end   
    end

endmodule: find_median_channel_reg

