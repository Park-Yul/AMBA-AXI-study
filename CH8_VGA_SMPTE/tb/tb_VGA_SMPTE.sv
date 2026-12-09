`timescale 1ns / 1ps

// tb_vga_smpte
module tb_vga_smpte;
    // tb signals
    // clock, reset
    logic       i_clk;
    logic       i_rst;
    // external port
    logic       o_Hsync;
    logic       o_Vsync;
    logic [3:0] o_port_red;
    logic [3:0] o_port_green;
    logic [3:0] o_port_blue;

    // vga_smpte_top instantiation
    vga_smpte_top U_VGA_SMPTE_TOP (.*);

    // clock generation
    initial begin
        i_clk = 1'b0;
        forever #5 i_clk = ~i_clk;
    end

    // reset signal
    initial begin
        i_rst = 1'b1;
        repeat(5) @(posedge i_clk);
        i_rst = 1'b0;
    end

endmodule
