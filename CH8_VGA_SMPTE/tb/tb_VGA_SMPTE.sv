`timescale 1ns / 1ps

// tb_vga_smpte
module tb_vga_smpte;
    // tb signals
    // clock, reset
    logic       i_clk;
    logic       i_rst;
    // port
    logic       i_sw_mode;
    logic [3:0] i_sw_red;
    logic [3:0] i_sw_green;
    logic [3:0] i_sw_blue;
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

    // scenario
    initial begin
        i_sw_mode = 1'b0;
        i_sw_red = 0;        
        i_sw_green = 0;        
        i_sw_blue = 0;
        # (10 * 100_000);
        i_sw_mode = 1'b1;
        # (10 * 100_000);
        i_sw_mode = 1'b0;
        # (10 * 100_000);
        i_sw_mode = 1'b1;
        #100;
        $finish;
    end
endmodule
