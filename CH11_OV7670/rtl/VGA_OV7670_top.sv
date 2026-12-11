`timescale 1ns / 1ps

// vga_lenna_top
module vga_ov7670_top #(
    parameter COL = 800,
    parameter ROW = 525
) (
    // clock, reset
    input  logic       i_clk,
    input  logic       i_rst,
    // sw
    // input  logic       i_gray_sw,
    // input  logic       i_bin_sw,
    // input  logic       i_inv_sw,
    // input  logic [3:0] i_threshold_sw,
    // input  logic       i_sobel_sw,
    // input  logic [3:0] i_sobel_threshold_sw,
    input  logic       i_mode_sw,
    // external port(OV7670)
    output logic       o_clk_25,
    input  logic       i_cam_clk,
    input  logic       i_cam_href,
    input  logic       i_cam_vsync,
    input  logic [7:0] i_cam_data,
    // external port(VGA)
    output logic       o_Hsync,
    output logic       o_Vsync,
    output logic [3:0] o_port_red,
    output logic [3:0] o_port_green,
    output logic [3:0] o_port_blue
);
    // logic
    logic                       w_clk_100;
    logic [               16:0] w_raddr;
    logic [               15:0] w_rdata;
    logic                       w_de;
    logic [$clog2(COL) - 1 : 0] w_Xpixel;
    logic [$clog2(ROW) - 1 : 0] w_Ypixel;
    logic                       w_we;
    logic [               16:0] w_waddr;
    logic [               15:0] w_wdata;

    // logic(for pipeline)
    logic w_Hsync, w_Vsync;
    // logic e_Hsync, e_Vsync;
    // logic h_Hsync, h_Vsync;
    // logic s_Hsync, s_Vsync;
    logic [11:0] w_rgb, w_rgb_out;
    // logic [11:0] e_rgb, h_rgb, s_rgb;
    // CL(assign)
    assign {o_port_red, o_port_green, o_port_blue} = w_rgb_out;

    //
    clk_wiz_0 U_OV7670_CLK_GEN (
        // clock out ports
        .o_clk_out_100(w_clk_100),
        .o_clk_out_25 (o_clk_25),
        // status and control signals
        .reset        (i_rst),      // input reset
        // clock in ports
        .clk_in1      (i_clk)       // input clk_in1
    );

    // // sobel
    // vga_filter_sobel U_VGA_FILTER_SOBEL (
    //     // clock, reset
    //     .i_clk            (i_clk),
    //     .i_rst            (i_rst),
    //     // port
    //     .i_Hsync          (s_Hsync),
    //     .i_Vsync          (s_Vsync),
    //     .i_pclk           (w_pclk),
    //     .i_de             (w_de),
    //     .i_Xpixel         (w_Xpixel),
    //     .i_Ypixel         (w_Ypixel),
    //     .i_sobel_en       (i_sobel_sw),
    //     .i_sobel_threshold(i_sobel_threshold_sw),
    //     .i_rgb            (s_rgb),
    //     .o_Hsync          (o_Hsync),
    //     .o_Vsync          (o_Vsync),
    //     .o_rgb            (w_rgb_out)
    // );


    // // vga_filter_binary instantiation
    // vga_filter_binary U_VGA_FILTER_BINARY (
    //     .i_clk      (i_clk),
    //     .i_rst      (i_rst),
    //     .i_bin_en   (i_bin_sw),
    //     .i_invert   (i_inv_sw),
    //     .i_threshold(i_threshold_sw),
    //     .i_Hsync    (h_Hsync),
    //     .i_Vsync    (h_Vsync),
    //     .i_rgb      (h_rgb),
    //     .o_Hsync    (s_Hsync),
    //     .o_Vsync    (s_Vsync),
    //     .o_rgb      (s_rgb)
    // );


    // // vga_filter_gray instantiation
    // vga_filter_gray U_VGA_FILTER_GRAY (
    //     .i_clk    (i_clk),
    //     .i_rst    (i_rst),
    //     .i_gray_en(i_gray_sw),
    //     .i_Hsync  (e_Hsync),
    //     .i_Vsync  (e_Vsync),
    //     .i_rgb    (e_rgb),
    //     .o_Hsync  (h_Hsync),
    //     .o_Vsync  (h_Vsync),
    //     .o_rgb    (h_rgb)
    // );


    // pipeline instantiation
    vga_ov7670_pipeline U_OV7670_PIPELINE (
        // clock, reset
        .i_clk  (w_clk_100),
        .i_rst  (i_rst),
        // port
        .i_Hsync(w_Hsync),
        .i_Vsync(w_Vsync),
        .i_rgb  (w_rgb),
        .o_Hsync(o_Hsync),
        .o_Vsync(o_Vsync),
        .o_rgb  (w_rgb_out)
    );

    // ov7670_controller
    ov7670_controller U_OV7670_CONTROLLER (
        .i_pclk     (i_cam_clk),
        .i_rst      (i_rst),
        .i_cam_href (i_cam_href),
        .i_cam_vsync(i_cam_vsync),
        .i_cam_data (i_cam_data),
        .o_we       (w_we),
        .o_waddr    (w_waddr),
        .o_wdata    (w_wdata)
    );

    // framebuffer
    framebuffer U_FRAMEBUFFER (
        // write side
        .i_wclk (i_cam_clk),
        .i_we   (w_we),
        .i_waddr(w_waddr),
        .i_wdata(w_wdata),
        // read side
        .i_rclk (w_clk_100),
        .i_re   (1'b1),
        .i_raddr(w_raddr),
        .o_rdata(w_rdata)
    );

    //  framebuffer_reader
    framebuffer_reader U_FRAMEBUFFER_READER (
        .i_de    (w_de),
        .i_Xpixel(w_Xpixel),
        .i_Ypixel(w_Ypixel),
        .o_addr  (w_raddr),
        .i_data  (w_rdata),
        .i_mode  (i_mode_sw),
        .o_rgb   (w_rgb)
    );


    // vga_decoder instantiation
    vga_ov7670_decoder U_VGA_OV7670_DECODER (
        // clock, reset
        .i_clk   (w_clk_100),
        .i_rst   (i_rst),
        // port
        .o_Hsync (w_Hsync),
        .o_Vsync (w_Vsync),
        .o_pclk  (),           // NC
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
