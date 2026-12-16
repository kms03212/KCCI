`timescale 1ns / 1ps

module top_system (
    input        clk,
    input        reset,
    input        btn_L,
    input        btn_R,
    input        btn_U,
    input        btn_D,
    input  [5:0] sw,
    // UART
    input        rx,
    output       tx,
    // SR04
    input        echo,
    output       trigger,
    // DHT11
    inout        dht11_io,
    // FND
    output [3:0] fnd_com,
    output [7:0] fnd_data,

    output [1:0] led,
    output       led15
);

    wire        w_btn_L;
    wire        w_btn_R;
    wire        w_btn_U;
    wire        w_btn_D;

    wire        w_lap_short;
    wire        w_lap_long;

    wire        w_stop_reset;
    wire        w_watch_reset;
    wire        w_sr04_reset;
    wire        w_dht11_reset;

    wire        w_watch_set;

    // Stopwatch Control
    wire        w_run_stop;
    wire        w_clear;
    wire        w_mode;
    wire        w_mode_lap;
    wire        w_lap_save;
    wire        w_lap_clear;

    // Watch Control
    wire [ 2:0] w_watch_select_digit;
    wire        w_watch_up;
    wire        w_watch_down;

    // Sensor Control
    wire        w_sr04_start;
    wire        w_dht11_start;

    wire [ 6:0] w_stop_msec;
    wire [ 5:0] w_stop_sec;
    wire [ 5:0] w_stop_min;
    wire [ 4:0] w_stop_hour;

    wire [ 6:0] w_watch_msec;
    wire [ 5:0] w_watch_sec;
    wire [ 5:0] w_watch_min;
    wire [ 4:0] w_watch_hour;

    wire        w_sr04_done;
    wire [ 8:0] w_distance;


    wire        w_dht11_done;
    wire        w_dht11_valid;
    wire [15:0] w_humidity;
    wire [15:0] w_temperature;

    wire [ 7:0] w_rx_data;
    wire        w_rx_empty;
    wire        w_rx_pop;
    wire [ 7:0] w_tx_data;
    wire        w_tx_push;
    wire        w_tx_full;

    wire [ 5:0] w_uart_stopwatch;
    wire [ 3:0] w_uart_watch;
    wire [ 1:0] w_uart_sensor;
    wire [ 4:0] w_uart_get;

    wire [ 6:0] w_fnd_msec;
    wire [ 5:0] w_fnd_sec;
    wire [ 5:0] w_fnd_min;
    wire [ 4:0] w_fnd_hour;


    assign led[1] = w_mode_lap;
    assign led[0] = w_mode;
    assign led15  = sw[1];

    btn_debounce U_BTN_DEBOUNCE_L (
        .clk  (clk),
        .reset(reset),
        .i_btn(btn_L),
        .o_btn(w_btn_L)
    );

    btn_debounce U_BTN_DEBOUNCE_R (
        .clk  (clk),
        .reset(reset),
        .i_btn(btn_R),
        .o_btn(w_btn_R)
    );

    btn_debounce U_BTN_DEBOUNCE_U (
        .clk  (clk),
        .reset(reset),
        .i_btn(btn_U),
        .o_btn(w_btn_U)
    );

    btn_debounce U_BTN_DEBOUNCE_D (
        .clk  (clk),
        .reset(reset),
        .i_btn(btn_D),
        .o_btn(w_btn_D)
    );

    btn_debounce_lap U_BTN_DEBOUNCE_LAP (
        .clk    (clk),
        .reset  (reset),
        .i_btn  (btn_D),
        .o_short(w_lap_short),
        .o_long (w_lap_long)
    );

    uart_fifo U_UART_FIFO (
        .clk     (clk),
        .reset   (reset),
        .rx      (rx),
        .tx      (tx),
        // RX FIFO
        .rx_pop  (w_rx_pop),
        .rx_data (w_rx_data),
        .rx_empty(w_rx_empty),
        // TX FIFO
        .tx_data (w_tx_data),
        .tx_push (w_tx_push),
        .tx_full (w_tx_full)
    );

    ASCII_decoder U_ASCII_DECODER (
        .clk  (clk),
        .reset(reset),

        // RX FIFO
        .rx_data (w_rx_data),
        .rx_empty(w_rx_empty),
        .rx_pop  (w_rx_pop),

        // UART Control
        .uart_stopwatch(w_uart_stopwatch),
        .uart_watch    (w_uart_watch),
        .uart_sensor   (w_uart_sensor),

        // /get
        .uart_get(w_uart_get)
    );

    main_control_unit U_MAIN_CONTROL_UNIT (
        .clk  (clk),
        .reset(reset),
        .sw   (sw),

        // Button
        .btn_L(w_btn_L),
        .btn_R(w_btn_R),
        .btn_U(w_btn_U),
        .btn_D(w_btn_D),

        .lap_short(w_lap_short),
        .lap_long (w_lap_long),

        // UART
        .uart_stopwatch(w_uart_stopwatch),
        .uart_watch    (w_uart_watch),
        .uart_sensor   (w_uart_sensor),

        // Reset
        .stop_reset (w_stop_reset),
        .watch_reset(w_watch_reset),
        .sr04_reset (w_sr04_reset),
        .dht11_reset(w_dht11_reset),
        .watch_set  (w_watch_set),

        // Stopwatch
        .o_run_stop (w_run_stop),
        .o_clear    (w_clear),
        .o_mode     (w_mode),
        .o_lap_mode (w_mode_lap),
        .o_lap_save (w_lap_save),
        .o_lap_clear(w_lap_clear),

        // Watch
        .o_select_digit(w_watch_select_digit),
        .o_watch_up    (w_watch_up),
        .o_watch_down  (w_watch_down),

        // Sensor
        .sr04_start (w_sr04_start),
        .dht11_start(w_dht11_start)
    );
    stopwatch_datapath U_STOPWATCH_DATAPATH (
        .clk      (clk),
        .reset    (w_stop_reset),
        .run_stop (w_run_stop),
        .clear    (w_clear),
        .mode     (w_mode),
        .lap_mode (w_mode_lap),
        .lap_save (w_lap_save),
        .lap_clear(w_lap_clear),
        .msec     (w_stop_msec),
        .sec      (w_stop_sec),
        .min      (w_stop_min),
        .hour     (w_stop_hour)
    );

    watch_datapath U_WATCH_DATAPATH (
        .clk         (clk),
        .reset       (w_watch_reset),
        .set_mode    (w_watch_set),
        .select_digit(w_watch_select_digit),
        .up          (w_watch_up),
        .down        (w_watch_down),
        .msec        (w_watch_msec),
        .sec         (w_watch_sec),
        .min         (w_watch_min),
        .hour        (w_watch_hour)
    );

    sr04_controller U_SR04_CONTROLLER (
        .clk     (clk),
        .reset   (w_sr04_reset),
        .start   (w_sr04_start),
        .echo    (echo),
        .trigger (trigger),
        .done    (w_sr04_done),
        .distance(w_distance)
    );

    dht11_controller U_DHT11_CONTROLLER (
        .clk        (clk),
        .reset      (w_dht11_reset),
        .start      (w_dht11_start),
        .humidity   (w_humidity),
        .temperature(w_temperature),
        .done       (w_dht11_done),
        .valid      (w_dht11_valid),
        .dht11_io   (dht11_io)
    );

    ASCII_sender U_ASCII_SENDER (
        .clk  (clk),
        .reset(reset),
        // /get
        .get_cmd(w_uart_get),
        // Stopwatch
        .stop_msec(w_stop_msec),
        .stop_sec (w_stop_sec),
        .stop_min (w_stop_min),
        .stop_hour(w_stop_hour),
        // Watch
        .watch_msec(w_watch_msec),
        .watch_sec (w_watch_sec),
        .watch_min (w_watch_min),
        .watch_hour(w_watch_hour),
        // DHT11
        .humidity   (w_humidity),
        .temperature(w_temperature),
        // SR04
        .distance(w_distance),
        // TX FIFO
        .tx_full(w_tx_full),
        .tx_data(w_tx_data),
        .tx_push(w_tx_push)
    );

    mux_8x4 U_MUX_8X4 (
        .sel(sw[1]),
        // Stopwatch
        .stop_msec(w_stop_msec),
        .stop_sec(w_stop_sec),
        .stop_min(w_stop_min),
        .stop_hour(w_stop_hour),
        // Watch
        .watch_msec(w_watch_msec),
        .watch_sec(w_watch_sec),
        .watch_min(w_watch_min),
        .watch_hour(w_watch_hour),
        // FND
        .fnd_msec(w_fnd_msec),
        .fnd_sec(w_fnd_sec),
        .fnd_min(w_fnd_min),
        .fnd_hour(w_fnd_hour)
    );
    fnd_controller U_FND_CONTROLLER (
        .clk         (clk),
        .reset       (reset),
        // Stopwatch / Watch
        .msec        (w_fnd_msec),
        .sec         (w_fnd_sec),
        .min         (w_fnd_min),
        .hour        (w_fnd_hour),
        .display_mode(sw[0]),
        .set_mode    (w_watch_set),
        // Sensor
        .sw_sensor   (sw[5:3]),
        .humidity    (w_humidity),
        .temperature (w_temperature),
        .distance    (w_distance),
        // FND
        .fnd_com     (fnd_com),
        .fnd_data    (fnd_data)
    );
endmodule
