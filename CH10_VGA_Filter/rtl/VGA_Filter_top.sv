`timescale 1ns / 1ps

// vga_lenna_top
module vga_lenna_top #(
    parameter COL = 800,
    parameter ROW = 525
) (
    // clock, reset
    input  logic       i_clk,
    input  logic       i_rst,
    // sw
    // input  logic       i_sw_mode,
    // input  logic [3:0] i_sw_red,
    // input  logic [3:0] i_sw_green,
    // input  logic [3:0] i_sw_blue,
    input  logic       i_gray_sw,
    input  logic       i_bin_sw,
    input  logic       i_inv_sw,
    input  logic [3:0] i_threshold_sw,
    input  logic       i_sobel_sw,
    input  logic [3:0] i_sobel_threshold_sw,
    // external port
    output logic       o_Hsync,
    output logic       o_Vsync,
    output logic [3:0] o_port_red,
    output logic [3:0] o_port_green,
    output logic [3:0] o_port_blue
);
    // logic
    logic w_pclk;
    logic w_de;
    logic [$clog2(COL) - 1 : 0] w_Xpixel;
    logic [$clog2(ROW) - 1 : 0] w_Ypixel;
    // logic [3:0] w_manu_red, w_manu_green, w_manu_blue;
    // logic [3:0] w_auto_red, w_auto_green, w_auto_blue;

    // logic(for pipeline)
    logic w_Hsync, w_Vsync;
    logic e_Hsync, e_Vsync;
    logic h_Hsync, h_Vsync;
    logic s_Hsync, s_Vsync;
    logic [11:0] w_rgb, e_rgb, h_rgb, s_rgb, w_rgb_out;

    // CL(assign)
    // assign w_rgb = i_sw_mode ? {w_auto_red, w_auto_green, w_auto_blue} : {w_manu_red, w_manu_green, w_manu_blue};
    assign {o_port_red, o_port_green, o_port_blue} = w_rgb_out;

    // 
    vga_filter_sobel U_VGA_FILTER_SOBEL (
        // clock, reset
        .i_clk            (i_clk),
        .i_rst            (i_rst),
        // port
        .i_Hsync          (s_Hsync),
        .i_Vsync          (s_Vsync),
        .i_pclk           (w_pclk),
        .i_de             (w_de),
        .i_Xpixel         (w_Xpixel),
        .i_Ypixel         (w_Ypixel),
        .i_sobel_en       (i_sobel_sw),
        .i_sobel_threshold(i_sobel_threshold_sw),
        .i_rgb            (s_rgb),
        .o_Hsync          (o_Hsync),
        .o_Vsync          (o_Vsync),
        .o_rgb            (w_rgb_out)
    );


    // vga_filter_binary instantiation
    vga_filter_binary U_VGA_FILTER_BINARY (
        .i_clk      (i_clk),
        .i_rst      (i_rst),
        .i_bin_en   (i_bin_sw),
        .i_invert   (i_inv_sw),
        .i_threshold(i_threshold_sw),
        .i_Hsync    (h_Hsync),
        .i_Vsync    (h_Vsync),
        .i_rgb      (h_rgb),
        .o_Hsync    (s_Hsync),
        .o_Vsync    (s_Vsync),
        .o_rgb      (s_rgb)
    );


    // vga_filter_gray instantiation
    vga_filter_gray U_VGA_FILTER_GRAY (
        .i_clk    (i_clk),
        .i_rst    (i_rst),
        .i_gray_en(i_gray_sw),
        .i_Hsync  (e_Hsync),
        .i_Vsync  (e_Vsync),
        .i_rgb    (e_rgb),
        .o_Hsync  (h_Hsync),
        .o_Vsync  (h_Vsync),
        .o_rgb    (h_rgb)
    );


    // pipeline instantiation
    vga_filter_pipeline U_PIPELINE (
        // clock, reset
        .i_clk  (i_clk),
        .i_rst  (i_rst),
        // port
        .i_Hsync(w_Hsync),
        .i_Vsync(w_Vsync),
        .i_rgb  (w_rgb),
        .o_Hsync(e_Hsync),
        .o_Vsync(e_Vsync),
        .o_rgb  (e_rgb)
    );

    // imgLenna instantiation
    vga_filter_img U_VGA_FILTER_IMG (
        .i_clk   (i_clk),
        // control signal
        .i_de    (w_de),
        .i_Xpixel(w_Xpixel),
        .i_Ypixel(w_Ypixel),
        // external port
        .o_rgb   (w_rgb)
    );


    // vga_decoder instantiation
    vga_filter_decoder U_VGA_FILTER_DECODER (
        // clock, reset
        .i_clk   (i_clk),
        .i_rst   (i_rst),
        // port
        .o_Hsync (w_Hsync),
        .o_Vsync (w_Vsync),
        .o_pclk  (w_pclk),
        .o_Xpixel(w_Xpixel),
        .o_Ypixel(w_Ypixel),
        .o_de    (w_de)
    );

    //     // vga_rgb_sw instantiation
    //     vga_rgb_sw U_VGA_RGB_SW (
    //         // sw
    //         .i_sw_red    (i_sw_red),
    //         .i_sw_green  (i_sw_green),
    //         .i_sw_blue   (i_sw_blue),
    //         // control signal
    //         .i_de        (w_de),
    //         .i_Xpixel    (w_Xpixel),
    //         .i_Ypixel    (w_Ypixel),
    //         // port
    //         .o_port_red  (w_manu_red),
    //         .o_port_green(w_manu_green),
    //         .o_port_blue (w_manu_blue)
    //     );

    // `ifdef SOLUTION
    //     // coloarbar instantiation
    //     colorbar U_COLORBAR (
    //         // control signal
    //         .i_de        (w_de),
    //         .i_Xpixel    (w_Xpixel),
    //         .i_Ypixel    (w_Ypixel),
    //         // port
    //         .o_port_red  (w_auto_red),
    //         .o_port_green(w_auto_green),
    //         .o_port_blue (w_auto_blue)
    //     );
    // `else
    //     // vga_smpte_rgb instantiation
    //     vga_smpte_rgb U_VGA_RGB_SW (
    //         // control signal
    //         .i_de        (w_de),
    //         .i_Xpixel    (w_Xpixel),
    //         .i_Ypixel    (w_Ypixel),
    //         // port
    //         .o_port_red  (o_port_red),
    //         .o_port_green(o_port_green),
    //         .o_port_blue (o_port_blue)
    //     );
    // `endif
endmodule
