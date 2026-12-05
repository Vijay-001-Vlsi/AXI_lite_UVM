
class write_seq extends uvm_sequence #(seq_item);
    `uvm_object_utils(write_seq)
    function new(string name = "write_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind == write_txn;
            AWADDR inside {[32'h00:32'h24]};
            AWADDR % 4 == 0;
            AWVALID == 1;
            WVALID  == 1;
            BREADY  == 1;
        }) else `uvm_error("SEQ", "randomize failed")
        finish_item(req);
    endtask
endclass

//-----------------------------------------------------------------------------
// W1: normal write, addr 0x08, expect OKAY
//-----------------------------------------------------------------------------
class write_normal_seq extends write_seq;
    `uvm_object_utils(write_normal_seq)
    function new(string name = "write_normal_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h08; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'hAABBCCDD; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_normal_seq: addr=08 data=AABBCCDD, expect BRESP=OKAY",UVM_MEDIUM)
    endtask
endclass

// W2: write-only region -- addr 0x34, expect OKAY (writes allowed there)
class write_wo_region_seq extends write_seq;
    `uvm_object_utils(write_wo_region_seq)
    function new(string name = "write_wo_region_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h34; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'h11223344; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_wo_region_seq: addr=34 data=11223344, expect BRESP=OKAY",UVM_MEDIUM)
    endtask
endclass

// W3: reserved word 15 -- addr 0x3C, expect OKAY
class write_reserved_seq extends write_seq;
    `uvm_object_utils(write_reserved_seq)
    function new(string name = "write_reserved_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h3C; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'hDEADBEEF; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_reserved_seq: addr=3C data=DEADBEEF, expect BRESP=OKAY",UVM_MEDIUM)
    endtask
endclass

// W4: read-only region, word 10 -- addr 0x28, expect SLVERR
class write_ro_seq extends write_seq;
    `uvm_object_utils(write_ro_seq)
    function new(string name = "write_ro_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h28; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'h55555555; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_ro_seq: addr=28 (RO region, word10), expect BRESP=SLVERR",UVM_MEDIUM)
    endtask
endclass

// W4b: read-only region, word 11 -- addr 0x2C, expect SLVERR
class write_ro_word11_seq extends write_seq;
    `uvm_object_utils(write_ro_word11_seq)
    function new(string name = "write_ro_word11_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h2C; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'h22222222; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_ro_word11_seq: addr=2C (RO region, word11), expect BRESP=SLVERR",UVM_MEDIUM)
    endtask
endclass

// W4c: read-only region, word 12 (upper bound) -- addr 0x30, expect SLVERR
class write_ro_word12_seq extends write_seq;
    `uvm_object_utils(write_ro_word12_seq)
    function new(string name = "write_ro_word12_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h30; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'h33333333; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_ro_word12_seq: addr=30 (RO region, word12 upper bound), expect BRESP=SLVERR",UVM_MEDIUM)
    endtask
endclass

// W5: unaligned -- addr 0x09, expect SLVERR
class write_unaligned_seq extends write_seq;
    `uvm_object_utils(write_unaligned_seq)
    function new(string name = "write_unaligned_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h09; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'hCAFEBABE; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_unaligned_seq: addr=09 (unaligned), expect BRESP=SLVERR",UVM_MEDIUM)
    endtask
endclass

// W6: out of range -- addr 0x44, expect DECERR
class write_outrange_seq extends write_seq;
    `uvm_object_utils(write_outrange_seq)
    function new(string name = "write_outrange_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h44; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'h13131313; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_outrange_seq: addr=44 (out of range), expect BRESP=DECERR",UVM_MEDIUM)
    endtask
endclass

// W7: partial byte strobe -- addr 0x0C, wstrb=0001, expect OKAY, only byte0 written
class write_partial_byte_seq extends write_seq;
    `uvm_object_utils(write_partial_byte_seq)
    function new(string name = "write_partial_byte_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h0C; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'hFFFFFFFF; WSTRB==4'b0001; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_partial_byte_seq: addr=0C wstrb=0001, expect BRESP=OKAY RDATA readback=000000FF",UVM_MEDIUM)
    endtask
endclass

// W8: zero write strobe -- addr 0x10, wstrb=0000, expect OKAY, memory UNCHANGED
class write_zero_strobe_seq extends write_seq;
    `uvm_object_utils(write_zero_strobe_seq)
    function new(string name = "write_zero_strobe_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h10; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'hFFFFFFFF; WSTRB==4'b0000; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_zero_strobe_seq: addr=10 wstrb=0000, expect BRESP=OKAY but mem UNCHANGED (readback=0)",UVM_MEDIUM)
    endtask
endclass

