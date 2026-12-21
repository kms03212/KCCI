`timescale 1ns / 1ps

module top_stop_watch_watch (
    input clk,
    input reset,
    input btn_L,
    input btn_R,
    input btn_U,
    input btn_D,
    input [2:0] sw,
    output [3:0] fnd_com,
    output [7:0] fnd_data,
    output [1:0] led,
    output led15
);

    wire w_btn_L;
    wire w_btn_R;
    wire w_btn_U;
    wire w_btn_D;

    wire w_lap_short;
    wire w_lap_long;

    wire w_stop_run_stop_btn;
    wire w_stop_clear_btn;
    wire w_stop_mode_btn;
    wire w_stop_lap_short_btn;
    wire w_stop_lap_long_btn;

    wire w_watch_btn_L;
    wire w_watch_btn_R;
    wire w_watch_btn_U;
    wire w_watch_btn_D;

    wire w_run_stop;
    wire w_clear;
    wire w_mode;
    wire w_mode_lap;
    wire w_lap_save;
    wire w_lap_clear;

    wire [6:0] w_stop_msec;
    wire [5:0] w_stop_sec;
    wire [5:0] w_stop_min;
    wire [4:0] w_stop_hour;

    wire [2:0] w_watch_select_digit;
    wire w_watch_up;
    wire w_watch_down;

    wire [6:0] w_watch_msec;
    wire [5:0] w_watch_sec;
    wire [5:0] w_watch_min;
    wire [4:0] w_watch_hour;

    wire [6:0] w_fnd_msec;
    wire [5:0] w_fnd_sec;
    wire [5:0] w_fnd_min;
    wire [4:0] w_fnd_hour;

    wire w_stop_reset;
    wire w_watch_reset;
    wire w_watch_set;

    assign led[1] = w_mode_lap;
    assign led[0] = w_mode;
    assign led15  = sw[1];

    assign w_stop_reset  = reset & ~sw[1];
    assign w_watch_reset = reset &  sw[1];

    assign w_watch_set = sw[1] & sw[2];

    btn_debounce U_BTN_DEBOUNCE_L (
        .clk(clk),
        .reset(reset),
        .i_btn(btn_L),
        .o_btn(w_btn_L)
    );

    btn_debounce U_BTN_DEBOUNCE_R (
        .clk(clk),
        .reset(reset),
        .i_btn(btn_R),
        .o_btn(w_btn_R)
    );

    btn_debounce U_BTN_DEBOUNCE_U (
        .clk(clk),
        .reset(reset),
        .i_btn(btn_U),
        .o_btn(w_btn_U)
    );

    btn_debounce U_BTN_DEBOUNCE_D (
        .clk(clk),
        .reset(reset),
        .i_btn(btn_D),
        .o_btn(w_btn_D)
    );

    btn_debounce_lap U_BTN_DEBOUNCE_LAP (
        .clk(clk),
        .reset(reset),
        .i_btn(btn_D),
        .o_short(w_lap_short),
        .o_long(w_lap_long)
    );

    button U_BUTTON (
        .mode_select(sw[1]),
        .set_mode(sw[2]),

        .btn_L(w_btn_L),
        .btn_R(w_btn_R),
        .btn_U(w_btn_U),
        .btn_D(w_btn_D),

        .lap_short(w_lap_short),
        .lap_long(w_lap_long),

        .stop_run_stop(w_stop_run_stop_btn),
        .stop_clear(w_stop_clear_btn),
        .stop_mode(w_stop_mode_btn),
        .stop_lap_short(w_stop_lap_short_btn),
        .stop_lap_long(w_stop_lap_long_btn),

        .watch_btn_L(w_watch_btn_L),
        .watch_btn_R(w_watch_btn_R),
        .watch_btn_U(w_watch_btn_U),
        .watch_btn_D(w_watch_btn_D)
    );

    control_unit_stopwatch U_CONTROL_UNIT_STOPWATCH (
        .clk(clk),
        .reset(w_stop_reset),

        .i_run_stop(w_stop_run_stop_btn),
        .i_clear(w_stop_clear_btn),
        .i_mode(w_stop_mode_btn),
        .i_lap_short(w_stop_lap_short_btn),
        .i_lap_long(w_stop_lap_long_btn),

        .o_run_stop(w_run_stop),
        .o_clear(w_clear),
        .o_mode(w_mode),
        .o_lap_mode(w_mode_lap),
        .o_lap_save(w_lap_save),
        .o_lap_clear(w_lap_clear)
    );

    stopwatch_datapath U_STOPWATCH_DATAPATH (
        .clk(clk),
        .reset(w_stop_reset),
        .run_stop(w_run_stop),
        .clear(w_clear),
        .mode(w_mode),
        .lap_mode(w_mode_lap),
        .lap_save(w_lap_save),
        .lap_clear(w_lap_clear),
        .msec(w_stop_msec),
        .sec(w_stop_sec),
        .min(w_stop_min),
        .hour(w_stop_hour)
    );

    watch_control_unit U_WATCH_CONTROL_UNIT (
        .clk(clk),
        .reset(w_watch_reset),
        .i_btn_L(w_watch_btn_L),
        .i_btn_R(w_watch_btn_R),
        .i_btn_U(w_watch_btn_U),
        .i_btn_D(w_watch_btn_D),
        .i_display_mode(sw[0]),
        .o_select_digit(w_watch_select_digit),
        .o_up(w_watch_up),
        .o_down(w_watch_down)
    );

    watch_datapath U_WATCH_DATAPATH (
        .clk(clk),
        .reset(w_watch_reset),
        .set_mode(w_watch_set),
        .select_digit(w_watch_select_digit),
        .up(w_watch_up),
        .down(w_watch_down),
        .msec(w_watch_msec),
        .sec(w_watch_sec),
        .min(w_watch_min),
        .hour(w_watch_hour)
    );

    mux_8x4 U_MUX_8X4 (
        .sel(sw[1]),

        .stop_msec(w_stop_msec),
        .stop_sec(w_stop_sec),
        .stop_min(w_stop_min),
        .stop_hour(w_stop_hour),

        .watch_msec(w_watch_msec),
        .watch_sec(w_watch_sec),
        .watch_min(w_watch_min),
        .watch_hour(w_watch_hour),

        .fnd_msec(w_fnd_msec),
        .fnd_sec(w_fnd_sec),
        .fnd_min(w_fnd_min),
        .fnd_hour(w_fnd_hour)
    );

    fnd_controller U_FND_CNTL (
        .clk(clk),
        .reset(reset),
        .msec(w_fnd_msec),
        .sec(w_fnd_sec),
        .min(w_fnd_min),
        .hour(w_fnd_hour),
        .display_mode(sw[0]),
        .set_mode(w_watch_set),
        .fnd_com(fnd_com),
        .fnd_data(fnd_data)
    );

endmodule



module mux_8x4 (
    input sel,

    input [6:0] stop_msec,
    input [5:0] stop_sec,
    input [5:0] stop_min,
    input [4:0] stop_hour,

    input [6:0] watch_msec,
    input [5:0] watch_sec,
    input [5:0] watch_min,
    input [4:0] watch_hour,

    output [6:0] fnd_msec,
    output [5:0] fnd_sec,
    output [5:0] fnd_min,
    output [4:0] fnd_hour
);

    assign fnd_msec = sel ? watch_msec : stop_msec;
    assign fnd_sec  = sel ? watch_sec  : stop_sec;
    assign fnd_min  = sel ? watch_min  : stop_min;
    assign fnd_hour = sel ? watch_hour : stop_hour;

endmodule


module button (
    input mode_select,
    input set_mode,

    input btn_L,
    input btn_R,
    input btn_U,
    input btn_D,

    input lap_short,
    input lap_long,

    output stop_run_stop,
    output stop_clear,
    output stop_mode,
    output stop_lap_short,
    output stop_lap_long,

    output watch_btn_L,
    output watch_btn_R,
    output watch_btn_U,
    output watch_btn_D
);

    assign stop_run_stop  = btn_L & ~mode_select;
    assign stop_clear     = btn_R & ~mode_select;
    assign stop_mode      = btn_U & ~mode_select;
    assign stop_lap_short = lap_short & ~mode_select;
    assign stop_lap_long  = lap_long & ~mode_select;

    assign watch_btn_L = btn_L & mode_select & set_mode;
    assign watch_btn_R = btn_R & mode_select & set_mode;
    assign watch_btn_U = btn_U & mode_select & set_mode;
    assign watch_btn_D = btn_D & mode_select & set_mode;

endmodule
