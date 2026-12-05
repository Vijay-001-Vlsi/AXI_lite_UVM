
class read_seq extends uvm_sequence #(seq_item);
    `uvm_object_utils(read_seq)
    function new(string name = "read_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind == read_txn;
            ARADDR inside {[32'h00:32'h3C]};
            ARADDR % 4 == 0;
            ARVALID == 1;
            RREADY  == 1;
        }) else `uvm_error("SEQ", "randomize failed")
        finish_item(req);
    endtask
endclass

// R1: normal read -- addr 0x08, expect OKAY, RDATA=AABBCCDD
class read_normal_seq extends read_seq;
    `uvm_object_utils(read_normal_seq)
    function new(string name = "read_normal_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h08; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_normal_seq: addr=08, expect RRESP=OKAY RDATA=AABBCCDD",UVM_MEDIUM)
    endtask
endclass

// R2: read-only region, word10 -- addr 0x28, expect OKAY, RDATA=0 (write was blocked)
class read_ro_seq extends read_seq;
    `uvm_object_utils(read_ro_seq)
    function new(string name = "read_ro_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h28; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_ro_seq: addr=28 (RO region, word10), expect RRESP=OKAY RDATA=0",UVM_MEDIUM)
    endtask
endclass

// read-only region, word11 -- addr 0x2C, expect OKAY, RDATA=0
class read_ro_word11_seq extends read_seq;
    `uvm_object_utils(read_ro_word11_seq)
    function new(string name = "read_ro_word11_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h2C; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_ro_word11_seq: addr=2C (RO region, word11), expect RRESP=OKAY RDATA=0",UVM_MEDIUM)
    endtask
endclass

// read-only region, word12 (upper bound) -- addr 0x30, expect OKAY, RDATA=0
class read_ro_word12_seq extends read_seq;
    `uvm_object_utils(read_ro_word12_seq)
    function new(string name = "read_ro_word12_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h30; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_ro_word12_seq: addr=30 (RO region, word12 upper bound), expect RRESP=OKAY RDATA=0",UVM_MEDIUM)
    endtask
endclass

// R3: write-only region, word13 -- addr 0x34, expect SLVERR
class read_wo_seq extends read_seq;
    `uvm_object_utils(read_wo_seq)
    function new(string name = "read_wo_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h34; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_wo_seq: addr=34 (WO region, word13), expect RRESP=SLVERR RDATA=0",UVM_MEDIUM)
    endtask
endclass

// write-only region, word14 (upper bound) -- addr 0x38, expect SLVERR
class read_wo_word14_seq extends read_seq;
    `uvm_object_utils(read_wo_word14_seq)
    function new(string name = "read_wo_word14_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h38; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_wo_word14_seq: addr=38 (WO region, word14 upper bound), expect RRESP=SLVERR RDATA=0",UVM_MEDIUM)
    endtask
endclass

// R4: unaligned -- addr 0x09, expect SLVERR
class read_unaligned_seq extends read_seq;
    `uvm_object_utils(read_unaligned_seq)
    function new(string name = "read_unaligned_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h09; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_unaligned_seq: addr=09 (unaligned), expect RRESP=SLVERR RDATA=0",UVM_MEDIUM)
    endtask
endclass

// R5: out of range -- addr 0x44, expect DECERR
class read_outrange_seq extends read_seq;
    `uvm_object_utils(read_outrange_seq)
    function new(string name = "read_outrange_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h44; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_outrange_seq: addr=44 (out of range), expect RRESP=DECERR RDATA=0",UVM_MEDIUM)
    endtask
endclass

// R6: reserved readback -- addr 0x3C, expect OKAY + DEADBEEF
class read_reserved_seq extends read_seq;
    `uvm_object_utils(read_reserved_seq)
    function new(string name = "read_reserved_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h3C; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_reserved_seq: addr=3C, expect RRESP=OKAY RDATA=DEADBEEF",UVM_MEDIUM)
    endtask
endclass

// R7: partial-byte readback -- addr 0x0C, expect OKAY + 000000FF
class read_partial_byte_seq extends read_seq;
    `uvm_object_utils(read_partial_byte_seq)
    function new(string name = "read_partial_byte_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h0C; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_partial_byte_seq: addr=0C, expect RRESP=OKAY RDATA=000000FF",UVM_MEDIUM)
    endtask
endclass

