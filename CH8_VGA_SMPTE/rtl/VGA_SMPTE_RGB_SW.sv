`timescale 1ns / 1ps

// vga_rgb_sw
module vga_rgb_sw #(
    parameter COL = 800,
    parameter ROW = 525
) (
    // sw
    // input  logic                       i_sw,
    // control signal
    input  logic                       i_de,
    input  logic [$clog2(COL) - 1 : 0] i_Xpixel,
    input  logic [$clog2(ROW) - 1 : 0] i_Ypixel,
    // external port
    output logic [                3:0] o_port_red,
    output logic [                3:0] o_port_green,
    output logic [                3:0] o_port_blue
);
    typedef enum logic [11:0] {
        GRAY        = 12'hBBB,
        YELLOW      = 12'hBB0,
        CYAN        = 12'h0BB,
        GREEN       = 12'h0B0,
        MAGENTA     = 12'hB0B,
        RED         = 12'hB00,
        BLUE        = 12'h00B,
        BLACK       = 12'h111,
        MINUS_I     = 12'h024,
        WHITE       = 12'hFFF,
        PLUS_Q      = 12'h306,
        DARK_BLACK  = 12'h000,
        LIGHT_BLACK = 12'h222
    } color_e;

    color_e r_color;

    // CL(for r_color)
    always_comb begin
        r_color = DARK_BLACK;
        if((i_Xpixel >= 0) && (i_Xpixel < 91) && (i_Ypixel >= 0) && (i_Ypixel < 320)) begin
            r_color = GRAY;
        end
        else if((i_Xpixel >= 91) && (i_Xpixel < 183) && (i_Ypixel >= 0) && (i_Ypixel < 320)) begin
            r_color = YELLOW;
        end
        else if((i_Xpixel >= 183) && (i_Xpixel < 274) && (i_Ypixel >= 0) && (i_Ypixel < 320)) begin
            r_color = CYAN;
        end
        else if((i_Xpixel >= 274) && (i_Xpixel < 366) && (i_Ypixel >= 0) && (i_Ypixel < 320)) begin
            r_color = GREEN;
        end
        else if((i_Xpixel >= 366) && (i_Xpixel < 457) && (i_Ypixel >= 0) && (i_Ypixel < 320)) begin
            r_color = MAGENTA;
        end
        else if((i_Xpixel >= 457) && (i_Xpixel < 549) && (i_Ypixel >= 0) && (i_Ypixel < 320)) begin
            r_color = RED;
        end
        else if((i_Xpixel >= 549) && (i_Xpixel < 640) && (i_Ypixel >= 0) && (i_Ypixel < 320)) begin
            r_color = BLUE;
        end
        else if((i_Xpixel >= 0) && (i_Xpixel < 91) && (i_Ypixel >= 320) && (i_Ypixel < 360)) begin
            r_color = BLUE;
        end
        else if((i_Xpixel >= 91) && (i_Xpixel < 183) && (i_Ypixel >= 320) && (i_Ypixel < 360)) begin
            r_color = BLACK;
        end
        else if((i_Xpixel >= 183) && (i_Xpixel < 274) && (i_Ypixel >= 320) && (i_Ypixel < 360)) begin
            r_color = MAGENTA;
        end
        else if((i_Xpixel >= 274) && (i_Xpixel < 366) && (i_Ypixel >= 320) && (i_Ypixel < 360)) begin
            r_color = BLACK;
        end
        else if((i_Xpixel >= 366) && (i_Xpixel < 457) && (i_Ypixel >= 320) && (i_Ypixel < 360)) begin
            r_color = CYAN;
        end
        else if((i_Xpixel >= 457) && (i_Xpixel < 549) && (i_Ypixel >= 320) && (i_Ypixel < 360)) begin
            r_color = BLACK;
        end
        else if((i_Xpixel >= 549) && (i_Xpixel < 640) && (i_Ypixel >= 320) && (i_Ypixel < 360)) begin
            r_color = GRAY;
        end
        else if((i_Xpixel >= 0) && (i_Xpixel < 114) && (i_Ypixel >= 360) && (i_Ypixel < 480)) begin
            r_color = MINUS_I;
        end
        else if((i_Xpixel >= 114) && (i_Xpixel < 229) && (i_Ypixel >= 360) && (i_Ypixel < 480)) begin
            r_color = WHITE;
        end
        else if((i_Xpixel >= 229) && (i_Xpixel < 343) && (i_Ypixel >= 360) && (i_Ypixel < 480)) begin
            r_color = PLUS_Q;
        end
        else if((i_Xpixel >= 343) && (i_Xpixel < 457) && (i_Ypixel >= 360) && (i_Ypixel < 480)) begin
            r_color = BLACK;
        end
        else if((i_Xpixel >= 457) && (i_Xpixel < 488) && (i_Ypixel >= 360) && (i_Ypixel < 480)) begin
            r_color = DARK_BLACK;
        end
        else if((i_Xpixel >= 488) && (i_Xpixel < 518) && (i_Ypixel >= 360) && (i_Ypixel < 480)) begin
            r_color = BLACK;
        end
        else if((i_Xpixel >= 518) && (i_Xpixel < 549) && (i_Ypixel >= 360) && (i_Ypixel < 480)) begin
            r_color = LIGHT_BLACK;
        end
        else if((i_Xpixel >= 549) && (i_Xpixel < 640) && (i_Ypixel >= 360) && (i_Ypixel < 480)) begin
            r_color = BLACK;
        end
    end

    // CL(for o_port_XXX)
    always_comb begin
        {o_port_red, o_port_green, o_port_blue} = 12'h000;
        if (i_de) begin
            case (r_color)
                GRAY:        {o_port_red, o_port_green, o_port_blue} = 12'hBBB;
                YELLOW:      {o_port_red, o_port_green, o_port_blue} = 12'hBB0;
                CYAN:        {o_port_red, o_port_green, o_port_blue} = 12'h0BB;
                GREEN:       {o_port_red, o_port_green, o_port_blue} = 12'h0B0;
                MAGENTA:     {o_port_red, o_port_green, o_port_blue} = 12'hB0B;
                RED:         {o_port_red, o_port_green, o_port_blue} = 12'hB00;
                BLUE:        {o_port_red, o_port_green, o_port_blue} = 12'h00B;
                BLACK:       {o_port_red, o_port_green, o_port_blue} = 12'h111;
                MINUS_I:     {o_port_red, o_port_green, o_port_blue} = 12'h024;
                WHITE:       {o_port_red, o_port_green, o_port_blue} = 12'hFFF;
                PLUS_Q:      {o_port_red, o_port_green, o_port_blue} = 12'h306;
                DARK_BLACK:  {o_port_red, o_port_green, o_port_blue} = 12'h000;
                LIGHT_BLACK: {o_port_red, o_port_green, o_port_blue} = 12'h222;
            endcase
        end
    end



    // assign o_port_red   = i_de ? i_sw_red : 4'b0000;
    // assign o_port_green = i_de ? i_sw_green : 4'b0000;
    // assign o_port_blue  = i_de ? i_sw_blue : 4'b0000;
endmodule
