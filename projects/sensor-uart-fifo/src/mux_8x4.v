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