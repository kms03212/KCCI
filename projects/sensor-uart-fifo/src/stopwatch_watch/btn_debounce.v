`timescale 1ns / 1ps

module btn_debounce (
    input  clk,
    input  reset,
    input  i_btn,
    output o_btn
);

    reg [7:0] q_reg;  //8tab shift register SIPO
    wire debounce;
    reg edge_reg;
    reg[$clog2(50)-1:0] counter_reg;
    reg o_1mhz;
    // clock div:100MHz->1MHz
    always @(posedge clk, posedge reset) begin
        if(reset)begin
            counter_reg <= 0;
            o_1mhz<=0;
        end else begin
            counter_reg<=counter_reg+1;
            if (counter_reg==(50-1)) begin
                counter_reg <=0;
                o_1mhz<=~o_1mhz;
            end

        end
        
    end

    // 8bit shift register SIPO
    always @(posedge o_1mhz, posedge reset) begin
        if (reset) begin
            q_reg <= 8'h00;
        end else begin
            //q_reg <= {q_reg[6:0],i_btn};
            q_reg <= {i_btn, q_reg[7:1]};
        end
    end
    // 8bit input AND gate
    assign debounce = &q_reg;
    // 1clock delay by debounce
    always @(posedge clk, posedge reset) begin
        if (reset) edge_reg <= 1'b0;
        else begin
            edge_reg <= debounce;
        end
    end
    // edge detection
    assign o_btn = debounce & (~edge_reg);

endmodule

module btn_debounce_lap (
    input  clk,
    input  reset,
    input  i_btn,

    output reg o_short,
    output reg o_long
);

    reg [7:0] q_reg;  // 8bit shift register SIPO
    reg       edge_reg;
    wire      debounce;

    reg o_1mhz;
    reg [$clog2(50_000)-1:0] counter_reg;
    reg [$clog2(200_000_000)-1:0] sec2_counter;
    reg sec2_detection;


    always @(posedge clk, posedge reset) begin
        if (reset) begin
            counter_reg <= 0;
            o_1mhz      <= 1'b0;
        end else begin
            counter_reg <= counter_reg + 1'b1;

            if (counter_reg == 50_000 - 1) begin
                counter_reg <= 0;
                o_1mhz      <= ~o_1mhz;
            end
        end
    end


    always @(posedge o_1mhz, posedge reset) begin
        if (reset) begin
            q_reg <= 8'h00;
        end else begin
            q_reg <= {i_btn, q_reg[7:1]};
        end
    end


    assign debounce = &q_reg;


    always @(posedge clk, posedge reset) begin
        if (reset) begin
            edge_reg <= 1'b0;
        end else begin
            edge_reg <= debounce;
        end
    end

    always @(posedge clk, posedge reset) begin
        if (reset) begin
            sec2_counter   <= 0;
            sec2_detection <= 1'b0;
            o_short        <= 1'b0;
            o_long         <= 1'b0;
        end else begin
            o_short <= 1'b0;
            o_long  <= 1'b0;

            // 버튼이 눌려 있는 동안
            if (debounce) begin
                // 아직 2초 입력으로 판정되지 않은 경우
                if (!sec2_detection) begin
                    if (sec2_counter == 200_000_000 - 1) begin
                        o_long         <= 1'b1;
                        sec2_detection <= 1'b1;
                    end else begin
                        sec2_counter <= sec2_counter + 1'b1;
                    end
                end
            end

            // 버튼을 놓은 순간
            else if (edge_reg) begin
                // 2초 입력이 아니면 짧은 입력으로 판정
                if (!sec2_detection) begin
                    o_short <= 1'b1;
                end

                sec2_counter   <= 0;
                sec2_detection <= 1'b0;
            end
            else begin
                sec2_counter   <= 0;
                sec2_detection <= 1'b0;
            end
        end
    end

endmodule