// W9: last normal-region address -- addr 0x24 (word9), expect OKAY
class write_last_normal_seq extends write_seq;
    `uvm_object_utils(write_last_normal_seq)
    function new(string name = "write_last_normal_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h24; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'h76543210; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_last_normal_seq: addr=24 (last normal word), expect BRESP=OKAY",UVM_MEDIUM)
    endtask
endclass

// W10: first address -- addr 0x00 (word0), expect OKAY
class write_first_addr_seq extends write_seq;
    `uvm_object_utils(write_first_addr_seq)
    function new(string name = "write_first_addr_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h00; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'h01234567; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_first_addr_seq: addr=00 (first address), expect BRESP=OKAY",UVM_MEDIUM)
    endtask
endclass

// normal region, word 1 -- addr 0x04, expect OKAY
class write_normal_word1_seq extends write_seq;
    `uvm_object_utils(write_normal_word1_seq)
    function new(string name = "write_normal_word1_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h04; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'hA1A1A1A1; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_normal_word1_seq: addr=04 (word1), expect BRESP=OKAY",UVM_MEDIUM)
    endtask
endclass

// normal region, word 7 -- addr 0x1C, expect OKAY
class write_normal_word7_seq extends write_seq;
    `uvm_object_utils(write_normal_word7_seq)
    function new(string name = "write_normal_word7_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h1C; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'hB2B2B2B2; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_normal_word7_seq: addr=1C (word7), expect BRESP=OKAY",UVM_MEDIUM)
    endtask
endclass

// normal region, word 8 -- addr 0x20, expect OKAY
class write_normal_word8_seq extends write_seq;
    `uvm_object_utils(write_normal_word8_seq)
    function new(string name = "write_normal_word8_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h20; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'hC3C3C3C3; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_normal_word8_seq: addr=20 (word8), expect BRESP=OKAY",UVM_MEDIUM)
    endtask
endclass

// W11: last valid byte but unaligned -- addr 0x3F, expect SLVERR
class write_boundary_unaligned_seq extends write_seq;
    `uvm_object_utils(write_boundary_unaligned_seq)
    function new(string name = "write_boundary_unaligned_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h3F; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'h00000000; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_boundary_unaligned_seq: addr=3F (in-range but unaligned), expect BRESP=SLVERR",UVM_MEDIUM)
    endtask
endclass

// W12: exact out-of-range boundary -- addr 0x40 (first invalid word), expect DECERR
class write_exact_boundary_seq extends write_seq;
    `uvm_object_utils(write_exact_boundary_seq)
    function new(string name = "write_exact_boundary_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h40; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'h00000000; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_exact_boundary_seq: addr=40 (exact boundary, must be invalid), expect BRESP=DECERR",UVM_MEDIUM)
    endtask
endclass

// W13: used by the parallel read+write demo -- addr 0x14, expect OKAY
class write_parallel_demo_seq extends write_seq;
    `uvm_object_utils(write_parallel_demo_seq)
    function new(string name = "write_parallel_demo_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h14; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'h12345678; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_parallel_demo_seq: addr=14 data=12345678, expect BRESP=OKAY",UVM_MEDIUM)
    endtask
endclass

//-----------------------------------------------------------------------------
// W14 (was disabled): data phase BEFORE address phase.
// Drives W_IDLE -> W_BOTH -> W_ADDR -> W_RESP.
// Requires the driver fix (aw_seen/w_seen gating) to not deadlock.
//-----------------------------------------------------------------------------
class write_addr_after_data_seq extends write_seq;
    `uvm_object_utils(write_addr_after_data_seq)
    function new(string name = "write_addr_after_data_seq"); super.new(name); endfunction
    task body();
        // Data phase first: WVALID=1, AWVALID=0
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; WDATA==32'hD00DFEED; WSTRB==4'b1111; WVALID==1; AWVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        // Address phase second: AWVALID=1, AWADDR=0x20 (word8, normal region)
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind==write_txn; AWADDR==32'h20; AWVALID==1; WVALID==0; BREADY==1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);

        `uvm_info("SEQ","write_addr_after_data_seq: data-before-address, addr=20 data=D00DFEED, drives W_BOTH->W_ADDR->W_RESP, expect BRESP=OKAY",UVM_MEDIUM)
    endtask
endclass

class write_same_cycle_seq extends write_seq;
    `uvm_object_utils(write_same_cycle_seq)
    function new(string name = "write_same_cycle_seq"); super.new(name); endfunction
    task body();
        req = seq_item::type_id::create("req");
        start_item(req);
        assert(req.randomize() with {
            kind    == write_txn;
            AWADDR  == 32'h14;
            WDATA   == 32'h12345678;
            WSTRB   == 4'b1111;
            AWVALID == 1;
            WVALID  == 1;
            BREADY  == 1;
        }) else `uvm_error("SEQ","randomize failed")
        finish_item(req);
        `uvm_info("SEQ","write_same_cycle_seq: AWVALID&WVALID same cycle, addr=14 data=12345678, expect BRESP=OKAY and correct data latch",UVM_MEDIUM)
    endtask
endclass
