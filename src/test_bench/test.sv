/*class test extends uvm_test;
    `uvm_component_utils(test)

    environment env;
    write_seq wr_seq;
    read_seq  rd_seq;


    function new(string name = "test", uvm_component parent);
        super.new(name, parent);
    endfunction


    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        env = environment::type_id::create("env", this);
    endfunction


    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);

        uvm_top.print_topology();
    endfunction

	task run_phase(uvm_phase phase);

    phase.raise_objection(this);

    //=========================================================
    // WRITE + READ IN PARALLEL
    //=========================================================

    fork

        begin
            wr_seq = write_parallel_demo_seq::type_id::create("wr_parallel");
            wr_seq.start(env.a.wr_sqrh);
        end

        begin
            rd_seq = read_parallel_demo_check_seq::type_id::create("rd_parallel");
            rd_seq.start(env.a.rd_sqrh);
        end

    join


    //=========================================================
    // Remaining WRITE sequences
    //=========================================================

    wr_seq = write_normal_seq::type_id::create("wr_normal");
    wr_seq.start(env.a.wr_sqrh);

    wr_seq = write_wo_region_seq::type_id::create("wr_wo_region");
    wr_seq.start(env.a.wr_sqrh);

    wr_seq = write_reserved_seq::type_id::create("wr_reserved");
    wr_seq.start(env.a.wr_sqrh);

    wr_seq = write_ro_seq::type_id::create("wr_ro");
    wr_seq.start(env.a.wr_sqrh);

    wr_seq = write_unaligned_seq::type_id::create("wr_unaligned");
    wr_seq.start(env.a.wr_sqrh);

    wr_seq = write_outrange_seq::type_id::create("wr_outrange");
    wr_seq.start(env.a.wr_sqrh);

    wr_seq = write_partial_byte_seq::type_id::create("wr_partial");
    wr_seq.start(env.a.wr_sqrh);

    wr_seq = write_zero_strobe_seq::type_id::create("wr_zero_strobe");
    wr_seq.start(env.a.wr_sqrh);

    wr_seq = write_last_normal_seq::type_id::create("wr_last_normal");
    wr_seq.start(env.a.wr_sqrh);

    wr_seq = write_first_addr_seq::type_id::create("wr_first_addr");
    wr_seq.start(env.a.wr_sqrh);

    wr_seq = write_boundary_unaligned_seq::type_id::create("wr_boundary");
    wr_seq.start(env.a.wr_sqrh);

    wr_seq = write_exact_boundary_seq::type_id::create("wr_exact_boundary");
    wr_seq.start(env.a.wr_sqrh);


    //=========================================================
    // Remaining READ sequences
    //=========================================================

    rd_seq = read_normal_seq::type_id::create("rd_normal");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_ro_seq::type_id::create("rd_ro");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_wo_seq::type_id::create("rd_wo");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_unaligned_seq::type_id::create("rd_unaligned");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_outrange_seq::type_id::create("rd_outrange");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_reserved_seq::type_id::create("rd_reserved");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_partial_byte_seq::type_id::create("rd_partial");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_zero_strobe_seq::type_id::create("rd_zero_strobe");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_last_normal_seq::type_id::create("rd_last_normal");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_first_addr_seq::type_id::create("rd_first_addr");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_boundary_unaligned_seq::type_id::create("rd_boundary");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_exact_boundary_seq::type_id::create("rd_exact_boundary");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_never_written_seq::type_id::create("rd_never_written");
    rd_seq.start(env.a.rd_sqrh);


    //=========================================================
    // Additional WRITE tests
    //=========================================================

    wr_seq = write_ro_word11_seq::type_id::create("wr_ro_word11");
    wr_seq.start(env.a.wr_sqrh);

    wr_seq = write_ro_word12_seq::type_id::create("wr_ro_word12");
    wr_seq.start(env.a.wr_sqrh);

    wr_seq = write_normal_word1_seq::type_id::create("wr_normal_word1");
    wr_seq.start(env.a.wr_sqrh);

    wr_seq = write_normal_word7_seq::type_id::create("wr_normal_word7");
    wr_seq.start(env.a.wr_sqrh);

    wr_seq = write_normal_word8_seq::type_id::create("wr_normal_word8");
    wr_seq.start(env.a.wr_sqrh);
  /*  wr_seq = write_addr_after_data_seq::type_id::create("wr_data_first");
    wr_seq.start(env.a.wr_sqrh);
   wr_seq = write_same_cycle_seq::type_id::create("wr_same_cycle");
   wr_seq.start(env.a.wr_sqrh);


    //=========================================================
    // Additional READ tests
    //=========================================================

    rd_seq = read_ro_word11_seq::type_id::create("rd_ro_word11");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_ro_word12_seq::type_id::create("rd_ro_word12");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_wo_word14_seq::type_id::create("rd_wo_word14");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_normal_word1_seq::type_id::create("rd_normal_word1");
    rd_seq.start(env.a.rd_sqrh);

    rd_seq = read_normal_word7_seq::type_id::create("rd_normal_word7");
    rd_seq.start(env.a.rd_sqrh);


    phase.drop_objection(this);

endtask
endclass*/
`timescale 1ns/1ps
class test extends uvm_test;
    `uvm_component_utils(test)

    environment env;
    write_seq wr_seq;
    read_seq  rd_seq;

    localparam realtime SEQ_TIMEOUT_NS = 50000ns;

    function new(string name = "test", uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = environment::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        uvm_top.print_topology();
    endfunction

    task automatic run_seq(uvm_sequence_base seq, uvm_sequencer_base sqr, string label);
        fork
            begin
                seq.start(sqr);
            end
            begin
                #(SEQ_TIMEOUT_NS);
                `uvm_error("SEQ_TIMEOUT",
                    $sformatf("%s did not complete within %0t -- aborting it and moving to the next sequence instead of hanging",
                              label, SEQ_TIMEOUT_NS))
            end
        join_any
        disable fork;
    endtask

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);

        fork
            begin
                wr_seq = write_parallel_demo_seq::type_id::create("wr_parallel");
                run_seq(wr_seq, env.a.wr_sqrh, "wr_parallel");
            end
            begin
                rd_seq = read_parallel_demo_check_seq::type_id::create("rd_parallel");
                run_seq(rd_seq, env.a.rd_sqrh, "rd_parallel");
            end
        join

        wr_seq = write_normal_seq::type_id::create("wr_normal");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_normal");

        wr_seq = write_wo_region_seq::type_id::create("wr_wo_region");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_wo_region");

        wr_seq = write_reserved_seq::type_id::create("wr_reserved");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_reserved");

        wr_seq = write_ro_seq::type_id::create("wr_ro");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_ro");

        wr_seq = write_unaligned_seq::type_id::create("wr_unaligned");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_unaligned");

        wr_seq = write_outrange_seq::type_id::create("wr_outrange");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_outrange");

        wr_seq = write_partial_byte_seq::type_id::create("wr_partial");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_partial");

        wr_seq = write_zero_strobe_seq::type_id::create("wr_zero_strobe");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_zero_strobe");

        wr_seq = write_last_normal_seq::type_id::create("wr_last_normal");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_last_normal");

        wr_seq = write_first_addr_seq::type_id::create("wr_first_addr");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_first_addr");

        wr_seq = write_boundary_unaligned_seq::type_id::create("wr_boundary");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_boundary");

        wr_seq = write_exact_boundary_seq::type_id::create("wr_exact_boundary");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_exact_boundary");

        //=========================================================
        // Core directed READ sequences
        //=========================================================
        rd_seq = read_normal_seq::type_id::create("rd_normal");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_normal");

        rd_seq = read_ro_seq::type_id::create("rd_ro");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_ro");

        rd_seq = read_wo_seq::type_id::create("rd_wo");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_wo");

        rd_seq = read_unaligned_seq::type_id::create("rd_unaligned");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_unaligned");

        rd_seq = read_outrange_seq::type_id::create("rd_outrange");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_outrange");

        rd_seq = read_reserved_seq::type_id::create("rd_reserved");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_reserved");

        rd_seq = read_partial_byte_seq::type_id::create("rd_partial");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_partial");

        rd_seq = read_zero_strobe_seq::type_id::create("rd_zero_strobe");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_zero_strobe");

        rd_seq = read_last_normal_seq::type_id::create("rd_last_normal");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_last_normal");

        rd_seq = read_first_addr_seq::type_id::create("rd_first_addr");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_first_addr");

        rd_seq = read_boundary_unaligned_seq::type_id::create("rd_boundary");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_boundary");

        rd_seq = read_exact_boundary_seq::type_id::create("rd_exact_boundary");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_exact_boundary");

        rd_seq = read_never_written_seq::type_id::create("rd_never_written");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_never_written");

        //=========================================================
        // Additional WRITE tests (boundary words)
        //=========================================================
        wr_seq = write_ro_word11_seq::type_id::create("wr_ro_word11");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_ro_word11");

        wr_seq = write_ro_word12_seq::type_id::create("wr_ro_word12");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_ro_word12");

        wr_seq = write_normal_word1_seq::type_id::create("wr_normal_word1");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_normal_word1");

        wr_seq = write_normal_word7_seq::type_id::create("wr_normal_word7");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_normal_word7");

        wr_seq = write_normal_word8_seq::type_id::create("wr_normal_word8");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_normal_word8");

        wr_seq = write_addr_after_data_seq::type_id::create("wr_data_first");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_data_first");

        wr_seq = write_same_cycle_seq::type_id::create("wr_same_cycle");
        run_seq(wr_seq, env.a.wr_sqrh, "wr_same_cycle");

        rd_seq = read_addr_after_data_check_seq::type_id::create("rd_data_first_check");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_data_first_check");

        rd_seq = read_same_cycle_check_seq::type_id::create("rd_same_cycle_check");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_same_cycle_check");

        //=========================================================
        // Additional READ tests (boundary words)
        //=========================================================
        rd_seq = read_ro_word11_seq::type_id::create("rd_ro_word11");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_ro_word11");

        rd_seq = read_ro_word12_seq::type_id::create("rd_ro_word12");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_ro_word12");

        rd_seq = read_wo_word14_seq::type_id::create("rd_wo_word14");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_wo_word14");

        rd_seq = read_normal_word1_seq::type_id::create("rd_normal_word1");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_normal_word1");

        rd_seq = read_normal_word7_seq::type_id::create("rd_normal_word7");
        run_seq(rd_seq, env.a.rd_sqrh, "rd_normal_word7");

        phase.drop_objection(this);
    endtask
endclass
