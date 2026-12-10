`timescale 1ns / 1ps

// vga_filter_binary
module vga_filter_binary (
    input  logic        i_clk,
    input  logic        i_rst,
    input  logic        i_bin_en,
    input  logic        i_invert,
    input  logic [ 3:0] i_threshold,
    input  logic        i_Hsync,
    input  logic        i_Vsync,
    input  logic [11:0] i_rgb,
    output logic        o_Hsync,
    output logic        o_Vsync,
    output logic [11:0] o_rgb
);
    // logic
    logic [ 3:0] w_gray;
    logic        w_over;
    logic [11:0] w_bin_rgb;

    // CL(assign)
    assign w_gray = i_rgb[11:8];
    assign w_over = (w_gray >= i_threshold) ^ i_invert;
    assign w_bin_rgb = w_over ? 12'hFFF : 12'h000;

    // SL
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            o_Hsync <= 1'b1;
            o_Vsync <= 1'b1;
            o_rgb   <= 0;
        end else begin
            o_Hsync <= i_Hsync;
            o_Vsync <= i_Vsync;
            o_rgb   <= i_bin_en ? w_bin_rgb : i_rgb;
        end
    end
endmodule
