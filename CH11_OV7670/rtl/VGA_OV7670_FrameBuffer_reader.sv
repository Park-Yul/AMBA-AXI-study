`timescale 1ns / 1ps

// framebuffer_reader
module framebuffer_reader #(
    parameter COL = 800,
    parameter ROW = 525
) (
    // control signal
    input  logic                     i_de,
    input  logic [$clog2(COL) - 1:0] i_Xpixel,
    input  logic [$clog2(ROW) - 1:0] i_Ypixel,
    // ROM port
    output logic [             16:0] o_addr,
    input  logic [             15:0] i_data,
    // external port
    input  logic                     i_mode,
    output logic [             11:0] o_rgb
);
    // logic
    logic w_dispArea;

    // CL(assign)
    assign w_dispArea = i_de && (i_Xpixel < 320) && (i_Ypixel < 240);

    assign o_addr = (i_mode && i_de) ? (i_Xpixel / 2) + (320 * (i_Ypixel / 2))
                    : (!i_mode && w_dispArea) ?(i_Xpixel) + (320 * (i_Ypixel))  : 0;
    assign o_rgb =  (i_mode && i_de) ? {i_data[15:12], i_data[10:7], i_data[4:1]}
                    : (!i_mode && w_dispArea) ? {i_data[15:12], i_data[10:7], i_data[4:1]} : 0;

endmodule
