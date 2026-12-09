`timescale 1ns / 1ps
`define SOLUTION 

// vga_smpte_top
module vga_smpte_top #(
    parameter COL = 800,
    parameter ROW = 525
) (
    // clock, reset
    input  logic       i_clk,
    input  logic       i_rst,
    // external port
    output logic       o_Hsync,
    output logic       o_Vsync,
    output logic [3:0] o_port_red,
    output logic [3:0] o_port_green,
    output logic [3:0] o_port_blue
);
    // logic
    logic w_de;
    logic [$clog2(COL) - 1 : 0] w_Xpixel;
    logic [$clog2(ROW) - 1 : 0] w_Ypixel;

    // vga_decoder instantiation
    vga_decoder U_VGA_DECODER (
        // clock, reset
        .i_clk   (i_clk),
        .i_rst   (i_rst),
        // port
        .o_Hsync (o_Hsync),
        .o_Vsync (o_Vsync),
        .o_Xpixel(w_Xpixel),
        .o_Ypixel(w_Ypixel),
        .o_de    (w_de)
    );

`ifdef SOLUTION
    // vga_rgb_sw instantiation
    colorbar U_COLORBAR (
        // control signal
        .i_de        (w_de),
        .i_Xpixel    (w_Xpixel),
        .i_Ypixel    (w_Ypixel),
        // port
        .o_port_red  (o_port_red),
        .o_port_green(o_port_green),
        .o_port_blue (o_port_blue)
    );

`else
    // vga_rgb_sw instantiation
    vga_rgb_sw U_VGA_RGB_SW (
        // control signal
        .i_de        (w_de),
        .i_Xpixel    (w_Xpixel),
        .i_Ypixel    (w_Ypixel),
        // port
        .o_port_red  (o_port_red),
        .o_port_green(o_port_green),
        .o_port_blue (o_port_blue)
    );
`endif
endmodule
