`timescale 1ns / 1ps

module watch_datapath #(
    parameter MSEC_WIDTH = 7,
    parameter SEC_WIDTH  = 6,
    parameter MIN_WIDTH  = 6,
    parameter HOUR_WIDTH = 5
) (
    input                   clk,
    input                   reset,
    input                   set_mode,
    input  [           2:0] select_digit,
    input                   up,
    input                   down,
    output [MSEC_WIDTH-1:0] msec,
    output [ SEC_WIDTH-1:0] sec,
    output [ MIN_WIDTH-1:0] min,
    output [HOUR_WIDTH-1:0] hour
);

    wire w_tick_100hz;

    reg [MSEC_WIDTH-1:0] msec_reg;
    reg [SEC_WIDTH-1:0] sec_reg;
    reg [MIN_WIDTH-1:0] min_reg;
    reg [HOUR_WIDTH-1:0] hour_reg;

    assign msec = msec_reg;
    assign sec  = sec_reg;
    assign min  = min_reg;
    assign hour = hour_reg;

    tick_gen_100Hz U_WATCH_TICK_GEN_100HZ (
        .clk   (clk),
        .reset (reset),
        .o_tick(w_tick_100hz)
    );

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            msec_reg <= 0;
            sec_reg  <= 0;
            min_reg  <= 0;
            hour_reg <= 0;
        end else if (up) begin
            case (select_digit)

                3'b000: begin
                    if ((msec_reg % 10) == 9) msec_reg <= msec_reg - 9;
                    else msec_reg <= msec_reg + 1;
                end

                3'b001: begin
                    if (msec_reg >= 90) msec_reg <= msec_reg - 90;
                    else msec_reg <= msec_reg + 10;
                end

                3'b010: begin
                    if ((sec_reg % 10) == 9) sec_reg <= sec_reg - 9;
                    else sec_reg <= sec_reg + 1;
                end

                3'b011: begin
                    if (sec_reg >= 50) sec_reg <= sec_reg - 50;
                    else sec_reg <= sec_reg + 10;
                end

                3'b100: begin
                    if ((min_reg % 10) == 9) min_reg <= min_reg - 9;
                    else min_reg <= min_reg + 1;
                end

                3'b101: begin
                    if (min_reg >= 50) min_reg <= min_reg - 50;
                    else min_reg <= min_reg + 10;
                end

                3'b110: begin
                    if (hour_reg >= 20) begin
                        if (hour_reg == 23) hour_reg <= 20;
                        else hour_reg <= hour_reg + 1;
                    end else begin
                        if ((hour_reg % 10) == 9) hour_reg <= hour_reg - 9;
                        else hour_reg <= hour_reg + 1;
                    end
                end

                3'b111: begin
                    if (hour_reg < 10) begin
                        hour_reg <= hour_reg + 10;
                    end else if (hour_reg < 20) begin
                        if ((hour_reg % 10) <= 3) hour_reg <= hour_reg + 10;
                        else hour_reg <= 20;
                    end else begin
                        hour_reg <= hour_reg % 10;
                    end
                end

                default: begin
                end

            endcase
        end else if (down) begin
            case (select_digit)

                3'b000: begin
                    if ((msec_reg % 10) == 0) msec_reg <= msec_reg + 9;
                    else msec_reg <= msec_reg - 1;
                end

                3'b001: begin
                    if (msec_reg < 10) msec_reg <= msec_reg + 90;
                    else msec_reg <= msec_reg - 10;
                end

                3'b010: begin
                    if ((sec_reg % 10) == 0) sec_reg <= sec_reg + 9;
                    else sec_reg <= sec_reg - 1;
                end

                3'b011: begin
                    if (sec_reg < 10) sec_reg <= sec_reg + 50;
                    else sec_reg <= sec_reg - 10;
                end

                3'b100: begin
                    if ((min_reg % 10) == 0) min_reg <= min_reg + 9;
                    else min_reg <= min_reg - 1;
                end

                3'b101: begin
                    if (min_reg < 10) min_reg <= min_reg + 50;
                    else min_reg <= min_reg - 10;
                end

                3'b110: begin
                    if (hour_reg >= 20) begin
                        if (hour_reg == 20) hour_reg <= 23;
                        else hour_reg <= hour_reg - 1;
                    end else begin
                        if ((hour_reg % 10) == 0) hour_reg <= hour_reg + 9;
                        else hour_reg <= hour_reg - 1;
                    end
                end

                3'b111: begin
                    if (hour_reg < 10) begin
                        if ((hour_reg % 10) <= 3) hour_reg <= hour_reg + 20;
                        else hour_reg <= 20;
                    end else begin
                        hour_reg <= hour_reg - 10;
                    end
                end

                default: begin
                end

            endcase
        end else if (w_tick_100hz && !set_mode) begin
            if (msec_reg == 99) begin
                msec_reg <= 0;

                if (sec_reg == 59) begin
                    sec_reg <= 0;

                    if (min_reg == 59) begin
                        min_reg <= 0;

                        if (hour_reg == 23) hour_reg <= 0;
                        else hour_reg <= hour_reg + 1;
                    end else begin
                        min_reg <= min_reg + 1;
                    end
                end else begin
                    sec_reg <= sec_reg + 1;
                end
            end else begin
                msec_reg <= msec_reg + 1;
            end
        end
    end

endmodule
