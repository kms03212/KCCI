`include "uvm_macros.svh"
import uvm_pkg::*;


//============================================================
// 0. Interface
//============================================================
interface fifo_if (
    input clk
);

    logic       rst_n;
    logic       push;
    logic       pop;
    logic [7:0] wdata;

    logic [7:0] rdata;
    logic       full;
    logic       empty;


    // Driver Clocking Block
    clocking drv_cb @(posedge clk);
        default input #1step output #1;

        output rst_n;
        output push;
        output pop;
        output wdata;
    endclocking


    // Monitor Clocking Block
    clocking mon_cb @(posedge clk);
        default input #1step;

        input rst_n;
        input push;
        input pop;
        input wdata;

        input rdata;
        input full;
        input empty;
    endclocking

endinterface



//============================================================
// 1. Sequence Item
//============================================================
class fifo_seq_item extends uvm_sequence_item;

    rand bit       push;
    rand bit       pop;
    rand bit [7:0] wdata;

    bit            rst_n;
    bit      [7:0] rdata;
    bit            full;
    bit            empty;


    //--------------------------------------------------------
    // VCS 사용 시 사용 가능
    // Vivado/XSim 2020.2에서는 문제 발생 가능성이 있어 주석 처리
    //--------------------------------------------------------
    /*
    constraint c_push_pop {
        {push, pop} dist {
            2'b00 := 1,
            2'b01 := 4,
            2'b10 := 4,
            2'b11 := 1
        };
    }
    */


    `uvm_object_utils_begin(fifo_seq_item)
        `uvm_field_int(push,  UVM_DEFAULT)
        `uvm_field_int(pop,   UVM_DEFAULT)
        `uvm_field_int(wdata, UVM_DEFAULT)
        `uvm_field_int(rst_n, UVM_DEFAULT)
        `uvm_field_int(rdata, UVM_DEFAULT)
        `uvm_field_int(full,  UVM_DEFAULT)
        `uvm_field_int(empty, UVM_DEFAULT)
    `uvm_object_utils_end


    function new(string name = "fifo_seq_item");
        super.new(name);
    endfunction


    virtual function string c2string();

        return $sformatf(
            "rst_n=%b, push=%b, pop=%b, wdata=%d, rdata=%d, full=%b, empty=%b",
            rst_n,
            push,
            pop,
            wdata,
            rdata,
            full,
            empty
        );

    endfunction

endclass



//============================================================
// 2-1. Reset Sequence
//============================================================
class fifo_reset_sequence extends uvm_sequence #(fifo_seq_item);

    `uvm_object_utils(fifo_reset_sequence)


    function new(string name = "fifo_reset_sequence");
        super.new(name);
    endfunction


    virtual task body();

        repeat (5) begin

            fifo_seq_item f_item;

            f_item =
                fifo_seq_item::type_id::create("f_item");

            start_item(f_item);

            f_item.rst_n = 0;
            f_item.push  = 0;
            f_item.pop   = 0;
            f_item.wdata = 0;

            finish_item(f_item);

        end

    endtask

endclass



//============================================================
// 2-2. Full Sequence
// Depth = 16
//
// 16회 Push : FIFO를 Full 상태까지 채움
// 추가 16회 Push : Full 상태에서 Push 차단 확인
//============================================================
class fifo_full_sequence extends uvm_sequence #(fifo_seq_item);

    `uvm_object_utils(fifo_full_sequence)


    function new(string name = "fifo_full_sequence");
        super.new(name);
    endfunction


    virtual task body();


        //----------------------------------------------------
        // FIFO Full 생성
        //----------------------------------------------------
        repeat (16) begin

            fifo_seq_item f_item;

            f_item =
                fifo_seq_item::type_id::create("f_item");

            start_item(f_item);

            assert(f_item.randomize());

            f_item.rst_n = 1;
            f_item.push  = 1;
            f_item.pop   = 0;

            finish_item(f_item);

        end


        //----------------------------------------------------
        // Full 상태에서 추가 Push
        //----------------------------------------------------
        repeat (16) begin

            fifo_seq_item f_item;

            f_item =
                fifo_seq_item::type_id::create("f_item");

            start_item(f_item);

            assert(f_item.randomize());

            f_item.rst_n = 1;
            f_item.push  = 1;
            f_item.pop   = 0;

            finish_item(f_item);

        end

    endtask

