`timescale 1ns / 1ps

module main_control_unit (
    input       clk,
    input       reset,
    input [5:0] sw,

    // Button
    input btn_L,
    input btn_R,
    input btn_U,
    input btn_D,
    input lap_short,
    input lap_long,

    // UART Control
    input [5:0] uart_stopwatch,
    input [3:0] uart_watch,
    input [1:0] uart_sensor,

    // Reset / Mode
    output stop_reset,
    output watch_reset,
    output sr04_reset,
    output dht11_reset,
    output watch_set,

    // Stopwatch Datapath Control
    output o_run_stop,
    output o_clear,
    output o_mode,
    output o_lap_mode,
    output o_lap_save,
    output o_lap_clear,

    // Watch Datapath Control
    output [2:0] o_select_digit,
    output       o_watch_up,
    output       o_watch_down,

    // Sensor
    output sr04_start,
    output dht11_start
);

    // uart_stopwatch
    // [0] run
    // [1] stop
    // [2] mode
    // [3] clear
    // [4] lap_short
    // [5] lap_long

    // uart_watch
    // [0] left
    // [1] right
    // [2] up
    // [3] down

    // uart_sensor
    // [0] sr04_start
    // [1] dht11_start


    // Stopwatch Button
    wire stop_run_stop_btn;
    wire stop_clear_btn;
    wire stop_mode_btn;
    wire stop_lap_short_btn;
    wire stop_lap_long_btn;

    // Watch Button
    wire watch_left_btn;
    wire watch_right_btn;
    wire watch_up_btn;
    wire watch_down_btn;

    // Sensor Button
    wire sr04_start_btn;
    wire dht11_start_btn;

    // Stopwatch Control
    wire stop_run_stop;
    wire stop_clear;
    wire stop_mode;
    wire stop_lap_short;
    wire stop_lap_long;

    // Watch Control
    wire watch_left;
    wire watch_right;
    wire watch_up;
    wire watch_down;

    wire uart_run_stop;
    wire sensor_mode;

    // Sensor Mode
    assign sensor_mode = sw[3] | sw[4] | sw[5];

    // Reset / Mode
    assign stop_reset = reset & ~sw[1] & ~sensor_mode;
    assign watch_reset = reset & sw[1] & ~sensor_mode;
    assign dht11_reset = reset & (sw[3] | sw[4]);
    assign sr04_reset = reset & sw[5];
    assign watch_set = sw[1] & sw[2] & ~sensor_mode;

    // Stopwatch Button
    assign stop_run_stop_btn = btn_L & ~sw[1] & ~sensor_mode;
    assign stop_clear_btn = btn_R & ~sw[1] & ~sensor_mode;
    assign stop_mode_btn = btn_U & ~sw[1] & ~sensor_mode;
    assign stop_lap_short_btn = lap_short & ~sw[1] & ~sensor_mode;
    assign stop_lap_long_btn = lap_long & ~sw[1] & ~sensor_mode;

    // Watch Button
    assign watch_left_btn = btn_L & sw[1] & sw[2] & ~sensor_mode;
    assign watch_right_btn = btn_R & sw[1] & sw[2] & ~sensor_mode;
    assign watch_up_btn = btn_U & sw[1] & sw[2] & ~sensor_mode;
    assign watch_down_btn = btn_D & sw[1] & sw[2] & ~sensor_mode;

    // Sensor Button
    assign dht11_start_btn = btn_R & (sw[3] | sw[4]);
    assign sr04_start_btn = btn_R & sw[5];

    // Stopwatch UART + Button
    assign uart_run_stop =
        (uart_stopwatch[0] & ~o_run_stop) |
        (uart_stopwatch[1] &  o_run_stop);
    assign stop_run_stop = stop_run_stop_btn | uart_run_stop;
    assign stop_clear = stop_clear_btn | uart_stopwatch[3];
    assign stop_mode = stop_mode_btn | uart_stopwatch[2];
    assign stop_lap_short = stop_lap_short_btn | uart_stopwatch[4];
    assign stop_lap_long = stop_lap_long_btn | uart_stopwatch[5];

    // Watch UART + Button
    assign watch_left = watch_left_btn | uart_watch[0];
    assign watch_right = watch_right_btn | uart_watch[1];
    assign watch_up = watch_up_btn | uart_watch[2];
    assign watch_down = watch_down_btn | uart_watch[3];

    // Sensor UART + Button
    assign sr04_start = sr04_start_btn | uart_sensor[0];
    assign dht11_start = dht11_start_btn | uart_sensor[1];

    // Stopwatch Control Unit
    control_unit_stopwatch U_CONTROL_UNIT_STOPWATCH (
        .clk        (clk),
        .reset      (stop_reset),
        .i_run_stop (stop_run_stop),
        .i_clear    (stop_clear),
        .i_mode     (stop_mode),
        .i_lap_short(stop_lap_short),
        .i_lap_long (stop_lap_long),
        .o_run_stop (o_run_stop),
        .o_clear    (o_clear),
        .o_mode     (o_mode),
        .o_lap_mode (o_lap_mode),
        .o_lap_save (o_lap_save),
        .o_lap_clear(o_lap_clear)
    );

    // Watch Control Unit
    watch_control_unit U_WATCH_CONTROL_UNIT (
        .clk           (clk),
        .reset         (watch_reset),
        .i_btn_L       (watch_left),
        .i_btn_R       (watch_right),
        .i_btn_U       (watch_up),
        .i_btn_D       (watch_down),
        .i_display_mode(sw[0]),
        .o_select_digit(o_select_digit),
        .o_up          (o_watch_up),
        .o_down        (o_watch_down)
    );

endmodule
