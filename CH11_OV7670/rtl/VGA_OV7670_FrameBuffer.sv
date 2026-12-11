`timescale 1ns / 1ps

// framebuffer
module framebuffer (
    // write side
    input  logic        i_wclk,
    input  logic        i_we,
    input  logic [16:0] i_waddr,
    input  logic [15:0] i_wdata,
    // read side
    input  logic        i_rclk,
    input  logic        i_re,
    input  logic [16:0] i_raddr,
    output logic [15:0] o_rdata
);
    // logic
    logic [15:0] mem[0:320*240 - 1];

    // CL

    // SL(write)
    always_ff @(posedge i_wclk) begin
        if (i_we) begin
            mem[i_waddr] <= i_wdata;
        end
    end

    // SL(read)
    always_ff @(posedge i_rclk) begin
        if (i_re) begin
            o_rdata <= mem[i_raddr];
        end
    end

endmodule
