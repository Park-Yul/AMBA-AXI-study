`timescale 1ns / 1ps

// tb_i2c_master_top
module tb_i2c_master_top;

    // tb_i2c_master_top instantiation
    reg        i_clk;
    reg        i_rst_n;
    // command port
    reg        i_cmd_start;
    reg        i_cmd_write;
    reg        i_cmd_read;
    reg        i_cmd_stop;
    // internal port
    reg  [7:0] i_tx_data;
    wire [7:0] o_rx_data;
    reg        i_ack_in;  // when 'read' we have to send ack
    wire       o_ack_out;  // when 'write' we have to receive ack
    wire       o_busy;
    wire       o_done;
    // external i2c port
    wire       io_sda;
    wire       o_scl;

    // localparmam
    localparam SLA = 8'h11;
    localparam READ = 1'b1;
    localparam WRITE = 1'b0;

    i2c_master_top U_I2C_MASTER_TOP (
        .i_clk      (i_clk),
        .i_rst_n    (i_rst_n),
        // command port
        .i_cmd_start(i_cmd_start),
        .i_cmd_write(i_cmd_write),
        .i_cmd_read (i_cmd_read),
        .i_cmd_stop (i_cmd_stop),
        // internal port
        .i_tx_data  (i_tx_data),
        .o_rx_data  (o_rx_data),
        .i_ack_in   (i_ack_in),     // when 'read' we have to send ack
        .o_ack_out  (o_ack_out),    // when 'write' we have to receive ack
        .o_busy     (o_busy),
        .o_done     (o_done),
        // external port
        .io_sda     (io_sda),
        .o_scl      (o_scl)
    );

    // clock generation
    initial begin
        i_clk = 1'b0;
        forever #5 i_clk = ~i_clk;
    end

    // pullup
    pullup (io_sda);
    pullup (o_scl);


    // task
    task i2c_start;
        begin
            i_cmd_start = 1'b1;
            i_cmd_write = 1'b0;
            i_cmd_read  = 1'b0;
            i_cmd_stop  = 1'b0;
            @(posedge i_clk);
            wait (o_done);
            i_cmd_start = 1'b0;
            i_cmd_write = 1'b0;
            i_cmd_read  = 1'b0;
            i_cmd_stop  = 1'b0;
        end
    endtask

    task i2c_write(input reg [7:0] data);
        begin
            i_tx_data   = data;
            i_cmd_start = 1'b0;
            i_cmd_write = 1'b1;
            i_cmd_read  = 1'b0;
            i_cmd_stop  = 1'b0;
            wait (o_done);
            @(posedge i_clk);
            i_cmd_start = 1'b0;
            i_cmd_write = 1'b0;
            i_cmd_read  = 1'b0;
            i_cmd_stop  = 1'b0;
        end
    endtask

    task i2c_addr_write(input reg [7:0] data);
        begin

        end
    endtask


    task i2c_addr_read(input reg [7:0] data);
        begin

        end
    endtask

    task i2c_stop(input reg [7:0] data);
        begin
            i_cmd_start = 1'b0;
            i_cmd_write = 1'b0;
            i_cmd_read  = 1'b0;
            i_cmd_stop  = 1'b1;
            wait (o_done);
            @(posedge i_clk);
            i_cmd_start = 1'b0;
            i_cmd_write = 1'b0;
            i_cmd_read  = 1'b0;
            i_cmd_stop  = 1'b0;
        end
    endtask

    // scenario
    initial begin
        i_rst_n = 1'b0;
        repeat (5) @(posedge i_clk);
        i_rst_n = 1'b1;
        @(posedge i_clk);

        // start signal

        // SLA write
        i_tx_data   = (SLA << 1 | WRITE);
        i_cmd_start = 1'b0;
        i_cmd_write = 1'b1;
        i_cmd_read  = 1'b0;
        i_cmd_stop  = 1'b0;
        wait (o_done);
        @(posedge i_clk);

        // Send Write data

        // Stop Signal
        i_cmd_start = 1'b0;
        i_cmd_write = 1'b0;
        i_cmd_read  = 1'b0;
        i_cmd_stop  = 1'b1;
        wait (o_done);
        @(posedge i_clk);
        i_cmd_start = 1'b0;
        i_cmd_write = 1'b0;
        i_cmd_read  = 1'b0;
        i_cmd_stop  = 1'b0;
        @(posedge i_clk);

        #100;
        $finish;
    end
endmodule
