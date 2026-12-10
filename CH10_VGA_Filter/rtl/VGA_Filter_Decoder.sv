
`timescale 1ns / 1ps

// vga_filter_decoder
module vga_filter_decoder #(
    parameter COL = 800,
    parameter ROW = 525
) (
    // clock, reset
    input  logic                       i_clk,
    input  logic                       i_rst,
    // external port
    output logic                       o_Hsync,
    output logic                       o_Vsync,
    // control signal
    output logic                       o_pclk,
    output logic [$clog2(COL) - 1 : 0] o_Xpixel,
    output logic [$clog2(ROW) - 1 : 0] o_Ypixel,
    output logic                       o_de
);
    // logic
    logic w_pclk;
    logic [$clog2(COL) - 1 : 0] w_Hcounter;
    logic [$clog2(ROW) - 1 : 0] w_Vcounter;

    // CL(assign)
    assign o_pclk = w_pclk;

    // pclk_gen instantiation
    pclk_gen U_PCLK_GEN (
        .i_clk (i_clk),
        .i_rst (i_rst),
        .o_pclk(w_pclk)
    );

    // pixel_counter instantiation
    pixel_counter U_PIXEL_COUNTER (
        .i_clk     (i_clk),
        .i_rst     (i_rst),
        .i_pclk    (w_pclk),
        .o_Hcounter(w_Hcounter),  // 10bit
        .o_Vcounter(w_Vcounter)   // 10bit
    );

    // counter_decoder instantiation
    counter_decoder U_COUNTER_DECODER (
        .i_clk     (i_clk),
        .i_rst     (i_rst),
        .i_Hcounter(w_Hcounter),  // 10bit
        .i_Vcounter(w_Vcounter),  // 10bit
        .o_Hsync   (o_Hsync),
        .o_Vsync   (o_Vsync),
        .o_de      (o_de),
        .o_Xpixel  (o_Xpixel),    // 10bit
        .o_Ypixel  (o_Ypixel)     // 10bit
    );

endmodule

// counter_decoder
module counter_decoder #(
    parameter COL = 800,
    parameter COL_VISIBLE_AREA = 640,
    parameter COL_FRONT_PORCH = 16,
    parameter COL_SYNC_PULSE = 96,
    parameter COL_BACK_PORCH = 48,
    parameter ROW = 525,
    parameter ROW_VISIBLE_AREA = 480,
    parameter ROW_FRONT_PORCH = 10,
    parameter ROW_SYNC_PULSE = 2,
    parameter ROW_BACK_PORCH = 33
) (
    // clock, reset
    input  logic                       i_clk,
    input  logic                       i_rst,
    // counter
    input  logic [$clog2(COL) - 1 : 0] i_Hcounter,  // 10bit
    input  logic [$clog2(ROW) - 1 : 0] i_Vcounter,  // 10bit
    // external port
    output logic                       o_Hsync,
    output logic                       o_Vsync,
    // control signal
    output logic                       o_de,
    output logic [$clog2(COL) - 1 : 0] o_Xpixel,    // 10bit
    output logic [$clog2(ROW) - 1 : 0] o_Ypixel     // 10bit
);
    // logic(for 1 cycle delay)
    logic w_Hsync, w_Vsync;
    logic r_Hsync, r_Vsync;

    // SL(sync 1 cycle delay)
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            r_Hsync <= 1'b1;
            r_Vsync <= 1'b1;
        end else begin
            r_Hsync <= w_Hsync;
            r_Vsync <= w_Vsync;
        end
    end


    // CL(assign)
    assign o_Xpixel = i_Hcounter;
    assign o_Ypixel = i_Vcounter;

    assign w_Hsync = !((i_Hcounter >= (COL_VISIBLE_AREA + COL_FRONT_PORCH)) && (i_Hcounter < (COL_VISIBLE_AREA + COL_FRONT_PORCH + COL_SYNC_PULSE)));
    assign w_Vsync = !((i_Vcounter >= (ROW_VISIBLE_AREA + ROW_FRONT_PORCH)) && (i_Vcounter < (ROW_VISIBLE_AREA + ROW_FRONT_PORCH + ROW_SYNC_PULSE)));

    assign o_Hsync = r_Hsync;
    assign o_Vsync = r_Vsync;


    assign o_de = (i_Hcounter < COL_VISIBLE_AREA) && (i_Vcounter < ROW_VISIBLE_AREA);
endmodule


// pixel_counter
module pixel_counter #(
    parameter COL = 800,
    parameter ROW = 525
) (
    // clock, reset
    input  logic                       i_clk,
    input  logic                       i_rst,
    // port
    input  logic                       i_pclk,
    output logic [$clog2(COL) - 1 : 0] o_Hcounter,  // 10bit
    output logic [$clog2(ROW) - 1 : 0] o_Vcounter   // 10bit
);

    // SL(for o_Hcounter)
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            o_Hcounter <= 0;
        end else begin
            if (i_pclk) begin
                if (o_Hcounter == COL - 1) begin
                    o_Hcounter <= 0;
                end else begin
                    o_Hcounter <= o_Hcounter + 1;
                end
            end
        end
    end

    // SL(for o_Vcounter)
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            o_Vcounter <= 0;
        end else begin
            if (i_pclk) begin
                if (o_Hcounter == COL - 1) begin
                    if (o_Vcounter == ROW - 1) begin
                        o_Vcounter <= 0;
                    end else begin
                        o_Vcounter <= o_Vcounter + 1;
                    end
                end
            end
        end
    end
endmodule

// pclk_gen
module pclk_gen (
    // clock, reset
    input  logic i_clk,
    input  logic i_rst,
    // port
    output logic o_pclk
);

    // logic
    logic [1:0] r_counter;

    // SL
    always_ff @(posedge i_clk or posedge i_rst) begin
        if (i_rst) begin
            r_counter <= 0;
            o_pclk <= 1'b0;
        end else begin
            if (r_counter == 2'd3) begin
                r_counter <= 0;
                o_pclk    <= 1'b1;
            end else begin
                r_counter <= r_counter + 1;
                o_pclk    <= 1'b0;
            end
        end
    end

endmodule


// `timescale 1ns / 1ps

