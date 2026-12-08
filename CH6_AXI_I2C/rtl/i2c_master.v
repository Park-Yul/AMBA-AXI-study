`timescale 1ns / 1ps

// i2c_master_top
module i2c_master_top #(
    parameter SYS_CLK  = 100_000_000,
    parameter SCL_FREQ = 100_000
) (
    input  wire       i_clk,
    input  wire       i_rst_n,
    // command port
    input  wire       i_cmd_start,
    input  wire       i_cmd_write,
    input  wire       i_cmd_read,
    input  wire       i_cmd_stop,
    // internal port
    input  wire [7:0] i_tx_data,
    output wire [7:0] o_rx_data,
    input  wire       i_ack_in,     // when 'read' we have to send ack
    output wire       o_ack_out,    // when 'write' we have to receive ack
    output wire       o_busy,
    output wire       o_done,
    // external i2c port
    inout  wire       io_sda,
    output wire       o_scl
);
    // wire, reg
    wire w_i_sda, w_o_sda;

    // CL(assign)
    assign w_i_sda = io_sda;
    assign io_sda  = w_o_sda ? 1'bz : 1'b0;

    // i2c_master instantiation
    i2c_master U_I2C_MASTER (
        .i_clk(i_clk),
        .i_rst_n(i_rst_n),
        // command port
        .i_cmd_start(i_cmd_start),
        .i_cmd_write(i_cmd_write),
        .i_cmd_read(i_cmd_read),
        .i_cmd_stop(i_cmd_stop),
        // internal port
        .i_tx_data(i_tx_data),
        .o_rx_data(o_rx_data),
        .i_ack_in(i_ack_in),     // when 'read' we have to send ack
        .o_ack_out(o_ack_out),    // when 'write' we have to receive ack
        .o_busy(o_busy),
        .o_done(o_done),
        // external port
        .o_sda(w_o_sda),
        .i_sda(w_i_sda),
        .o_scl(o_scl)
    );

endmodule

// i2c_master
module i2c_master #(
    parameter SYS_CLK  = 100_000_000,
    parameter SCL_FREQ = 100_000
) (
    input  wire       i_clk,
    input  wire       i_rst_n,
    // command port
    input  wire       i_cmd_start,
    input  wire       i_cmd_write,
    input  wire       i_cmd_read,
    input  wire       i_cmd_stop,
    // internal port
    input  wire [7:0] i_tx_data,
    output wire [7:0] o_rx_data,
    input  wire       i_ack_in,     // when 'read' we have to send ack
    output wire       o_ack_out,    // when 'write' we have to receive ack
    output wire       o_busy,
    output wire       o_done,
    // external i2c port
    output wire       o_sda,
    input  wire       i_sda,
    output wire       o_scl
);

    // localparam
    localparam IDLE = 3'd0;
    localparam START = 3'd1;
    localparam WAIT_CMD = 3'd2;
    localparam DATA = 3'd3;
    localparam DATA_ACK = 3'd4;
    localparam STOP = 3'd5;

    // wire, reg
    // tick
    reg r_qtr_tick;
    reg r_div_cnt;
    // FSM
    reg [2:0] r_state;
    reg r_sda, r_scl;
    reg [1:0] r_step;
    reg [7:0] r_tx_shift_reg, r_rx_shift_reg;
    reg [7:0] r_rx_data;
    reg [2:0] r_bit_cnt;
    reg       r_ack_in;
    reg       r_ack_out;
    reg       r_is_read;
    reg       r_done;

    // CL(assign)
    assign o_rx_data = r_rx_data;
    assign o_busy    = (r_state != IDLE);
    assign o_done    = r_done;
    assign o_sda     = r_sda;
    assign o_scl     = r_scl;

    // SL(tick)
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            r_qtr_tick <= 1'b0;
            r_div_cnt  <= 0;
        end else begin
            if (r_div_cnt == (SYS_CLK / SCL_FREQ / 4) - 1) begin
                r_qtr_tick <= 1'b1;
                r_div_cnt  <= 0;
            end else begin
                r_qtr_tick <= 1'b0;
                r_div_cnt  <= r_div_cnt + 1;
            end
        end
    end

    // SL(FSM)
    always @(posedge i_clk or negedge i_rst_n) begin
        if (!i_rst_n) begin
            r_state        <= IDLE;
            r_sda          <= 1'b1;  // IDLE : SCL high
            r_scl          <= 1'b1;  // IDLE : SDA high
            r_step         <= 0;
            r_tx_shift_reg <= 0;
            r_rx_shift_reg <= 0;
            r_rx_data      <= 0;
            r_bit_cnt      <= 0;
            r_ack_in       <= 1'b0;
            r_ack_out      <= 1'b0;
            r_is_read      <= 1'b0;
            r_done         <= 1'b0;
        end else begin
            r_done <= 1'b0;
            case (r_state)
                IDLE: begin
                    r_sda <= 1'b1;
                    r_scl <= 1'b1;
                    if (i_cmd_start) begin
                        r_state <= START;
                        r_step  <= 1'b0;
                    end
                end

                START: begin
                    if (r_qtr_tick) begin
                        case (r_step)
                            2'd0: begin
                                r_sda  <= 1'b1;
                                r_scl  <= 1'b1;
                                r_step <= 2'd1;
                            end
                            2'd1: begin
                                r_sda  <= 1'b0;
                                r_scl  <= 1'b1;
                                r_step <= 2'd2;
                            end
                            2'd2: begin
                                r_sda  <= 1'b0;
                                r_scl  <= 1'b0;
                                r_step <= 2'd3;
                            end
                            2'd3: begin
                                r_sda   <= 1'b0;
                                r_scl   <= 1'b0;
                                r_step  <= 2'd0;
                                r_state <= WAIT_CMD;
                                r_done  <= 1'b1;
                            end
                            default: begin
                                r_sda   <= 1'b1;
                                r_scl   <= 1'b1;
                                r_step  <= 2'd0;
                                r_state <= IDLE;
                            end
                        endcase
                    end
                end

                WAIT_CMD: begin
                    if (i_cmd_write) begin
                        r_tx_shift_reg <= i_tx_data;
                        r_bit_cnt      <= 0;
                        r_is_read      <= 1'b0;
                        r_state        <= DATA;
                    end else if (i_cmd_read) begin
                        r_rx_shift_reg <= 0;
                        r_bit_cnt      <= 0;
                        r_ack_in       <= i_ack_in;
                        r_is_read      <= 1'b1;
                        r_state        <= DATA;
                    end else if (i_cmd_stop) begin
                        r_state <= STOP;
                    end else if (i_cmd_start) begin
                        r_state <= START;
                    end
                end

                DATA: begin
                    if (r_qtr_tick) begin
                        case (r_step)
                            2'd0: begin
                                r_step <= 2'd1;
                                r_sda  <= r_is_read ? 1'b1 : r_tx_shift_reg[7];
                                r_scl  <= 1'b0;
                            end
                            2'd1: begin
                                r_step <= 2'd2;
                                r_scl  <= 1'b1;

                            end
                            2'd2: begin
                                r_step <= 2'd3;
                                r_scl  <= 1'b1;
                                if (r_is_read) begin
                                    r_rx_shift_reg <= {
                                        r_rx_shift_reg[6:0], i_sda
                                    };
                                end
                            end
                            2'd3: begin
                                r_step <= 2'd0;
                                r_scl  <= 1'b0;
                                if (!r_is_read) begin
                                    r_tx_shift_reg <= {
                                        r_tx_shift_reg[6:0], 1'b0
                                    };
                                end
                                if (r_bit_cnt == 7) begin
                                    r_state <= DATA_ACK;
                                end else begin
                                    r_bit_cnt <= r_bit_cnt + 1;
                                end
                            end
                        endcase
                    end
                end
                DATA_ACK: begin
                    if (r_qtr_tick) begin
                        case (r_step)
                            2'd0: begin
                                r_step <= 2'd1;
                                if (r_is_read) begin
                                    r_sda <= r_ack_in;
                                end else begin
                                    r_sda <= 1'b1;
                                end
                                r_scl <= 1'b0;
                            end
                            2'd1: begin
                                r_step <= 2'd2;
                                r_scl  <= 1'b1;
                            end
                            2'd2: begin
                                r_step <= 2'd3;
                                if (!r_is_read) begin
                                    r_ack_out <= i_sda;
                                end else begin
                                    r_rx_data <= r_rx_shift_reg;
                                end
                                r_scl <= 1'b1;
                            end
                            2'd3: begin
                                r_step  <= 2'd0;
                                r_done  <= 1'b0;
                                r_scl   <= 1'b0;
                                r_state <= WAIT_CMD;
                            end
                        endcase

                    end
                end
                STOP: begin
                    if (r_qtr_tick) begin
                        case (r_step)
                            2'd0: begin
                                r_sda  <= 1'b0;
                                r_scl  <= 1'b0;
                                r_step <= 2'd1;
                            end
                            2'd1: begin
                                r_sda  <= 1'b0;
                                r_scl  <= 1'b1;
                                r_step <= 2'd2;
                            end
                            2'd2: begin
                                r_sda  <= 1'b1;
                                r_scl  <= 1'b1;
                                r_step <= 2'd3;
                            end
                            2'd3: begin
                                r_sda   <= 1'b1;
                                r_scl   <= 1'b1;
                                r_step  <= 2'd0;
                                r_done  <= 1'b1;
                                r_state <= IDLE;
                            end
                            default: begin
                                r_state <= IDLE;
                            end
                        endcase
                    end
                end
            endcase
        end
    end
endmodule