endclass



//============================================================
// 2-3. Empty Sequence
//
// Full 상태에서 시작
//
// 16회 Pop : FIFO를 Empty 상태까지 비움
// 추가 16회 Pop : Empty 상태에서 Pop 차단 확인
//============================================================
class fifo_empty_sequence extends uvm_sequence #(fifo_seq_item);

    `uvm_object_utils(fifo_empty_sequence)


    function new(string name = "fifo_empty_sequence");
        super.new(name);
    endfunction


    virtual task body();


        //----------------------------------------------------
        // FIFO Empty 생성
        //----------------------------------------------------
        repeat (16) begin

            fifo_seq_item f_item;

            f_item =
                fifo_seq_item::type_id::create("f_item");

            start_item(f_item);

            assert(f_item.randomize());

            f_item.rst_n = 1;
            f_item.push  = 0;
            f_item.pop   = 1;

            finish_item(f_item);

        end


        //----------------------------------------------------
        // Empty 상태에서 추가 Pop
        //----------------------------------------------------
        repeat (16) begin

            fifo_seq_item f_item;

            f_item =
                fifo_seq_item::type_id::create("f_item");

            start_item(f_item);

            assert(f_item.randomize());

            f_item.rst_n = 1;
            f_item.push  = 0;
            f_item.pop   = 1;

            finish_item(f_item);

        end

    endtask

endclass



//============================================================
// 2-4. Concurrent Sequence
// Push = 1, Pop = 1
//============================================================
class fifo_concurrent_sequence
    extends uvm_sequence #(fifo_seq_item);

    `uvm_object_utils(fifo_concurrent_sequence)


    function new(
        string name = "fifo_concurrent_sequence"
    );

        super.new(name);

    endfunction


    virtual task body();

        repeat (5) begin

            fifo_seq_item f_item;

            f_item =
                fifo_seq_item::type_id::create("f_item");

            start_item(f_item);

            assert(f_item.randomize());

            f_item.rst_n = 1;
            f_item.push  = 1;
            f_item.pop   = 1;

            finish_item(f_item);

        end

    endtask

endclass