// // vga_decoder
// module vga_filter_decoder #(
//     parameter COL = 800,
//     parameter ROW = 525
// ) (
//     // clock, reset
//     input  logic                       i_clk,
//     input  logic                       i_rst,
//     // external port
//     output logic                       o_Hsync,
//     output logic                       o_Vsync,
//     // control signal
//     output logic [$clog2(COL) - 1 : 0] o_Xpixel,
//     output logic [$clog2(ROW) - 1 : 0] o_Ypixel,
//     output logic                       o_de
// );
//     // logic
//     logic w_pclk;
//     logic [$clog2(COL) - 1 : 0] w_Hcounter;
//     logic [$clog2(ROW) - 1 : 0] w_Vcounter;

//     // pclk_gen instantiation
//     pclk_gen U_PCLK_GEN (
//         .i_clk (i_clk),
//         .i_rst (i_rst),
//         .o_pclk(w_pclk)
//     );

//     // pixel_counter instantiation
//     pixel_counter U_PIXEL_COUNTER (
//         .i_clk     (i_clk),
//         .i_rst     (i_rst),
//         .i_pclk    (w_pclk),
//         .o_Hcounter(w_Hcounter),  // 10bit
//         .o_Vcounter(w_Vcounter)   // 10bit
//     );

//     // counter_decoder instantiation
//     counter_decoder U_COUNTER_DECODER (
//         .i_Hcounter(w_Hcounter),  // 10bit
//         .i_Vcounter(w_Vcounter),  // 10bit
//         .o_Hsync   (o_Hsync),
//         .o_Vsync   (o_Vsync),
//         .o_de      (o_de),
//         .o_Xpixel  (o_Xpixel),    // 10bit
//         .o_Ypixel  (o_Ypixel)     // 10bit
//     );

// endmodule

