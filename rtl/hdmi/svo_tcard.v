/*
 * Custom FPGA graphics demo for the Sipeed Tang Nano 9K.
 * This source replaces only the test-card pixel generator in Sipeed's
 * Simple Video Out (SVO) HDMI reference project.
 *
 * Original SVO project by Clifford Wolf and the Sipeed example contributors.
 * The SVO API is retained so the existing HDMI encoder and pin constraints
 * remain unchanged. The game rendering and movement logic is original here.
 *
 * Target: SVO_MODE=640x480V, SVO_BITS_PER_PIXEL=24.
 */
`timescale 1ns / 1ps
`include "svo_defines.vh"

module svo_tcard #( `SVO_DEFAULT_PARAMS ) (
    input wire clk,
    input wire resetn,
    output reg out_axis_tvalid,
    input wire out_axis_tready,
    output reg [SVO_BITS_PER_PIXEL-1:0] out_axis_tdata,
    output reg [0:0] out_axis_tuser
);
    // This graphics implementation requires the default 640 x 480 mode.
    // These are active-video coordinates, NOT VGA blanking coordinates.
    reg [9:0] x;
    reg [9:0] y;

    // Output is allowed to change only when the current pixel was
    // accepted or when there is no pixel pending.
    wire advance = !out_axis_tvalid || out_axis_tready;

    // On the clock generating the last visible pixel, advance game state
    // for the NEXT frame. The current pixel still uses the old positions.
    wire frame_tick = resetn && advance &&
        (x == 10'd639) && (y == 10'd479);

    wire [9:0] sprite_a_x;
    wire [9:0] sprite_b_x;
    wire [7:0] score;
    wire hit_pulse;

    graphics_game_state game (
        .clk(clk),
        .resetn(resetn),
        .frame_tick(frame_tick),
        .a_x(sprite_a_x),
        .b_x(sprite_b_x),
        .score(score),
        .hit_pulse(hit_pulse)
    );

    // Two solid-color sprites, both at Y=220 so they can collide.
    wire in_a =
        (x >= sprite_a_x) &&
        ({1'b0, x} < ({1'b0, sprite_a_x} + 11'd32)) &&
        (y >= 10'd220) && (y < 10'd252);

    wire in_b =
        (x >= sprite_b_x) &&
        ({1'b0, x} < ({1'b0, sprite_b_x} + 11'd24)) &&
        (y >= 10'd220) && (y < 10'd244);

    // Green bar advances eight pixels for each collision up to 15.
    wire [4:0] score_shown =
        (score > 8'd15) ? 5'd15 : {1'b0, score[3:0]};
    wire [10:0] score_end =
        11'd16 + ({6'd0, score_shown} << 3);
    wire in_score =
        (x >= 10'd16) && ({1'b0, x} < score_end) &&
        (y >= 10'd16) && (y < 10'd24);

    wire [23:0] rgb =
        in_score ? 24'h40FF70 :
        in_a     ? 24'hFF8020 :
        in_b     ? 24'h00DDED :
                   24'h000010;

    // Sipeed's SVO testcard uses {blue, green, red} byte order.
    // Keep that order when presenting our logical {R,G,B} pixels.
    wire [23:0] svo_pixel = {rgb[7:0], rgb[15:8], rgb[23:16]};

    always @(posedge clk) begin
        if (!resetn) begin
            x <= 10'd0;
            y <= 10'd0;
            out_axis_tvalid <= 1'b0;
            out_axis_tdata <= {SVO_BITS_PER_PIXEL{1'b0}};
            out_axis_tuser <= 1'b0;
        end else if (advance) begin
            out_axis_tvalid <= 1'b1;
            out_axis_tdata <= svo_pixel;
            // SVO frame marker is asserted with pixel (0,0).
            out_axis_tuser <= (x == 10'd0 && y == 10'd0);

            if (x == 10'd639) begin
                x <= 10'd0;
                if (y == 10'd479)
                    y <= 10'd0;
                else
                    y <= y + 10'd1;
            end else begin
                x <= x + 10'd1;
            end
        end
    end
endmodule

// Same frame-based motion and collision logic as the Step 5 simulation.
module graphics_game_state (
    input wire clk,
    input wire resetn,
    input wire frame_tick,
    output reg [9:0] a_x,
    output reg [9:0] b_x,
    output reg [7:0] score,
    output reg hit_pulse
);
    reg a_right, b_right, contact_latched;

    wire a_at_edge =
        (a_right && a_x >= 10'd604) ||
        (!a_right && a_x <= 10'd4);
    wire b_at_edge =
        (b_right && b_x >= 10'd613) ||
        (!b_right && b_x <= 10'd3);

    wire a_step_right = a_at_edge ? !a_right : a_right;
    wire b_step_right = b_at_edge ? !b_right : b_right;

    wire [9:0] next_a_x = a_step_right ?
        a_x + 10'd4 : a_x - 10'd4;
    wire [9:0] next_b_x = b_step_right ?
        b_x + 10'd3 : b_x - 10'd3;

    // Axis-aligned bounding-box overlap using 11-bit arithmetic.
    wire next_overlap =
        ({1'b0, next_a_x} < ({1'b0, next_b_x} + 11'd24)) &&
        ({1'b0, next_b_x} < ({1'b0, next_a_x} + 11'd32));
    // Both sprites have overlapping vertical intervals by design.

    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            a_x <= 10'd200;
            b_x <= 10'd420;
            a_right <= 1'b1;
            b_right <= 1'b0;
            contact_latched <= 1'b0;
            score <= 8'd0;
            hit_pulse <= 1'b0;
        end else begin
            hit_pulse <= 1'b0;
            if (frame_tick) begin
                a_x <= next_a_x;
                b_x <= next_b_x;
                contact_latched <= next_overlap;
                if (next_overlap && !contact_latched) begin
                    score <= score + 8'd1;
                    hit_pulse <= 1'b1;
                    a_right <= 1'b0;
                    b_right <= 1'b1;
                end else begin
                    a_right <= a_step_right;
                    b_right <= b_step_right;
                end
            end
        end
    end
endmodule
