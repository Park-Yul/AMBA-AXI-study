`timescale 1ns / 1ps

// vga_filter_sobel
module vga_filter_sobel #(
    parameter COL = 800,
    parameter ROW = 525
) (
    // clock, reset
    input  logic                     i_clk,
    input  logic                     i_rst,
    // port
    input  logic                     i_Hsync,
    input  logic                     i_Vsync,
    input  logic                     i_pclk,
    input  logic                     i_de,
    input  logic [$clog2(COL) - 1:0] i_Xpixel,
    input  logic [$clog2(ROW) - 1:0] i_Ypixel,
    input  logic                     i_sobel_en,
    input  logic [              3:0] i_sobel_threshold,
    input  logic [             11:0] i_rgb,
    output logic                     o_Hsync,
    output logic                     o_Vsync,
    output logic [             11:0] o_rgb
);
    // logic
    logic [3:0] w_gray;

    //-------------------
    // linebuffer 2line
    //-------------------
    logic [3:0] r_line1[0:639];
    logic [3:0] r_line2[0:639];

    // CL(assign)
    assign w_gray = i_rgb[11:8];

    // SL
    always_ff @(posedge i_clk) begin
        if (i_pclk && i_de) begin
            r_line1[i_Xpixel] <= w_gray;
            r_line2[i_Xpixel] <= r_line1[i_Xpixel];
        end
    end


    //-------------------
    // 3x3 window
    // pixel value
    //-------------------
    logic [3:0] r_p00, r_p01, r_p02;
    logic [3:0] r_p10, r_p11, r_p12;
    logic [3:0] r_p20, r_p21, r_p22;
    logic r_win_valid;

    // SL
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            {r_p00, r_p01, r_p02, r_p10, r_p11, r_p12, r_p20, r_p21, r_p22} <= 0;
            r_win_valid <= 1'b0;
        end else begin
            if (i_pclk && i_de) begin
                r_p00 <= r_p01;
                r_p01 <= r_p02;
                r_p02 <= r_line2[i_Xpixel];
                r_p10 <= r_p11;
                r_p11 <= r_p12;
                r_p12 <= r_line1[i_Xpixel];
                r_p20 <= r_p21;
                r_p21 <= r_p22;
                r_p22 <= w_gray;
                r_win_valid <= (i_Xpixel >= 2) && (i_Ypixel >= 2);
            end
        end
    end


    //-------------------
    // sobel filter operation
    //-------------------
    logic signed [7:0] w_gx, w_gy;
    logic [6:0] w_abs_gx, w_abs_gy;
    logic [7:0] w_mag;
    logic w_is_edge;

    // CL(assign)
    assign w_gx = (r_p02 + 2 * r_p12 + r_p22) - (r_p00 + 2 * r_p10 + r_p20);
    assign w_gy = (r_p20 + 2 * r_p21 + r_p22) - (r_p00 + 2 * r_p01 + r_p02);
    assign w_abs_gx = (w_gx < 0) ? -w_gx : w_gx;
    assign w_abs_gy = (w_gy < 0) ? -w_gy : w_gy;
    assign w_mag = w_abs_gx + w_abs_gy;
    assign w_is_edge = r_win_valid && (w_mag > i_sobel_threshold);

    //-------------------
    // sobel filter operation
    //-------------------
    logic r_Hsync_d1, r_Vsync_d1, r_de_d1;
    logic r_rgb_d1;

    // SL
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            r_Hsync_d1 <= 1'b1;
            r_Vsync_d1 <= 1'b1;
            o_Hsync <= 1'b1;
            o_Vsync <= 1'b1;
            r_de_d1 <= 1'b0;
            r_rgb_d1 <= 0;
            o_rgb <= 0;
        end else begin
            // 1 pixel delay
            r_Hsync_d1 <= i_Hsync;
            r_Vsync_d1 <= i_Vsync;
            r_de_d1 <= i_de;
            r_rgb_d1 <= i_rgb;
            // 2 pixel delay
            o_Hsync <= r_Hsync_d1;
            o_Vsync <= r_Vsync_d1;
            if (i_sobel_en) o_rgb <= (r_de_d1 && w_is_edge) ? 12'hFFF : 12'h000;
            else o_rgb <= i_rgb;
        end
    end
endmodule
