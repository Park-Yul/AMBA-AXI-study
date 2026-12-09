`timescale 1ns / 1ps

// colorbar
module colorbar #(
    parameter COL = 800,
    parameter ROW = 525
) (
    // control signal
    input  logic [$clog2(COL) - 1 : 0] i_Xpixel,
    input  logic [$clog2(ROW) - 1 : 0] i_Ypixel,
    input  logic                       i_de,
    // external port
    output logic [                3:0] o_port_red,
    output logic [                3:0] o_port_green,
    output logic [                3:0] o_port_blue
);
    // localparam
    localparam GRAY = 12'hBBB;
    localparam YELLOW = 12'hBB0;
    localparam CYAN = 12'h0BB;
    localparam GREEN = 12'h0B0;
    localparam MAGENTA = 12'hB0B;
    localparam RED = 12'hB00;
    localparam BLUE = 12'h00B;
    localparam BLACK = 12'h111;
    localparam MINUS_I = 12'h024;
    localparam WHITE = 12'hFFF;
    localparam PLUS_Q = 12'h306;
    localparam DARK_BLACK = 12'h000;
    localparam LIGHT_BLACK = 12'h222;

    // logic
    logic [ 1:0] r_row;
    logic [ 2:0] r_col_7;
    logic [ 2:0] r_col_b;
    logic [11:0] r_rgb;

    // CL(assign)
    assign {o_port_red, o_port_green, o_port_blue} = r_rgb;

    // CL(for r_row)
    always_comb begin
        if (i_Ypixel < 320) r_row = 2'd0;
        else if (i_Ypixel < 360) r_row = 2'd1;
        else r_row = 2'd2;
    end


    // CL(for r_col_7)
    always_comb begin
        if (i_Xpixel < 91) r_col_7 = 3'd0;
        else if (i_Xpixel < 183) r_col_7 = 3'd1;
        else if (i_Xpixel < 274) r_col_7 = 3'd2;
        else if (i_Xpixel < 366) r_col_7 = 3'd3;
        else if (i_Xpixel < 457) r_col_7 = 3'd4;
        else if (i_Xpixel < 549) r_col_7 = 3'd5;
        else r_col_7 = 3'd6;
    end

    // CL(for r_col_b)
    always_comb begin
        if (i_Xpixel < 114) r_col_b = 3'd0;
        else if (i_Xpixel < 229) r_col_b = 3'd1;
        else if (i_Xpixel < 343) r_col_b = 3'd2;
        else if (i_Xpixel < 457) r_col_b = 3'd3;
        else if (i_Xpixel < 488) r_col_b = 3'd4;
        else if (i_Xpixel < 518) r_col_b = 3'd5;
        else if (i_Xpixel < 549) r_col_b = 3'd6;
        else r_col_b = 3'd7;
    end

    // CL(for r_rgb)
    always_comb begin
        r_rgb = BLACK;
        if (i_de) begin
            case (r_row)
                2'd0: begin
                    case (r_col_7)
                        3'd0:    r_rgb = GRAY;
                        3'd1:    r_rgb = YELLOW;
                        3'd2:    r_rgb = CYAN;
                        3'd3:    r_rgb = GREEN;
                        3'd4:    r_rgb = MAGENTA;
                        3'd5:    r_rgb = RED;
                        default: r_rgb = BLUE;
                    endcase
                end
                2'd1: begin
                    case (r_col_7)
                        3'd0:    r_rgb = BLUE;
                        3'd1:    r_rgb = BLACK;
                        3'd2:    r_rgb = MAGENTA;
                        3'd3:    r_rgb = BLACK;
                        3'd4:    r_rgb = CYAN;
                        3'd5:    r_rgb = BLACK;
                        default: r_rgb = GRAY;
                    endcase
                end
                2'd2: begin
                    case (r_col_b)
                        3'd0:    r_rgb = MINUS_I;
                        3'd1:    r_rgb = WHITE;
                        3'd2:    r_rgb = PLUS_Q;
                        3'd3:    r_rgb = BLACK;
                        3'd4:    r_rgb = DARK_BLACK;
                        3'd5:    r_rgb = BLACK;
                        3'd6:    r_rgb = LIGHT_BLACK;
                        default: r_rgb = BLACK;
                    endcase
                end
                default: r_rgb = BLACK;
            endcase
        end
    end
endmodule
