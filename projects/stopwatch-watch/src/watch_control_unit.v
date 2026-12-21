
`timescale 1ns / 1ps

module watch_control_unit (
    input        clk,
    input        reset,
    input        i_btn_L,
    input        i_btn_R,
    input        i_btn_U,
    input        i_btn_D,
    input        i_display_mode,
    output reg [2:0] o_select_digit,
    output            o_up,
    output            o_down
);

    parameter MSEC_1  = 3'b000,
              MSEC_10 = 3'b001,
              SEC_1   = 3'b010,
              SEC_10  = 3'b011,
              MIN_1   = 3'b100,
              MIN_10  = 3'b101,
              HOUR_1  = 3'b110,
              HOUR_10 = 3'b111;

    reg [2:0] c_state;
    reg [2:0] n_state;

    assign o_up   = i_btn_U;
    assign o_down = i_btn_D;

    always @(posedge clk, posedge reset) begin
        if (reset)
            c_state <= MSEC_1;
        else
            c_state <= n_state;
    end

    always @(*) begin
        n_state = c_state;

        if (i_display_mode == 1'b0) begin
            case (c_state)
                MSEC_1: begin
                    if (i_btn_L)
                        n_state = MSEC_10;
                    else if (i_btn_R)
                        n_state = SEC_10;
                end

                MSEC_10: begin
                    if (i_btn_L)
                        n_state = SEC_1;
                    else if (i_btn_R)
                        n_state = MSEC_1;
                end

                SEC_1: begin
                    if (i_btn_L)
                        n_state = SEC_10;
                    else if (i_btn_R)
                        n_state = MSEC_10;
                end

                SEC_10: begin
                    if (i_btn_L)
                        n_state = MSEC_1;
                    else if (i_btn_R)
                        n_state = SEC_1;
                end

                default:
                    n_state = MSEC_1;
            endcase
        end
        else begin
            case (c_state)
                MIN_1: begin
                    if (i_btn_L)
                        n_state = MIN_10;
                    else if (i_btn_R)
                        n_state = HOUR_10;
                end

                MIN_10: begin
                    if (i_btn_L)
                        n_state = HOUR_1;
                    else if (i_btn_R)
                        n_state = MIN_1;
                end

                HOUR_1: begin
                    if (i_btn_L)
                        n_state = HOUR_10;
                    else if (i_btn_R)
                        n_state = MIN_10;
                end

                HOUR_10: begin
                    if (i_btn_L)
                        n_state = MIN_1;
                    else if (i_btn_R)
                        n_state = HOUR_1;
                end

                default:
                    n_state = MIN_1;
            endcase
        end
    end

    always @(*) begin
        case (c_state)
            MSEC_1:  o_select_digit = 3'b000;
            MSEC_10: o_select_digit = 3'b001;
            SEC_1:   o_select_digit = 3'b010;
            SEC_10:  o_select_digit = 3'b011;
            MIN_1:   o_select_digit = 3'b100;
            MIN_10:  o_select_digit = 3'b101;
            HOUR_1:  o_select_digit = 3'b110;
            HOUR_10: o_select_digit = 3'b111;
            default: o_select_digit = 3'b000;
        endcase
    end

endmodule