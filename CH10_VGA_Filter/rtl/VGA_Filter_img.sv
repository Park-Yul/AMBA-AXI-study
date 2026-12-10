`timescale 1ns / 1ps
`define UPSCALE
`define BRAM
// imgLenna
module vga_filter_img #(
    parameter COL = 800,
    parameter ROW = 525
) (
    input  logic                     i_clk,
    // control signal
    input  logic                     i_de,
    input  logic [$clog2(COL) - 1:0] i_Xpixel,
    input  logic [$clog2(ROW) - 1:0] i_Ypixel,
    // external port
    output logic [             11:0] o_rgb
);
    // logic
    logic [16:0] w_addr;
    logic [15:0] w_data;

    // rom_reader instantiation
    rom_reader U_ROM_READER (
        // control signal
        .i_de    (i_de),
        .i_Xpixel(i_Xpixel),
        .i_Ypixel(i_Ypixel),
        // ROM port
        .o_addr  (w_addr),
        .i_data  (w_data),
        // external port
        .o_rgb   (o_rgb)
    );
    // imgROM instantiation
    imgROM U_IMGROM (
        .i_clk (i_clk),
        .i_addr(w_addr),
        .o_data(w_data)
    );
endmodule


// rom_reader
module rom_reader #(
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
    output logic [             11:0] o_rgb
);


`ifdef UPSCALE
    // assign
    assign o_addr = i_de ? (i_Xpixel / 2) + (320 * (i_Ypixel / 2)) : 0;
    assign o_rgb  = i_de ? {i_data[15:12], i_data[10:7], i_data[4:1]} : 12'h0;

`else
    logic w_dispArea;
    assign w_dispArea = i_de && (i_Xpixel < 320) && (i_Ypixel < 240);
    // assign
    assign o_addr = w_dispArea ? (i_Xpixel) + (320 * (i_Ypixel)) : 0;
    assign o_rgb  = w_dispArea ? {i_data[15:12], i_data[10:7], i_data[4:1]} : 12'h0;
`endif

endmodule

// imgROM
module imgROM (
    input  logic        i_clk,
    input  logic [16:0] i_addr,
    output logic [15:0] o_data
);
    // memory
    logic [15:0] mem[0:320*240-1];

    // save imgae
    initial $readmemh("../mem/Lenna_downsized.mem", mem);

`ifdef BRAM
    // SL
    always_ff @(posedge i_clk) begin
        o_data <= mem[i_addr];
    end
`else
    // CL
    assign o_data = mem[i_addr];
`endif

endmodule
