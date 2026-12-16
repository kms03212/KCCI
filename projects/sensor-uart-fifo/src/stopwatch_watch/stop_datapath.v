`timescale 1ns / 1ps

module stopwatch_datapath #(
    parameter MSEC_WIDTH = 7,
    SEC_WIDTH = 6,
    MIN_WIDTH = 6,
    HOUR_WIDTH = 5
) (
    input clk,
    input reset,
    input run_stop,
    input clear,
    input mode,
    input lap_mode,
    input lap_save,
    input lap_clear,
    output [MSEC_WIDTH-1:0] msec,
    output [SEC_WIDTH-1:0] sec,
    output [MIN_WIDTH-1:0] min,
    output [HOUR_WIDTH-1:0] hour
    
);
    wire tick;
    wire w_tick_100hz, w_tick_sec, w_tick_min, w_tick_hour;

    wire [MSEC_WIDTH-1:0] c_msec;  
    wire [SEC_WIDTH-1:0] c_sec;
    wire [MIN_WIDTH-1:0] c_min;
    wire [HOUR_WIDTH-1:0] c_hour;
    
    wire [MSEC_WIDTH-1:0] lap_msec;  
    wire [SEC_WIDTH-1:0] lap_sec;
    wire [MIN_WIDTH-1:0] lap_min;
    wire [HOUR_WIDTH-1:0] lap_hour;

    time_counter #(
        .BIT_WIDTH(HOUR_WIDTH),
        .TIMES(24)
    ) U_HOUR_COUNTER (
        .clk(clk),
        .reset(reset),
        .i_tick(w_tick_hour),
        .mode(mode),
        .run_stop(run_stop),
        .clear(clear),
        .time_counter(c_hour),
        .o_tick()
    );

    time_counter #(
        .BIT_WIDTH(MIN_WIDTH),
        .TIMES(60)
    ) U_MIN_COUNTER (
        .clk(clk),
        .reset(reset),
        .i_tick(w_tick_min),
        .mode(mode),
        .run_stop(run_stop),
        .clear(clear),
        .time_counter(c_min),
        .o_tick(w_tick_hour)
    );

    time_counter #(
        .BIT_WIDTH(SEC_WIDTH),
        .TIMES(60)
    ) U_SEC_COUNTER (
        .clk(clk),
        .reset(reset),
        .i_tick(w_tick_sec),
        .mode(mode),
        .run_stop(run_stop),
        .clear(clear),
        .time_counter(c_sec),
        .o_tick(w_tick_min)
    );

    time_counter #(
        .BIT_WIDTH(MSEC_WIDTH),
        .TIMES(100)
    ) U_MSEC_COUNTER (
        .clk(clk),
        .reset(reset),
        .i_tick(w_tick_100hz),
        .mode(mode),
        .run_stop(run_stop),
        .clear(clear),
        .time_counter(c_msec),
        .o_tick(w_tick_sec)
    );
    lap_register U_LAP_REGISTER(
            .clk(clk),
            .reset(reset),
            .clear(clear),
            .lap_save(lap_save),
            .lap_clear(lap_clear),
            .i_l_msec(c_msec),  
            .i_l_sec(c_sec),
            .i_l_min(c_min),
            .i_l_hour(c_hour),
            .o_l_msec(lap_msec),  
            .o_l_sec(lap_sec),
            .o_l_min(lap_min),
            .o_l_hour(lap_hour)
    );

//

    mux_2x1_stopwatch #(
        .BIT_WIDTH(HOUR_WIDTH)
    )U_MUX_HOUR(
        .sel(lap_mode),
        .in0(c_hour),
        .in1(lap_hour),
        .mux_out(hour)
);

    mux_2x1_stopwatch #(
        .BIT_WIDTH(MIN_WIDTH)
    )U_MUX_MIN(
        .sel(lap_mode),
        .in0(c_min),
        .in1(lap_min),
        .mux_out(min)
);

    mux_2x1_stopwatch #(
        .BIT_WIDTH(SEC_WIDTH)
    )U_MUX_SEC(
        .sel(lap_mode),
        .in0(c_sec),
        .in1(lap_sec),
        .mux_out(sec)
);

    mux_2x1_stopwatch #(
        .BIT_WIDTH(MSEC_WIDTH)
    )U_MUX_MSEC(
        .sel(lap_mode),
        .in0(c_msec),
        .in1(lap_msec),
        .mux_out(msec)
);


    tick_gen_100Hz U_TICK_GEN_100HZ (
        .clk(clk),
        .reset(reset),
        .o_tick(w_tick_100hz)
    );
endmodule

module lap_register #(
    parameter MSEC_WIDTH = 7,
    parameter SEC_WIDTH  = 6,
    parameter MIN_WIDTH  = 6,
    parameter HOUR_WIDTH = 5
) (
    input clk,
    input reset,
    input clear,
    input lap_save,
    input lap_clear,

    input [MSEC_WIDTH-1:0] i_l_msec,
    input [SEC_WIDTH-1:0]  i_l_sec,
    input [MIN_WIDTH-1:0]  i_l_min,
    input [HOUR_WIDTH-1:0] i_l_hour,

    output reg [MSEC_WIDTH-1:0] o_l_msec,
    output reg [SEC_WIDTH-1:0]  o_l_sec,
    output reg [MIN_WIDTH-1:0]  o_l_min,
    output reg [HOUR_WIDTH-1:0] o_l_hour
);

    wire w_lap_reset;

    assign w_lap_reset = reset | clear | lap_clear;

    always @(posedge clk or posedge w_lap_reset) begin
        if (w_lap_reset) begin
            o_l_msec <= 0;
            o_l_sec  <= 0;
            o_l_min  <= 0;
            o_l_hour <= 0;
        end
        else if (lap_save) begin
            o_l_msec <= i_l_msec;
            o_l_sec  <= i_l_sec;
            o_l_min  <= i_l_min;
            o_l_hour <= i_l_hour;
        end
    end

endmodule


//스탑워치용 먹스
module mux_2x1_stopwatch #(
    parameter BIT_WIDTH = 7
)(
    input sel,
    input [BIT_WIDTH-1:0] in0,
    input [BIT_WIDTH-1:0] in1,
    output [BIT_WIDTH-1:0] mux_out
);
    assign mux_out = (sel) ? in1 : in0;
endmodule

module tick_gen_100Hz (
    input clk,
    input reset,
    output reg o_tick
);

    parameter F_COUNT = 1_000_000;

    reg [$clog2(F_COUNT)-1:0] counter_reg;

    always @(posedge clk, posedge reset) begin
        if (reset) begin
            counter_reg <= 0;
            o_tick      <= 1'b0;
        end else begin
            counter_reg <= counter_reg + 1;
            if (counter_reg == F_COUNT - 1) begin
                counter_reg <= 0;
                o_tick      <= 1'b1;
            end else begin
                o_tick <= 1'b0;
            end
        end
    end

endmodule

module time_counter #(
    parameter BIT_WIDTH = 7,
    TIMES = 100
) (
    input clk,
    input reset,
    input i_tick,
    input mode,
    input run_stop,
    input clear,
    output [BIT_WIDTH-1:0] time_counter,
    output reg o_tick
);

    reg [$clog2(TIMES)-1:0] counter_reg;

    assign time_counter = counter_reg;

    always @(posedge clk, posedge reset) begin
        if (reset | clear) begin
            counter_reg <= 0;
            o_tick <= 0;
        end else begin
            if (i_tick & run_stop) begin
                if (!mode) begin
                    counter_reg <= counter_reg + 1;
                    if (counter_reg == (TIMES - 1)) begin
                        counter_reg <= 0;
                        o_tick <= 1'b1;
                    end
                end else begin
                    counter_reg <= counter_reg - 1;
                    if (counter_reg == 0) begin
                        counter_reg <= TIMES - 1;
                        o_tick <= 1'b1;
                    end
                end
            end else begin
                o_tick <= 1'b0;
            end
        end
    end

endmodule
