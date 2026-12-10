`timescale 1ns / 1ps

// vga_rgb_sw
module vga_rgb_sw #(
    parameter COL = 800,
    parameter ROW = 525
) (
    // sw
    input  logic [                3:0] i_sw_red,
    input  logic [                3:0] i_sw_green,
    input  logic [                3:0] i_sw_blue,
    // control signal
    input  logic                       i_de,
    input  logic [$clog2(COL) - 1 : 0] i_Xpixel,
    input  logic [$clog2(ROW) - 1 : 0] i_Ypixel,
    // port
    output logic [                3:0] o_port_red,
    output logic [                3:0] o_port_green,
    output logic [                3:0] o_port_blue
);
    // CL(assign)
    assign o_port_red   = i_de ? i_sw_red : 4'b0000;
    assign o_port_green = i_de ? i_sw_green : 4'b0000;
    assign o_port_blue  = i_de ? i_sw_blue : 4'b0000;
endmodule
