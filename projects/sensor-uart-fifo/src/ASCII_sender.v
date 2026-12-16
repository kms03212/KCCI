`timescale 1ns / 1ps

module ASCII_sender (
    input clk,
    input reset,

    // ASCII Decoder -> /get
    input [4:0] get_cmd,

    // Stopwatch
    input [6:0] stop_msec,
    input [5:0] stop_sec,
    input [5:0] stop_min,
    input [4:0] stop_hour,

    // Watch
    input [6:0] watch_msec,
    input [5:0] watch_sec,
    input [5:0] watch_min,
    input [4:0] watch_hour,

    // DHT11
    input [15:0] humidity,
    input [15:0] temperature,

    // SR04
    input [8:0] distance,

    // TX FIFO
    input tx_full,

    output reg [7:0] tx_data,
    output reg       tx_push
);

    // get_cmd
    // [0] get_watch
    // [1] get_stopwatch
    // [2] get_humidity
    // [3] get_temperature
    // [4] get_distance

    localparam [2:0]
        IDLE        = 0,
        TIME_SEND   = 1,
        CONV_100    = 2,
        CONV_10     = 3,
        SENSOR_SEND = 4,
        RETURN      = 5,
        LINE        = 6;

    reg [2:0] c_state, n_state;

    // Time data
    reg [4:0] hour_reg, hour_next;
    reg [5:0] min_reg, min_next;
    reg [5:0] sec_reg, sec_next;
    reg [6:0] msec_reg, msec_next;

    // Sensor data
    reg [15:0] sensor_reg, sensor_next;

    reg [3:0] digit_100_reg, digit_100_next;
    reg [3:0] digit_10_reg, digit_10_next;
    reg [3:0] digit_1_reg, digit_1_next;

    // 전송 문자 위치
    reg [3:0] send_count_reg, send_count_next;

    // Sequential Logic
    always @(posedge clk, posedge reset) begin
        if (reset) begin
            c_state        <= IDLE;

            hour_reg       <= 0;
            min_reg        <= 0;
            sec_reg        <= 0;
            msec_reg       <= 0;

            sensor_reg     <= 0;

            digit_100_reg  <= 0;
            digit_10_reg   <= 0;
            digit_1_reg    <= 0;

            send_count_reg <= 0;

        end else begin
            c_state        <= n_state;

            hour_reg       <= hour_next;
            min_reg        <= min_next;
            sec_reg        <= sec_next;
            msec_reg       <= msec_next;

            sensor_reg     <= sensor_next;

            digit_100_reg  <= digit_100_next;
            digit_10_reg   <= digit_10_next;
            digit_1_reg    <= digit_1_next;

            send_count_reg <= send_count_next;
        end
    end

    // Combinational Logic
    always @(*) begin

        n_state         = c_state;

        hour_next       = hour_reg;
        min_next        = min_reg;
        sec_next        = sec_reg;
        msec_next       = msec_reg;

        sensor_next     = sensor_reg;

        digit_100_next  = digit_100_reg;
        digit_10_next   = digit_10_reg;
        digit_1_next    = digit_1_reg;

        send_count_next = send_count_reg;

        tx_data         = 8'h00;
        tx_push         = 1'b0;


        case (c_state)
            IDLE: begin
                send_count_next = 0;
                // Watch
                if (get_cmd[0]) begin
                    hour_next = watch_hour;
                    min_next  = watch_min;
                    sec_next  = watch_sec;
                    msec_next = watch_msec;
                    n_state   = TIME_SEND;
                end  // Stopwatch
                else if (get_cmd[1]) begin
                    hour_next = stop_hour;
                    min_next  = stop_min;
                    sec_next  = stop_sec;
                    msec_next = stop_msec;
                    n_state   = TIME_SEND;
                end  // Humidity
                else if (get_cmd[2]) begin
                    sensor_next    = {8'd0, humidity[15:8]};
                    digit_100_next = 0;
                    digit_10_next = 0;
                    digit_1_next = 0;
                    n_state = CONV_100;
                end  // Temperature
                else if (get_cmd[3]) begin
                    sensor_next = {8'd0, temperature[15:8]};
                    digit_100_next = 0;
                    digit_10_next = 0;
                    digit_1_next = 0;
                    n_state = CONV_100;
                end  // Distance
                else if (get_cmd[4]) begin
                    sensor_next = {7'd0, distance};
                    digit_100_next = 0;
                    digit_10_next = 0;
                    digit_1_next = 0;
                    n_state = CONV_100;
                end
            end
            // HH:MM:SS.mm
            TIME_SEND: begin
                if (!tx_full) begin
                    tx_push = 1'b1;
                    case (send_count_reg)
                        0: tx_data = (hour_reg / 10) + 8'h30;
                        1: tx_data = (hour_reg % 10) + 8'h30;
                        2: tx_data = 8'h3A;  // :
                        3: tx_data = (min_reg / 10) + 8'h30;
                        4: tx_data = (min_reg % 10) + 8'h30;
                        5: tx_data = 8'h3A;  // :
                        6: tx_data = (sec_reg / 10) + 8'h30;
                        7: tx_data = (sec_reg % 10) + 8'h30;
                        8: tx_data = 8'h2E;  // .
                        9: tx_data = (msec_reg / 10) + 8'h30;
                        10: tx_data = (msec_reg % 10) + 8'h30;
                        default: tx_data = 8'h00;
                    endcase

                    if (send_count_reg == 10) begin
                        send_count_next = 0;
                        n_state = RETURN;
                    end else begin
                        send_count_next = send_count_reg + 1;
                    end
                end
            end

            // Sensor 백의 자리
            CONV_100: begin
                if (sensor_reg >= 100) begin
                    sensor_next = sensor_reg - 100;
                    digit_100_next = digit_100_reg + 1;
                end else begin
                    n_state = CONV_10;
                end
            end

            // Sensor 십의 / 일의 자리
            CONV_10: begin
                if (sensor_reg >= 10) begin
                    sensor_next   = sensor_reg - 10;
                    digit_10_next = digit_10_reg + 1;
                end else begin
                    digit_1_next = sensor_reg[3:0];
                    send_count_next = 0;
                    n_state = SENSOR_SEND;

                end
            end
            // Sensor ASCII 전송
            SENSOR_SEND: begin
                if (!tx_full) begin
                    tx_push = 1'b1;
                    case (send_count_reg)
                        0: tx_data = {4'b0011, digit_100_reg};
                        1: tx_data = {4'b0011, digit_10_reg};
                        2: tx_data = {4'b0011, digit_1_reg};
                        default: tx_data = 8'h00;
                    endcase

                    if (send_count_reg == 2) begin
                        send_count_next = 0;
                        n_state = RETURN;
                    end else begin
                        send_count_next = send_count_reg + 1;
                    end
                end
            end
            // RETURN
            RETURN: begin
                if (!tx_full) begin

                    tx_data = 8'h0D;
                    tx_push = 1'b1;

                    n_state = LINE;
                end
            end

            // LINE
            LINE: begin
                if (!tx_full) begin
                    tx_data = 8'h0A;
                    tx_push = 1'b1;
                    n_state = IDLE;
                end
            end
            default: begin
                n_state = IDLE;
            end
        endcase
    end

endmodule
