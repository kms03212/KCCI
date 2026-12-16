`timescale 1ns / 1ps

module sr04_controller (
    input            clk,
    input            reset,
    input            start,
    input            echo,
    output reg       trigger,
    output           done,
    output     [8:0] distance
);

    localparam [2:0] IDLE = 0, START = 1, WAIT = 2, COUNT = 3, DISTANCE = 4;
    reg [$clog2(58*400)-1:0] counter_reg, counter_next;
    reg [2:0] c_state, n_state;
    reg run_stop, clear;
    reg [8:0] distance_reg, distance_next;

    reg sync1, sync2;  // slack time negative > add synchronizer

    wire w_tick_us;

    assign done     = (c_state == DISTANCE);
    assign distance = distance_reg;
    //assign distance = 9'd123;

    tick_us U_TICK_US (
        .clk       (clk),
        .reset     (reset),
        .run_stop(run_stop),
        .clear     (clear),
        .o_tick_us (w_tick_us)
    );

    // state register
    // slack time = add synchronizer, auto counter
    always @(posedge clk, posedge reset) begin
        if (reset) begin
            c_state      <= IDLE;
            counter_reg  <= 0;
            distance_reg <= 0;
            sync1        <= 0;
            sync2        <= 0;
        end else begin
            c_state      <= n_state;
            counter_reg  <= counter_next;
            distance_reg <= distance_next;
            sync1        <= echo;
            sync2        <= sync1;
        end
    end

    // next state, output
    always @(*) begin
        n_state       = c_state;
        counter_next  = counter_reg;
        distance_next = distance_reg;
        run_stop      = 0;
        clear         = 0;
        trigger       = 0;
        case (c_state)
            IDLE: begin
                run_stop     = 0;
                clear        = 1;
                trigger      = 0;
                counter_next = 0;

                if (start) begin
                    n_state       = START;
                    counter_next  = 0;
                    distance_next = 0;
                end
            end
            START: begin
                run_stop = 1;
                clear    = 0;
                trigger  = 1;

                if (w_tick_us) begin
                    counter_next = counter_reg + 1;
                end

                if (counter_reg == 11) begin
                    n_state      = WAIT;
                    counter_next = 0;
                end
            end
            WAIT: begin
                run_stop     = 0;
                clear        = 1;
                trigger      = 0;
                counter_next = 0;

                if (sync2) begin
                    n_state = COUNT;
                end
            end
            COUNT: begin
                run_stop = 1;
                clear    = 0;
                trigger  = 0;

                if (sync2) begin
                    if (w_tick_us) begin
                        if (counter_reg == 57) begin
                            counter_next  = 0;
                            distance_next = distance_reg + 1;
                        end else begin
                            counter_next = counter_reg + 1;
                        end
                    end
                end else begin
                    n_state = DISTANCE;
                end
            end
            DISTANCE: begin
                run_stop = 0;
                clear    = 1;
                trigger  = 0;
                n_state = IDLE;
            end
        endcase
    end

endmodule