// R8: zero-strobe readback -- addr 0x10, expect OKAY + 0
class read_zero_strobe_seq extends read_seq;
    `uvm_object_utils(read_zero_strobe_seq)
    function new(string name = "read_zero_strobe_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h10; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_zero_strobe_seq: addr=10, expect RRESP=OKAY RDATA=0 (zero-strobe write never landed)",UVM_MEDIUM)
    endtask
endclass

// R9: last normal-region readback -- addr 0x24, expect OKAY + 76543210
class read_last_normal_seq extends read_seq;
    `uvm_object_utils(read_last_normal_seq)
    function new(string name = "read_last_normal_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h24; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_last_normal_seq: addr=24, expect RRESP=OKAY RDATA=76543210",UVM_MEDIUM)
    endtask
endclass

// R10: first address readback -- addr 0x00, expect OKAY + 01234567
class read_first_addr_seq extends read_seq;
    `uvm_object_utils(read_first_addr_seq)
    function new(string name = "read_first_addr_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h00; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_first_addr_seq: addr=00, expect RRESP=OKAY RDATA=01234567",UVM_MEDIUM)
    endtask
endclass

// readback of word1 -- addr 0x04, expect OKAY + A1A1A1A1
class read_normal_word1_seq extends read_seq;
    `uvm_object_utils(read_normal_word1_seq)
    function new(string name = "read_normal_word1_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h04; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_normal_word1_seq: addr=04, expect RRESP=OKAY RDATA=A1A1A1A1",UVM_MEDIUM)
    endtask
endclass

// readback of word7 -- addr 0x1C, expect OKAY
class read_normal_word7_seq extends read_seq;
    `uvm_object_utils(read_normal_word7_seq)
    function new(string name = "read_normal_word7_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h1C; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_normal_word7_seq: addr=1C, expect RRESP=OKAY",UVM_MEDIUM)
    endtask
endclass

// readback of word8 -- addr 0x20, expect OKAY RDATA=C3C3C3C3
class read_normal_word8_seq extends read_seq;
    `uvm_object_utils(read_normal_word8_seq)
    function new(string name = "read_normal_word8_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h20; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_normal_word8_seq: addr=20, expect RRESP=OKAY RDATA=C3C3C3C3 (from write_normal_word8_seq)",UVM_MEDIUM)
    endtask
endclass

// R11: in-range but unaligned -- addr 0x3F, expect SLVERR
class read_boundary_unaligned_seq extends read_seq;
    `uvm_object_utils(read_boundary_unaligned_seq)
    function new(string name = "read_boundary_unaligned_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h3F; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_boundary_unaligned_seq: addr=3F (in-range but unaligned), expect RRESP=SLVERR",UVM_MEDIUM)
    endtask
endclass

// R12: exact out-of-range boundary -- addr 0x40, expect DECERR
class read_exact_boundary_seq extends read_seq;
    `uvm_object_utils(read_exact_boundary_seq)
    function new(string name = "read_exact_boundary_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h40; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_exact_boundary_seq: addr=40 (exact boundary, must be invalid), expect RRESP=DECERR",UVM_MEDIUM)
    endtask
endclass

// R13: never-written address -- addr 0x18, expect OKAY + 0 (reset default)
class read_never_written_seq extends read_seq;
    `uvm_object_utils(read_never_written_seq)
    function new(string name = "read_never_written_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h18; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_never_written_seq: addr=18 (never touched), expect RRESP=OKAY RDATA=0",UVM_MEDIUM)
    endtask
endclass

// R14: used by the parallel demo, checks W13's write -- addr 0x14, expect OKAY + 12345678
class read_parallel_demo_check_seq extends read_seq;
    `uvm_object_utils(read_parallel_demo_check_seq)
    function new(string name = "read_parallel_demo_check_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h14; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_parallel_demo_check_seq: addr=14, expect RRESP=OKAY RDATA=12345678",UVM_MEDIUM)
    endtask
endclass

// R15 (new): readback for write_addr_after_data_seq's target -- addr 0x20,
// expect OKAY + D00DFEED (confirms the data-first split write landed
// correctly once the driver deadlock fix is applied).
class read_addr_after_data_check_seq extends read_seq;
    `uvm_object_utils(read_addr_after_data_check_seq)
    function new(string name = "read_addr_after_data_check_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h20; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_addr_after_data_check_seq: addr=20, expect RRESP=OKAY RDATA=D00DFEED",UVM_MEDIUM)
    endtask
endclass

// R16 (new): readback for write_same_cycle_seq's target -- addr 0x14,
// expect OKAY + 12345678 (confirms same-cycle AW+W write latched WDATA
// correctly once the DUT if/else-if fix is applied).
class read_same_cycle_check_seq extends read_seq;
    `uvm_object_utils(read_same_cycle_check_seq)
    function new(string name = "read_same_cycle_check_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==read_txn; ARADDR==32'h14; ARVALID==1; RREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","read_same_cycle_check_seq: addr=14, expect RRESP=OKAY RDATA=12345678",UVM_MEDIUM)
    endtask
endclass

