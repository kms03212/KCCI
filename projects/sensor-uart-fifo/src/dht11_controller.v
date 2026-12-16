`timescale 1ns / 1ps
module dht11_controller (
    input clk,
    input reset,
    input start,
    output [15:0] humidity,
    output [15:0] temperature,
    output reg done,
    output valid,
    inout dht11_io
);

    localparam [2:0] IDLE = 0, START = 1, WAIT = 2, SYNC_L = 3,SYNC_H = 4, DATA_L = 5, DATA_H = 6, STOP = 7;
    reg [2:0] c_state, n_state;
    //reg tick_us;

    reg [$clog2(19_000)-1:0] tick_count_reg, tick_count_next;
    reg io_control;
    reg dht11_io_reg, dht11_io_next;
    reg [5:0] data_count_reg, data_count_next;  // 
    reg [39:0] data_reg, data_next;  // 40bit count
    reg run_stop, clear;
    reg sync1, sync2;

    wire [7:0] sum;
    wire w_tick_us;

    assign dht11_io = (io_control) ? (dht11_io_reg) : 1'bz;
    assign humidity = data_reg[39:24];
    assign temperature = data_reg[23:8];
    assign sum = data_reg[39:32] + data_reg[31:24] + data_reg[23:16] +data_reg [15:8];
    assign valid = (c_state == STOP) && (data_reg[7:0] == sum);



    tick_us U_TICK_DHT11 (
        .clk      (clk),
        .reset    (reset),
        .run_stop (run_stop),
        .clear    (clear),
        .o_tick_us(w_tick_us)
    );

    always @(posedge clk, posedge reset) begin
        if (reset) begin
            c_state        <= IDLE;
            dht11_io_reg   <= 1'b1;
            tick_count_reg <= 0;
            data_count_reg <= 0;
            data_reg       <= 0;
            sync1          <= 1'b1;
            sync2          <= 1'b1;

        end else begin
            c_state        <= n_state;
            dht11_io_reg   <= dht11_io_next;
            tick_count_reg <= tick_count_next;
            data_count_reg <= data_count_next;
            data_reg       <= data_next;
            sync1          <= dht11_io;
            sync2          <= sync1;
        end
    end

    always @(*) begin
        n_state         = c_state;
        dht11_io_next   = dht11_io_reg;
        tick_count_next = tick_count_reg;
        data_count_next = data_count_reg;
        data_next       = data_reg;
        io_control      = 1'b1;
        done            = 1'b0;
        run_stop        = 1;
        clear           = 0;
        case (c_state)
            IDLE: begin
                run_stop        = 0;
                clear           = 1;
                io_control      = 1'b1;
                dht11_io_next   = 1'b1;
                tick_count_next = 0;
                if (start) begin
                    n_state         = START;
                    data_next       = 0;
                    data_count_next = 0;
                end
            end
            START: begin
                dht11_io_next = 1'b0;
                data_next = 0;
                // 19msec low
                if (w_tick_us)
                    if (tick_count_reg == 19_000 - 1) begin
                        n_state = WAIT;
                        tick_count_next = 0;
                    end else tick_count_next = tick_count_reg + 1;
            end
            // 20 20us 10us
            WAIT: begin
                dht11_io_next = 1'b1;
                if (tick_count_reg >= 20) begin
                    io_control = 1'b0;
                end
                if (w_tick_us) begin
                    if (tick_count_reg >= 30 && !sync2) begin
                        n_state = SYNC_L;
                        tick_count_next = 0;
                    end else tick_count_next = tick_count_reg + 1;
                end
            end
            SYNC_L: begin
                io_control = 0;
                if (w_tick_us) begin
                    if (tick_count_reg >= 80 && sync2) begin
                        n_state = SYNC_H;
                        tick_count_next = 0;
                    end else tick_count_next = tick_count_reg + 1;
                end
            end
            SYNC_H: begin
                io_control = 0;
                if (w_tick_us) begin
                    if (tick_count_reg >= 80 && !sync2) begin
                        n_state = DATA_L;
                        tick_count_next = 0;
                    end else tick_count_next = tick_count_reg + 1;
                end
            end
            DATA_L: begin
                io_control = 0;
                if (w_tick_us) begin
                    if (tick_count_reg >= 50 && sync2) begin
                        n_state = DATA_H;
                        tick_count_next = 0;
                    end else begin
                        tick_count_next = tick_count_reg + 1;
                    end
                end
            end
            DATA_H: begin
                io_control = 1'b0;

                if (w_tick_us) begin
                    if (!sync2) begin
                        tick_count_next = 0;
                        // n_state = DATA_L;
                        if (tick_count_reg >= 50)
                            data_next[39-data_count_reg] = 1'b1;
                        else data_next[39-data_count_reg] = 1'b0;
                        //data_count_next = data_count_reg + 1;
                        if (data_count_reg == 39) begin
                            data_count_next = 40;
                            n_state = STOP;
                        end else begin
                            data_count_next = data_count_reg + 1;
                            n_state = DATA_L;
                        end
                    end else begin
                        tick_count_next = tick_count_reg + 1;
                    end
                end
            end
            STOP: begin
                io_control = 0;
                done = 1'b1;
                if (w_tick_us) begin
                    if (tick_count_reg == 50 - 1) begin
                        n_state = IDLE;
                        tick_count_next = 0;
                    end else tick_count_next = tick_count_reg + 1;
                end
            end
        endcase
    end

endmodule

module tick_us (
    input  clk,
    input  reset,
    input  run_stop,
    input  clear,
    output o_tick_us
);

    parameter F_COUNT = 100;

    reg [$clog2(F_COUNT)-1:0] counter_reg;
    reg tick_us_reg;

    assign o_tick_us = tick_us_reg;

    always @(posedge clk, posedge reset) begin
        if (reset | clear) begin
            counter_reg <= 0;
            tick_us_reg <= 1'b0;
        end else begin
            tick_us_reg <= 1'b0;

            if (run_stop) begin
                if (counter_reg == (F_COUNT - 1)) begin
                    counter_reg <= 0;
                    tick_us_reg <= 1'b1;
                end else begin
                    counter_reg <= counter_reg + 1;
                end
            end
        end
    end

endmodule