//============================================================
// 2-5. Normal Random Sequence
// 일단 1200회 유지
// 새 Coverage 결과 확인 후 반복 횟수 결정
//============================================================
class fifo_normal_sequence
    extends uvm_sequence #(fifo_seq_item);

    `uvm_object_utils(fifo_normal_sequence)


    function new(
        string name = "fifo_normal_sequence"
    );

        super.new(name);

    endfunction


    virtual task body();

        repeat (5000) begin

            fifo_seq_item f_item;

            f_item =
                fifo_seq_item::type_id::create("f_item");

            start_item(f_item);

            assert(f_item.randomize());

            f_item.rst_n = 1;

            finish_item(f_item);

        end

    endtask

endclass



//============================================================
// 3. Driver
//============================================================
class fifo_driver extends uvm_driver #(fifo_seq_item);

    `uvm_component_utils(fifo_driver)


    virtual fifo_if f_if;

    fifo_seq_item f_item;


    function new(
        string name = "fifo_drv",
        uvm_component c = null
    );

        super.new(name, c);

    endfunction



    virtual function void build_phase(
        uvm_phase phase
    );

        super.build_phase(phase);


        if(
            !uvm_config_db#(
                virtual fifo_if
            )::get(
                this,
                "",
                "f_if",
                f_if
            )
        ) begin

            `uvm_fatal(
                get_name(),
                "unable to access fifo interface"
            )

        end

    endfunction



    virtual task pre_set();

        f_if.drv_cb.rst_n <= 1'b0;
        f_if.drv_cb.push  <= 1'b0;
        f_if.drv_cb.pop   <= 1'b0;
        f_if.drv_cb.wdata <= 8'b0;

        @(f_if.drv_cb);

    endtask



    virtual task run_phase(
        uvm_phase phase
    );

        super.run_phase(phase);


        forever begin

            seq_item_port.get_next_item(f_item);


            @(f_if.drv_cb);


            f_if.drv_cb.rst_n <= f_item.rst_n;
            f_if.drv_cb.push  <= f_item.push;
            f_if.drv_cb.pop   <= f_item.pop;
            f_if.drv_cb.wdata <= f_item.wdata;


            seq_item_port.item_done();

        end

    endtask

endclass



//============================================================
// 4. Monitor
//============================================================
class fifo_monitor extends uvm_monitor;

    `uvm_component_utils(fifo_monitor)


    virtual fifo_if f_if;

    fifo_seq_item f_item;


    uvm_analysis_port #(fifo_seq_item) send;


    function new(
        string name = "fifo_mon",
        uvm_component c = null
    );

        super.new(name, c);

    endfunction



    virtual function void build_phase(
        uvm_phase phase
    );

        super.build_phase(phase);


        if(
            !uvm_config_db#(
                virtual fifo_if
            )::get(
                this,
                "",
                "f_if",
                f_if
            )
        ) begin

            `uvm_fatal(
                get_name(),
                "unable to access fifo interface"
            )

        end


        send = new("send", this);

    endfunction



    virtual task run_phase(
        uvm_phase phase
    );

        super.run_phase(phase);


        forever begin

            f_item =
                fifo_seq_item::type_id::create(
                    "fifo_seq_item",
                    this
                );


            @(f_if.mon_cb);


            f_item.rst_n =
                f_if.mon_cb.rst_n;

            f_item.push =
                f_if.mon_cb.push;

            f_item.pop =
                f_if.mon_cb.pop;

            f_item.wdata =
                f_if.mon_cb.wdata;


            f_item.rdata =
                f_if.mon_cb.rdata;

            f_item.full =
                f_if.mon_cb.full;

            f_item.empty =
                f_if.mon_cb.empty;


            send.write(f_item);

        end

    endtask

endclass



//============================================================
// 5. Agent
//============================================================
class fifo_agent extends uvm_agent;

    `uvm_component_utils(fifo_agent)


    fifo_driver drv;

    fifo_monitor mon;

    uvm_sequencer #(fifo_seq_item) sqr;


    function new(
        string name = "fifo_agt",
        uvm_component c = null
    );

        super.new(name, c);

    endfunction



    virtual function void build_phase(
        uvm_phase phase
    );

        super.build_phase(phase);


        drv =
            fifo_driver::type_id::create(
                "drv",
                this
            );


        mon =
            fifo_monitor::type_id::create(
                "mon",
                this
            );


        sqr =
            uvm_sequencer#(
                fifo_seq_item
            )::type_id::create(
                "sqr",
                this
            );

    endfunction



    virtual function void connect_phase(
        uvm_phase phase
    );

        super.connect_phase(phase);


        drv.seq_item_port.connect(
            sqr.seq_item_export
        );

    endfunction

endclass



