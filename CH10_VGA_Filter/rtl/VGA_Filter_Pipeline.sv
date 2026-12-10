`timescale 1ns / 1ps

// pipeline
module vga_filter_pipeline (
    // clock, reset
    input  logic        i_clk,
    input  logic        i_rst,
    // port
    input  logic        i_Hsync,
    input  logic        i_Vsync,
    input  logic [11:0] i_rgb,
    output logic        o_Hsync,
    output logic        o_Vsync,
    output logic [11:0] o_rgb
);
    // logic
    logic r_Hsync_1, r_Vsync_1, r_Hsync_2, r_Vsync_2;
    // r_Hsync_3,
    // r_Vsync_3,
    // r_Hsync_4,
    // r_Vsync_4;
    logic [11:0] r_rgb_1, r_rgb_2;  //, r_rgb_3, r_rgb_4;

    // CL(assign)
    assign o_Hsync = r_Hsync_2;
    assign o_Vsync = r_Vsync_2;
    assign o_rgb   = r_rgb_2;

    // SL
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            // sync
            r_Hsync_1 <= 1;
            r_Vsync_1 <= 1;
            r_Hsync_2 <= 1;
            r_Vsync_2 <= 1;
            // r_Hsync_3 <= 1;
            // r_Vsync_3 <= 1;
            // r_Hsync_4 <= 1;
            // r_Vsync_4 <= 1;
            // rgb
            r_rgb_1   <= 0;
            r_rgb_2   <= 0;
            // r_rgb_3   <= 0;
            // r_rgb_4   <= 0;
        end else begin
            // sync
            r_Hsync_1 <= i_Hsync;
            r_Vsync_1 <= i_Vsync;
            r_Hsync_2 <= r_Hsync_1;
            r_Vsync_2 <= r_Vsync_1;
            // r_Hsync_3 <= r_Hsync_2;
            // r_Vsync_3 <= r_Vsync_2;
            // r_Hsync_4 <= r_Hsync_3;
            // r_Vsync_4 <= r_Vsync_3;
            // rgb
            r_rgb_1   <= i_rgb;
            r_rgb_2   <= r_rgb_1;
            // r_rgb_3   <= r_rgb_2;
            // r_rgb_4   <= r_rgb_3;
        end
    end
endmodule