`timescale 1ns / 1ps

// ov7670_controller
module ov7670_controller #(
    parameter PIXEL_COL = 320,
    parameter PIXEL_ROW = 240
) (
    input  logic        i_pclk,
    input  logic        i_rst,
    input  logic        i_cam_href,
    input  logic        i_cam_vsync,
    input  logic [ 7:0] i_cam_data,
    output logic        o_we,
    output logic [16:0] o_waddr,
    output logic [15:0] o_wdata
);
    // localparameter
    localparam PIXEL = PIXEL_COL * PIXEL_ROW;

    // logic
    logic [15:0] r_pixel_data;
    logic r_flag;
    logic r_step;
    logic [$clog2(PIXEL) - 1:0] r_pixel_cnt;

    // CL(assign)
    assign o_wdata = r_pixel_data;

    // SL
    always_ff @(posedge i_pclk or posedge i_rst) begin
        if (i_rst) begin
            r_pixel_data <= 0;
            r_flag       <= 1'b0;
            r_step       <= 1'b0;
            o_we         <= 1'b0;
            o_waddr      <= 0;
        end else begin
            if (i_cam_vsync) begin
                r_pixel_data <= 0;
                r_flag       <= 1'b0;
                r_step       <= 1'b0;
                o_we         <= 1'b0;
                o_waddr      <= 0;
            end else if (i_cam_href) begin
                case (r_step)
                    1'b0: begin
                        r_pixel_data[15:8] <= i_cam_data;
                        r_step             <= ~r_step;
                        o_we               <= 1'b0;
                        if (r_flag) begin
                            r_flag <= 1'b0;
                        end else begin
                            o_waddr <= o_waddr + 1;
                        end
                    end
                    1'b1: begin
                        r_pixel_data[7:0] <= i_cam_data;
                        r_step            <= ~r_step;
                        o_we              <= 1'b1;
                    end
                endcase
            end
            else o_we <= 1'b0;
        end
    end

endmodule