// // counter_decoder
// module counter_decoder #(
//     parameter COL = 800,
//     parameter COL_VISIBLE_AREA = 640,
//     parameter COL_FRONT_PORCH = 16,
//     parameter COL_SYNC_PULSE = 96,
//     parameter COL_BACK_PORCH = 48,
//     parameter ROW = 525,
//     parameter ROW_VISIBLE_AREA = 480,
//     parameter ROW_FRONT_PORCH = 10,
//     parameter ROW_SYNC_PULSE = 2,
//     parameter ROW_BACK_PORCH = 33
// ) (
//     // clock, reset
//     input  logic                       i_clk,
//     input  logic                       i_rst,
//     // counter
//     input  logic [$clog2(COL) - 1 : 0] i_Hcounter,  // 10bit
//     input  logic [$clog2(ROW) - 1 : 0] i_Vcounter,  // 10bit
//     // external port
//     output logic                       o_Hsync,
//     output logic                       o_Vsync,
//     // control signal
//     output logic                       o_de,
//     output logic [$clog2(COL) - 1 : 0] o_Xpixel,    // 10bit
//     output logic [$clog2(ROW) - 1 : 0] o_Ypixel     // 10bit
// );
//     // logic(for 1 cycle delay)
//     logic w_Hsync, w_Vsync;
//     logic r_Hsync, r_Vsync;

//     // SL(sync 1 cycle delay)
//     always_ff @(posedge i_clk) begin
//         if (i_rst) begin
//             r_Hsync <= 1'b1;
//             r_Vsync <= 1'b1;
//         end else begin
//             r_Hsync <= w_Hsync;
//             r_Vsync <= w_Vsync;
//         end
//     end


//     // CL(assign)
//     assign o_Xpixel = i_Hcounter;
//     assign o_Ypixel = i_Vcounter;

//     assign w_Hsync = !((i_Hcounter >= (COL_VISIBLE_AREA + COL_FRONT_PORCH)) && (i_Hcounter < (COL_VISIBLE_AREA + COL_FRONT_PORCH + COL_SYNC_PULSE)));
//     assign w_Vsync = !((i_Vcounter >= (ROW_VISIBLE_AREA + ROW_FRONT_PORCH)) && (i_Vcounter < (ROW_VISIBLE_AREA + ROW_FRONT_PORCH + ROW_SYNC_PULSE)));

//     assign o_de = (i_Hcounter < COL_VISIBLE_AREA) && (i_Vcounter < ROW_VISIBLE_AREA);
// endmodule


// // pixel_counter
// module pixel_counter #(
//     parameter COL = 800,
//     parameter ROW = 525
// ) (
//     // clock, reset
//     input  logic                       i_clk,
//     input  logic                       i_rst,
//     // port
//     input  logic                       i_pclk,
//     output logic [$clog2(COL) - 1 : 0] o_Hcounter,  // 10bit
//     output logic [$clog2(ROW) - 1 : 0] o_Vcounter   // 10bit
// );

//     // SL(for o_Hcounter)
//     always_ff @(posedge i_clk or posedge i_rst) begin
//         if (i_rst) begin
//             o_Hcounter <= 0;
//         end else begin
//             if (i_pclk) begin
//                 if (o_Hcounter == COL - 1) begin
//                     o_Hcounter <= 0;
//                 end else begin
//                     o_Hcounter <= o_Hcounter + 1;
//                 end
//             end
//         end
//     end

//     // SL(for o_Vcounter)
//     always_ff @(posedge i_clk or posedge i_rst) begin
//         if (i_rst) begin
//             o_Vcounter <= 0;
//         end else begin
//             if (i_pclk) begin
//                 if (o_Hcounter == COL - 1) begin
//                     if (o_Vcounter == ROW - 1) begin
//                         o_Vcounter <= 0;
//                     end else begin
//                         o_Vcounter <= o_Vcounter + 1;
//                     end
//                 end
//             end
//         end
//     end
// endmodule

// // pclk_gen
// module pclk_gen (
//     // clock, reset
//     input  logic i_clk,
//     input  logic i_rst,
//     // port
//     output logic o_pclk
// );

//     // logic
//     logic [1:0] r_counter;

//     // SL
//     always_ff @(posedge i_clk or posedge i_rst) begin
//         if (i_rst) begin
//             r_counter <= 0;
//             o_pclk <= 1'b0;
//         end else begin
//             if (r_counter == 2'd3) begin
//                 r_counter <= 0;
//                 o_pclk    <= 1'b1;
//             end else begin
//                 r_counter <= r_counter + 1;
//                 o_pclk    <= 1'b0;
//             end
//         end
//     end

// endmodule
