`timescale 1ns / 1ps

// gray_filter
module vga_filter_gray (
    input  logic        i_clk,
    input  logic        i_rst,
    input  logic        i_gray_en,
    input  logic        i_Hsync,
    input  logic        i_Vsync,
    input  logic [11:0] i_rgb,
    output logic        o_Hsync,
    output logic        o_Vsync,
    output logic [11:0] o_rgb
);
    // logic
    logic [11:0] w_filterd;

    // CL(assign)
    assign w_filterd = 77 * i_rgb[11:8] + 150 * i_rgb[7:4] + 29 * i_rgb[3:0];

    // SL
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            o_Hsync <= 1'b1;
            o_Vsync <= 1'b1;
            o_rgb   <= 0;
        end else begin
            o_Hsync <= i_Hsync;
            o_Vsync <= i_Vsync;
            o_rgb <= i_gray_en ? {w_filterd[11:8],w_filterd[11:8],w_filterd[11:8]} : i_rgb;
        end
    end
endmodule
