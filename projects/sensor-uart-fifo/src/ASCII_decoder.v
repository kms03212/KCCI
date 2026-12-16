`timescale 1ns / 1ps

module ASCII_decoder (
    input clk,
    input reset,

    // RX FIFO
    input      [7:0] rx_data,
    input            rx_empty,
    output reg       rx_pop,

    // UART Control
    output reg [5:0] uart_stopwatch,
    output reg [3:0] uart_watch,
    output reg [1:0] uart_sensor,

    // /get
    output reg [4:0] uart_get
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

    // uart_get
    // [0] get_watch
    // [1] get_stopwatch
    // [2] get_humidity
    // [3] get_temperature
    // [4] get_distance

    localparam [2:0] IDLE = 0, SLASH = 1, G = 2, E = 3, T = 4, SPACE = 5;
    reg [2:0] c_state, n_state;

    always @(posedge clk, posedge reset) begin
        if (reset) begin
            c_state <= IDLE;
        end else begin
            c_state <= n_state;
        end
    end

    always @(*) begin
        n_state        = c_state;
        rx_pop         = 1'b0;
        uart_stopwatch = 6'b000000;
        uart_watch     = 4'b0000;
        uart_sensor    = 2'b00;
        uart_get       = 5'b00000;
        case (c_state)
            IDLE: begin
                if (!rx_empty) begin
                    rx_pop = 1'b1;
                    case (rx_data)
                        8'h2F: begin
                            n_state = SLASH;
                        end
                        8'h72: begin
                            uart_stopwatch[0] = 1'b1;  // r
                        end
                        8'h73: begin
                            uart_stopwatch[1] = 1'b1;  // s
                        end
                        8'h6D: begin
                            uart_stopwatch[2] = 1'b1;  // m
                        end
                        8'h63: begin
                            uart_stopwatch[3] = 1'b1;  // c
                        end
                        8'h31: begin
                            uart_stopwatch[5] = 1'b1;  // 1
                        end
                        8'h32: begin
                            uart_stopwatch[4] = 1'b1;  // 2
                        end
                        8'h4C: begin
                            uart_watch[0] = 1'b1;  // L
                        end
                        8'h52: begin
                            uart_watch[1] = 1'b1;  // R
                        end
                        8'h55: begin
                            uart_watch[2] = 1'b1;  // U
                        end
                        8'h44: begin
                            uart_watch[3] = 1'b1;  // D
                        end
                        8'h53: begin
                            uart_sensor[0] = 1'b1;  // S
                        end
                        8'h54: begin
                            uart_sensor[1] = 1'b1;  // T
                        end
                    endcase
                end
            end


            SLASH: begin
                if (!rx_empty) begin
                    rx_pop = 1'b1;
                    if (rx_data == 8'h67) begin
                        n_state = G;
                    end else begin
                        n_state = IDLE;
                    end
                end
            end
            G: begin
                if (!rx_empty) begin
                    rx_pop = 1'b1;

                    if (rx_data == 8'h65) begin
                        n_state = E;
                    end else begin
                        n_state = IDLE;
                    end
                end
            end
            E: begin
                if (!rx_empty) begin
                    rx_pop = 1'b1;

                    if (rx_data == 8'h74) begin
                        n_state = T;
                    end else begin
                        n_state = IDLE;
                    end
                end
            end
            T: begin
                if (!rx_empty) begin
                    rx_pop = 1'b1;

                    if (rx_data == 8'h20) begin
                        n_state = SPACE;
                    end else begin
                        n_state = IDLE;
                    end
                end
            end
            SPACE: begin
                if (!rx_empty) begin
                    rx_pop = 1'b1;
                    case (rx_data)
                        8'h77: begin
                            uart_get[0] = 1'b1;  // w
                        end
                        8'h73: begin
                            uart_get[1] = 1'b1;  // s
                        end
                        8'h68: begin
                            uart_get[2] = 1'b1;  // h
                        end
                        8'h74: begin
                            uart_get[3] = 1'b1;  // t
                        end
                        8'h64: begin
                            uart_get[4] = 1'b1;  // d
                        end
                    endcase
                    n_state = IDLE;
                end
            end
            default: begin
                n_state = IDLE;
            end
        endcase
    end

endmodule