//============================================================
// 6. Scoreboard
//
// Expected FIFO
// Data Width = 8 bit
// Depth      = 16
//============================================================
class fifo_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(fifo_scoreboard)


    uvm_analysis_imp #(
        fifo_seq_item,
        fifo_scoreboard
    ) recv;


    //--------------------------------------------------------
    // Expected FIFO : Depth 16
    //--------------------------------------------------------
    bit [7:0] expected_fifo [0:15];


    int wr_ptr = 0;
    int rd_ptr = 0;
    int count  = 0;


    int pass_cnt = 0;
    int fail_cnt = 0;
    int skip_cnt = 0;



    function new(
        string name = "fifo_scb",
        uvm_component c = null
    );

        super.new(name, c);

    endfunction



    virtual function void build_phase(
        uvm_phase phase
    );

        super.build_phase(phase);


        recv = new("recv", this);

    endfunction



    virtual function void write(
        fifo_seq_item f_item
    );


        `uvm_info(
            get_type_name(),
            f_item.c2string(),
            UVM_HIGH
        )


        //----------------------------------------------------
        // Reset
        //----------------------------------------------------
        if(!f_item.rst_n) begin

            wr_ptr = 0;
            rd_ptr = 0;
            count  = 0;

            skip_cnt++;

        end


        else begin


            //------------------------------------------------
            // FULL 비교
            //------------------------------------------------
            if(count == 16) begin

                if(f_item.full == 1'b1) begin

                    `uvm_info(
                        get_type_name(),
                        $sformatf(
                            "PASS !! full:%b",
                            f_item.full
                        ),
                        UVM_HIGH
                    )

                    pass_cnt++;

                end

                else begin

                    `uvm_error(
                        get_type_name(),
                        $sformatf(
                            "FAIL !! expect full:1, full:%b",
                            f_item.full
                        )
                    )

                    fail_cnt++;

                end

            end


            else begin

                if(f_item.full == 1'b0) begin

                    pass_cnt++;

                end

                else begin

                    `uvm_error(
                        get_type_name(),
                        $sformatf(
                            "FAIL !! expect full:0, full:%b",
                            f_item.full
                        )
                    )

                    fail_cnt++;

                end

            end



            //------------------------------------------------
            // EMPTY 비교
            //------------------------------------------------
            if(count == 0) begin

                if(f_item.empty == 1'b1) begin

                    `uvm_info(
                        get_type_name(),
                        $sformatf(
                            "PASS !! empty:%b",
                            f_item.empty
                        ),
                        UVM_HIGH
                    )

                    pass_cnt++;

                end

                else begin

                    `uvm_error(
                        get_type_name(),
                        $sformatf(
                            "FAIL !! expect empty:1, empty:%b",
                            f_item.empty
                        )
                    )

                    fail_cnt++;

                end

            end


            else begin

                if(f_item.empty == 1'b0) begin

                    pass_cnt++;

                end

                else begin

                    `uvm_error(
                        get_type_name(),
                        $sformatf(
                            "FAIL !! expect empty:0, empty:%b",
                            f_item.empty
                        )
                    )

                    fail_cnt++;

                end

            end



            //------------------------------------------------
            // POP
            //------------------------------------------------
            if(
                f_item.pop &&
                !f_item.empty
            ) begin


                if(
                    expected_fifo[rd_ptr]
                    ==
                    f_item.rdata
                ) begin

                    `uvm_info(
                        get_type_name(),
                        $sformatf(
                            "PASS !! expect:%d, rdata:%d",
                            expected_fifo[rd_ptr],
                            f_item.rdata
                        ),
                        UVM_HIGH
                    )

                    pass_cnt++;

                end


                else begin

                    `uvm_error(
                        get_type_name(),
                        $sformatf(
                            "FAIL !! expect:%d, rdata:%d",
                            expected_fifo[rd_ptr],
                            f_item.rdata
                        )
                    )

                    fail_cnt++;

                end


                rd_ptr = rd_ptr + 1;


                if(rd_ptr == 16)
                    rd_ptr = 0;


                count = count - 1;

            end



            //------------------------------------------------
            // PUSH
            //------------------------------------------------
            if(
                f_item.push &&
                !f_item.full
            ) begin


                expected_fifo[wr_ptr] =
                    f_item.wdata;


                wr_ptr = wr_ptr + 1;


                if(wr_ptr == 16)
                    wr_ptr = 0;


                count = count + 1;

            end

        end

    endfunction



    //--------------------------------------------------------
    // Report
    //--------------------------------------------------------
    virtual function void report_phase(
        uvm_phase phase
    );

        super.report_phase(phase);


        `uvm_info(
            "SCB",
            "**** Scoreboard Report ****",
            UVM_NONE
        )


        `uvm_info(
            "SCB",
            $sformatf(
                "Result Pass : %0d",
                pass_cnt
            ),
            UVM_NONE
        )


        `uvm_info(
            "SCB",
            $sformatf(
                "Result Fail : %0d",
                fail_cnt
            ),
            UVM_NONE
        )


        `uvm_info(
            "SCB",
            $sformatf(
                "Result Skip : %0d",
                skip_cnt
            ),
            UVM_NONE
        )

    endfunction

endclass



//============================================================
// 7. Coverage
//
// 기존 단순 Coverage
//
// push
// pop
// full
// empty
//
// 개별 0/1 발생 여부 확인 방식 제거
//
//
// 수정 Coverage
//
// Operation
// FIFO State
// Operation × State
// Valid Write Data
// Valid Read Data
//============================================================
class fifo_coverage
    extends uvm_subscriber #(fifo_seq_item);

    `uvm_component_utils(fifo_coverage)


    fifo_seq_item f_item;



    covergroup fifo_cg;


        //----------------------------------------------------
        // Operation Coverage
        //
        // {push,pop}
        //
        // 00 : Idle
        // 01 : Pop
        // 10 : Push
        // 11 : Concurrent
        //----------------------------------------------------
        cp_op :
        coverpoint {
            f_item.push,
            f_item.pop
        } {

            bins idle =
                {2'b00};

            bins pop_only =
                {2'b01};

            bins push_only =
                {2'b10};

            bins concurrent =
                {2'b11};

        }



        //----------------------------------------------------
        // FIFO State Coverage
        //
        // {full,empty}
        //
        // 00 : Normal
        // 01 : Empty
        // 10 : Full
        // 11 : Invalid
        //----------------------------------------------------
        cp_state :
        coverpoint {
            f_item.full,
            f_item.empty
        } {

            bins normal =
                {2'b00};

            bins empty =
                {2'b01};

            bins full =
                {2'b10};


            illegal_bins invalid =
                {2'b11};

        }



        //----------------------------------------------------
        // Write Data Coverage
        //
        // 실제 Write 가능한 경우에만 Sampling
        //----------------------------------------------------
        cp_wdata :
        coverpoint f_item.wdata
        iff (
            f_item.push &&
            !f_item.full
        ) {

            bins value[] =
                {[8'h00:8'hFF]};

        }



        //----------------------------------------------------
        // Read Data Coverage
        //
        // 실제 Pop 가능한 경우에만 Sampling
        //----------------------------------------------------
        cp_rdata :
        coverpoint f_item.rdata
        iff (
            f_item.pop &&
            !f_item.empty
        ) {

            bins value[] =
                {[8'h00:8'hFF]};

        }



        //----------------------------------------------------
        // 핵심 Cross Coverage
        //
        // FIFO State별 Operation 발생 여부
        //----------------------------------------------------
        cx_op_state :
        cross cp_op, cp_state;


    endgroup



    function new(
        string name = "fifo_cov",
        uvm_component c = null
    );

        super.new(name, c);

        fifo_cg = new();

    endfunction



    virtual function void write(
        fifo_seq_item t
    );

        f_item = t;

        fifo_cg.sample();

    endfunction



    //--------------------------------------------------------
    // Coverage Report
    //--------------------------------------------------------
    virtual function void report_phase(
        uvm_phase phase
    );

        super.report_phase(phase);


        `uvm_info(
            "COV",
            "**** Coverage Report ****",
            UVM_NONE
        )


        `uvm_info(
            "COV",
            $sformatf(
                "Overall         = %0.2f %%",
                fifo_cg.get_coverage()
            ),
            UVM_NONE
        )


        `uvm_info(
            "COV",
            $sformatf(
                "Operation       = %0.2f %%",
                fifo_cg.cp_op.get_coverage()
            ),
            UVM_NONE
        )


        `uvm_info(
            "COV",
            $sformatf(
                "State           = %0.2f %%",
                fifo_cg.cp_state.get_coverage()
            ),
            UVM_NONE
        )


        `uvm_info(
            "COV",
            $sformatf(
                "wdata           = %0.2f %%",
                fifo_cg.cp_wdata.get_coverage()
            ),
            UVM_NONE
        )


        `uvm_info(
            "COV",
            $sformatf(
                "rdata           = %0.2f %%",
                fifo_cg.cp_rdata.get_coverage()
            ),
            UVM_NONE
        )


        `uvm_info(
            "COV",
            $sformatf(
                "Operation/State = %0.2f %%",
                fifo_cg.cx_op_state.get_coverage()
            ),
            UVM_NONE
        )

    endfunction

endclass



//============================================================
// 8. Environment
//============================================================
class fifo_environment extends uvm_env;

    `uvm_component_utils(fifo_environment)


    fifo_agent      agt;
    fifo_scoreboard scb;
    fifo_coverage   cov;



    function new(
        string name = "fifo_env",
        uvm_component c = null
    );

        super.new(name, c);

    endfunction



    virtual function void build_phase(
        uvm_phase phase
    );

        super.build_phase(phase);


        agt =
            fifo_agent::type_id::create(
                "agt",
                this
            );


        scb =
            fifo_scoreboard::type_id::create(
                "scb",
                this
            );


        cov =
            fifo_coverage::type_id::create(
                "cov",
                this
            );

    endfunction



    virtual function void connect_phase(
        uvm_phase phase
    );

        super.connect_phase(phase);


        // Monitor → Scoreboard
        agt.mon.send.connect(
            scb.recv
        );


        // Monitor → Coverage
        agt.mon.send.connect(
            cov.analysis_export
        );

    endfunction

endclass



//============================================================
// 9. Test
//============================================================
class fifo_test extends uvm_test;

    `uvm_component_utils(fifo_test)


    fifo_reset_sequence
        seq_reset;

    fifo_full_sequence
        seq_full;

    fifo_empty_sequence
        seq_empty;

    fifo_concurrent_sequence
        seq_concurrent;

    fifo_normal_sequence
        seq_normal;


    fifo_environment env;



    function new(
        string name = "fifo_test",
        uvm_component c = null
    );

        super.new(name, c);

    endfunction



    virtual function void build_phase(
        uvm_phase phase
    );

        super.build_phase(phase);


        seq_reset =
            fifo_reset_sequence::
            type_id::create(
                "seq_reset",
                this
            );


        seq_full =
            fifo_full_sequence::
            type_id::create(
                "seq_full",
                this
            );


        seq_empty =
            fifo_empty_sequence::
            type_id::create(
                "seq_empty",
                this
            );


        seq_concurrent =
            fifo_concurrent_sequence::
            type_id::create(
                "seq_concurrent",
                this
            );


        seq_normal =
            fifo_normal_sequence::
            type_id::create(
                "seq_normal",
                this
            );


        env =
            fifo_environment::
            type_id::create(
                "env",
                this
            );

    endfunction



    virtual task run_phase(
        uvm_phase phase
    );

        super.run_phase(phase);


        phase.raise_objection(this);


        //----------------------------------------------------
        // Verification Sequence
        //----------------------------------------------------
        seq_reset.start(
            env.agt.sqr
        );

        seq_full.start(
            env.agt.sqr
        );

        seq_empty.start(
            env.agt.sqr
        );

        seq_concurrent.start(
            env.agt.sqr
        );

        seq_normal.start(
            env.agt.sqr
        );


        repeat(2)
            @(posedge env.agt.drv.f_if.clk);


        phase.drop_objection(this);

    endtask

endclass



//============================================================
// 10. Testbench Top
//============================================================
module tb_fifo_uvm ();


    logic clk = 0;


    always #5
        clk = ~clk;



    fifo_if f_if (
        clk
    );



    fifo dut (

        .clk   (clk),

        .rst_n (f_if.rst_n),

        .push  (f_if.push),

        .pop   (f_if.pop),

        .wdata (f_if.wdata),

        .rdata (f_if.rdata),

        .full  (f_if.full),

        .empty (f_if.empty)

    );



    //--------------------------------------------------------
    // VCS + Verdi 사용 시 활성화
    //
    // Vivado/XSim에서는 주석 상태 유지
    //--------------------------------------------------------
    /*
    initial begin

        $fsdbDumpfile(
            "wave.fsdb"
        );

        $fsdbDumpvars(
            0,
            tb_fifo_uvm
        );

    end
    */



    initial begin

        uvm_config_db#(
            virtual fifo_if
        )::set(
            null,
            "*",
            "f_if",
            f_if
        );


        run_test(
            "fifo_test"
        );

    end


endmodule