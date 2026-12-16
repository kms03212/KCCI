`timescale 1ns / 1ps

module control_unit_stopwatch (
    input clk,
    input reset,

    input i_run_stop,
    input i_clear,
    input i_mode,
    // Lap 전용 디바운스 모듈에서 발생
    input i_lap_short,
    input i_lap_long,

    output o_run_stop,
    output o_clear,
    output o_mode,
    output o_lap_mode,
    // 잠시 1클럭 동안 1이면 됨 
    output reg o_lap_save,
    output reg o_lap_clear
);

    parameter STOP = 2'd0, RUN = 2'd1, CLEAR = 2'd2, MODE = 2'd3;

    reg [1:0] c_state;
    reg [1:0] n_state;

    reg run_stop_reg, run_stop_next, clear_reg, clear_next, mode_reg, mode_next;

    // 0 : 현재 시간 표시
    // 1 : 저장된 Lap 시간 표시 ,한번 누를 때 마다 랩 모드냐 아니냐 해서 먹서로 표시
    reg lap_reg;
    reg lap_next;

    // 0 : 저장된 Lap 값이 없음
    // 1 : 저장된 Lap 값이 있음
    reg lap_valid_reg;
    reg lap_valid_next;

    assign o_run_stop = run_stop_reg;
    assign o_clear    = clear_reg;
    assign o_mode     = mode_reg;
    assign o_lap_mode = lap_reg;

    always @(posedge clk, posedge reset) begin
        if (reset) begin
            c_state       <= STOP;
            run_stop_reg  <= 1'b0;
            clear_reg     <= 1'b0;
            mode_reg      <= 1'b0;
            lap_reg       <= 1'b0;
            lap_valid_reg <= 1'b0;
        end else begin
            c_state       <= n_state;
            run_stop_reg  <= run_stop_next;
            clear_reg     <= clear_next;
            mode_reg      <= mode_next;
            lap_reg       <= lap_next;
            lap_valid_reg <= lap_valid_next;
        end
    end

    always @(*) begin
        n_state        = c_state;

        run_stop_next  = run_stop_reg;
        clear_next     = clear_reg;
        mode_next      = mode_reg;
        lap_next       = lap_reg;
        lap_valid_next = lap_valid_reg;

        o_lap_save     = 1'b0;
        o_lap_clear    = 1'b0;

        case (c_state)
            STOP: begin
                run_stop_next = 1'b0;
                clear_next    = 1'b0;

                if (i_clear) begin
                    n_state = CLEAR;
                end else if (i_lap_long) begin
                    o_lap_clear    = 1'b1;
                    lap_next       = 1'b0;
                    lap_valid_next = 1'b0;
                end else if (i_run_stop) begin
                    n_state = RUN;
                end else if (i_mode) begin
                    n_state = MODE;
                end else if (i_lap_short) begin
                    if (!lap_valid_reg) begin
                        o_lap_save     = 1'b1;
                        lap_valid_next = 1'b1;
                        lap_next       = 1'b1;
                    end else begin
                        lap_next = ~lap_reg;
                    end
                end
            end

            RUN: begin
                run_stop_next = 1'b1;
                clear_next    = 1'b0;
                if (i_clear) begin
                    n_state = CLEAR;
                end else if (i_lap_long) begin
                    o_lap_clear    = 1'b1;
                    lap_next       = 1'b0;
                    lap_valid_next = 1'b0;
                end else if (i_run_stop) begin
                    n_state = STOP;
                end else if (i_lap_short) begin
                    if (!lap_valid_reg) begin
                        o_lap_save     = 1'b1;
                        lap_valid_next = 1'b1;
                        lap_next       = 1'b1;
                    end else begin
                        lap_next = ~lap_reg;
                    end
                end
            end
            CLEAR: begin
                clear_next     = 1'b1;
                lap_next       = 1'b0;
                lap_valid_next = 1'b0;
                n_state        = STOP;
            end

            MODE: begin
                mode_next = ~mode_reg;
                n_state   = STOP;
            end
            default: begin
                n_state        = STOP;
                run_stop_next  = 1'b0;
                clear_next     = 1'b0;
                mode_next      = 1'b0;
                lap_next       = 1'b0;
                lap_valid_next = 1'b0;
            end
        endcase
    end

endmodule
