class scoreboard extends uvm_scoreboard;
  `uvm_component_utils(scoreboard)

  uvm_tlm_analysis_fifo #(seq_item) fifo_in;
  uvm_tlm_analysis_fifo #(seq_item) fifo_out;

  // reference memory
  bit [`DW-1:0] mem [bit[`AW-1:0]];

  // queues of accepted channel beats
  bit [`AW-1:0]   wr_addr_q[$];
  bit [`DW-1:0]   wr_data_q[$];
  bit [`DW/8-1:0] wr_strb_q[$];
  bit [`AW-1:0]   rd_addr_q[$];

  // expected write responses (address kept for messages)
  bit [`AW-1:0] exp_addr_q[$];
  bit [1:0]     exp_resp_q[$];

  int pass_count, fail_count;

  localparam bit [1:0] OKAY   = 2'b00;
  localparam bit [1:0] SLVERR = 2'b10;
  localparam bit [1:0] DECERR = 2'b11;

  function new(string name = "scoreboard", uvm_component parent);
    super.new(name, parent);
    fifo_in  = new("fifo_in",  this);
    fifo_out = new("fifo_out", this);
  endfunction

  // ---------------------------------------------------------------
  // Expected response for an address (is_write selects RO/WO rule)
  //   out of range          -> DECERR
  //   unaligned             -> SLVERR
  //   write to words 10-12  -> SLVERR (read-only)
  //   read  from words 13-14-> SLVERR (write-only)
  // ---------------------------------------------------------------
  function bit [1:0] get_resp(bit [`AW-1:0] addr, bit is_write);
    bit [3:0] word = addr[5:2];
    if (addr >= 64)                                    return DECERR;
    if (|addr[1:0])                                    return SLVERR;
    if (is_write  && word >= 10 && word <= 12)         return SLVERR;
    if (!is_write && word >= 13 && word <= 14)         return SLVERR;
    return OKAY;
  endfunction

  task run_phase(uvm_phase phase);
    seq_item in_t, out_t;
    forever begin
      fifo_in.get(in_t);
      fifo_out.get(out_t);

      // collect accepted address/data beats
      if (in_t.AWVALID && out_t.AWREADY) 
		  wr_addr_q.push_back(in_t.AWADDR);
      if (in_t.WVALID  && out_t.WREADY) begin
        wr_data_q.push_back(in_t.WDATA);
        wr_strb_q.push_back(in_t.WSTRB);
      end
      if (in_t.ARVALID && out_t.ARREADY)
		  rd_addr_q.push_back(in_t.ARADDR);

      // a write is complete once we have both address and data
      if (wr_addr_q.size() > 0 && wr_data_q.size() > 0)
        do_write();

      // check responses
      if (out_t.BVALID && in_t.BREADY) check_write_resp(out_t);
      if (out_t.RVALID && in_t.RREADY) check_read_resp(out_t);
    end
  endtask

  // update reference memory and remember expected response
  function void do_write();
    bit [`AW-1:0]   addr = wr_addr_q.pop_front();
    bit [`DW-1:0]   data = wr_data_q.pop_front();
    bit [`DW/8-1:0] strb = wr_strb_q.pop_front();
    bit [1:0]       resp = get_resp(addr, 1);
    bit [`DW-1:0]   val;

    exp_addr_q.push_back(addr);
    exp_resp_q.push_back(resp);

    if (resp == OKAY) begin
      val = mem.exists(addr) ? mem[addr] : '0;
      for (int i = 0; i < `DW/8; i++)
        if (strb[i]) val[i*8 +: 8] = data[i*8 +: 8];
      mem[addr] = val;
      `uvm_info("SB", $sformatf("MEM UPDATE: addr=%0h data=%0h strb=%b", addr, val, strb), UVM_LOW)
    end
  endfunction

  function void check_write_resp(seq_item t);
    bit [`AW-1:0] addr;
    bit [1:0]     exp;

    if (exp_resp_q.size() == 0) begin
      fail_count++;
      `uvm_error("SB", "BVALID seen without a pending write")
      return;
    end
    addr = exp_addr_q.pop_front();
    exp  = exp_resp_q.pop_front();

    if (t.BRESP !== exp) begin
      fail_count++;
      `uvm_error("SB", $sformatf("WRITE FAIL: addr=%0h exp BRESP=%0b got=%0b", addr, exp, t.BRESP))
    end else begin
      pass_count++;
      `uvm_info("SB", $sformatf("WRITE PASS: addr=%0h BRESP=%0b", addr, exp), UVM_LOW)
    end
  endfunction

  function void check_read_resp(seq_item t);
    bit [`AW-1:0] addr;
    bit [1:0]     exp;
    bit [`DW-1:0] exp_data;

    if (rd_addr_q.size() == 0) begin
      fail_count++;
      `uvm_error("SB", "RVALID seen without a read address")
      return;
    end
    addr = rd_addr_q.pop_front();
    exp  = get_resp(addr, 0);

    // response code
    if (t.RRESP !== exp) begin
      fail_count++;
      `uvm_error("SB", $sformatf("READ FAIL: addr=%0h exp RRESP=%0b got=%0b", addr, exp, t.RRESP))
      return;
    end

    // data: zero on error, memory value on OKAY
    exp_data = (exp != OKAY)  ? '0 :
               mem.exists(addr) ? mem[addr] : '0;

    if (t.RDATA !== exp_data) begin
      fail_count++;
      `uvm_error("SB", $sformatf("READ FAIL: addr=%0h exp data=%0h got=%0h", addr, exp_data, t.RDATA))
    end else begin
      pass_count++;
      `uvm_info("SB", $sformatf("READ PASS: addr=%0h data=%0h RRESP=%0b", addr, t.RDATA, exp), UVM_LOW)
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SB", $sformatf("PASS=%0d FAIL=%0d MEM_LOCATIONS=%0d",
                              pass_count, fail_count, mem.num()), UVM_NONE)
    if (fail_count == 0) `uvm_info("SB", "******** TEST PASSED ********", UVM_NONE)
    else                 `uvm_error("SB", "******** TEST FAILED ********")
  endfunction
endclass



		
// class scoreboard extends uvm_scoreboard;
// 	`uvm_component_utils(scoreboard)
// 	uvm_tlm_analysis_fifo #(seq_item)fifo_in;
// 	uvm_tlm_analysis_fifo #(seq_item)fifo_out;
// 	bit[`DW-1:0]mem[bit[`AW-1:0]];

// 	bit[`AW-1:0]write_addr_q[$];
// 	bit[`DW-1:0]write_data_q[$];
// 	bit[`AW-1:0]read_addr_q[$];
// 	bit[`DW/8-1:0]write_strb_q[$];

// 	typedef struct {bit [`AW-1:0]addr;bit[1:0]exp_resp;}wr_pending_t;
// 	wr_pending_t wr_pending_q[$];

// 	int write_count,read_count,pass_count,fail_count;
// 	int write_decerr_count, write_slverr_count;
// 	int read_decerr_count,read_slverr_count;

// 	localparam bit[1:0]OKAY=2'b00;
// 	localparam bit[1:0]SLVERR=2'b10;
// 	localparam bit[1:0]DECERR=2'b11;
	
// 	function new(string name="Scoreboard",uvm_component parent);
// 		super.new(name,parent);
// 		fifo_in=new("fifo_in",this);
// 		fifo_out=new("fifo_out",this);
// 	endfunction

// 	task run_phase(uvm_phase phase);
// 		seq_item inp_txn,out_txn;
// 		forever begin
// 			fifo_in.get(inp_txn);
// 			fifo_out.get(out_txn);

// 			if(inp_txn.AWVALID && out_txn.AWREADY)begin
// 				write_addr_q.push_back(inp_txn.AWADDR);
// 			end
// 			if(inp_txn.WVALID && out_txn.WREADY)begin
// 				write_data_q.push_back(inp_txn.WDATA);
// 				write_strb_q.push_back(inp_txn.WSTRB);
// 			end
// 			if(inp_txn.ARVALID && out_txn.ARREADY)begin
// 				read_addr_q.push_back(inp_txn.ARADDR);
// 			end
// 			//if(write_addr_q.size()>0 && write_data_q.size()>0)begin
// 			//	update_memory();
// 			//end
// 			if(write_addr_q.size()>0 && write_data_q.size()>0) begin
//    			 `uvm_info("SB_DEBUG",
//        			 $sformatf("BEFORE UPDATE: addr_q=%p data_q=%p strb_q=%p",
//                  		 write_addr_q, write_data_q, write_strb_q),
//         		UVM_LOW)
// 		    update_memory();
// 			end
// 			if(out_txn.BVALID && inp_txn.BREADY)begin
// 				check_write_resp(out_txn);
// 			end
// 			if(out_txn.RVALID && inp_txn.RREADY)begin
// 				check_read_resp(out_txn);
// 			end
// 		end
// 	endtask	
// 	function void update_memory();
// 		bit[`AW-1:0]addr;
// 		bit[`DW-1:0]data,old_data,new_data;
// 		bit[`DW/8-1:0]strb;
// 		bit[3:0]word;
// 		bit unaligned;
// 		bit[1:0]exp_resp;

// 		addr=write_addr_q.pop_front();
// 		data= write_data_q.pop_front();
// 		strb=write_strb_q.pop_front();

// 		word=addr[5:2];
// 		unaligned=|addr[1:0];

// 		if(word>=16 || addr>=64)
// 			exp_resp=DECERR;
// 		else if((word>=10 && word<=12)||unaligned)
// 			exp_resp=SLVERR;
// 		else
// 			exp_resp=OKAY;
// 		 wr_pending_q.push_back('{addr:addr,exp_resp:exp_resp});
// 		if(exp_resp==OKAY)begin
// 			old_data=mem.exists(addr)?mem[addr]:'0;
// 			new_data=old_data;
// 			for(int i=0;i<(`DW/8);i++)
// 				if(strb[i])
// 					new_data[i*8+:8]=data[i*8+:8];
// 			mem[addr]=new_data;
// 			$display("======================================================================================================");
// 			`uvm_info("SB",$sformatf("reference memory udated:ADDR=%0h data=%0h wstrb=%0b",addr,new_data,strb),UVM_LOW)
// 		end
// 		else begin
// 			$display("========================================================================================================");
// 			`uvm_info("SB",$sformatf("writing into memory failed Addr:%0h expected_resp=%0b (%s)",addr,exp_resp,(exp_resp==DECERR)?"DECERR":"SLVERR"),UVM_LOW)
// 			$display("==========================================================================================================");
// 		end
// 	endfunction

// 	function void check_write_resp(seq_item txn);
// 		wr_pending_t pend;
// 		if(wr_pending_q.size()==0)begin
// 			fail_count++;
// 			$display("============================================================================================================");
// 			`uvm_error("SB","BVALID seen without a pending write")
// 			$display("=============================================================================================================");
// 			return; 
// 		end
// 		pend =wr_pending_q.pop_front();
// 		write_count++;
// 		if(txn.BRESP!==pend.exp_resp)begin
// 			fail_count++;
// 			$display("=============================================================================================================");
// 			`uvm_error("SB",$sformatf("Wrire resp mismatch: ADDR=%0h expected=%0b actual=%0b",pend.addr,pend.exp_resp,txn.BRESP))
// 			$display("=============================================================================================================");
// 			return;
// 		end
// 		//write_count++;
// 		pass_count++;
// 		if(pend.exp_resp==OKAY)begin
// 			$display("===============================================================================================================");
// 		      `uvm_info("SB", $sformatf("WRITE PASS: ADDR=%0h BRESP=OKAY", pend.addr), UVM_LOW)
// 			$display("=================================================================================================================");
// 		end
// 		else if(pend.exp_resp==SLVERR)begin
// 			write_slverr_count++;
// 			$display("===============================================================================================================");
// 			`uvm_info("SB", $sformatf("WRITE PASS: ADDR=%0h BRESP=SLVERR", pend.addr), UVM_LOW)
// 			$display("===============================================================================================================");
// 		end
// 		else if(pend.exp_resp==DECERR)begin
// 			write_decerr_count++;
// 			$display("===============================================================================================================");
// 			`uvm_info("SB", $sformatf("WRITE PASS: ADDR=%0h BRESP=DECERR", pend.addr), UVM_LOW)
// 			$display("===============================================================================================================");
// 		end
// 	endfunction

// 	function void check_read_resp(seq_item txn);
// 		bit[`AW-1:0]addr;
// 		bit[`DW-1:0]expected_data;
// 		bit[3:0]word;
// 		bit unaligned;
// 		bit[1:0]exp_resp;
// 		if(read_addr_q.size()==0)begin
// 			fail_count++;
// 			$display("============================================================================================================================");
// 			`uvm_error("SB","read response received without read address")
// 			$display("==============================================================================================================================");
// 			return ;
// 		end
// 		addr=read_addr_q.pop_front();
// 		read_count++;
// 		word=addr[5:2];
// 		unaligned=|addr[1:0];

// 		if(word>=16 || addr>=64)
// 			exp_resp=DECERR;
// 		else if((word>=13 && word<=14)||unaligned)
// 			exp_resp=SLVERR;
// 		else
// 			exp_resp=OKAY;
// 		if(txn.RRESP!==exp_resp)begin
// 			fail_count++;
// 			$display("=========================================================================================================================");
// 			`uvm_error("SB",$sformatf("READ RSP MISMATCH:ADDR=%0h expected_RRESP=%0b ACTUAL_RRESP=%0b",addr,exp_resp,txn.RRESP))
// 			$display("==========================================================================================================================");
// 			return ;
// 		end
// 		if(exp_resp!=OKAY)begin
// 			if(exp_resp==DECERR)
// 				read_decerr_count++;
// 			else
// 				read_slverr_count++;
// 			if(txn.RDATA!=='0)begin
// 				fail_count++;
// 				$display("===========================================================================================================");
// 				`uvm_error("SB",$sformatf("READ FAIL: ADDR=%0h expected RADATA=0 on error,got %0h",addr,txn.RDATA))
// 				$display("===========================================================================================================");
// 			end
// 			else begin
// 				pass_count++;
// 				$display("=======================================================================================================");
// 				 `uvm_info("SB", $sformatf("READ PASS (expected %s): ADDR=%0h",(exp_resp == DECERR) ? "DECERR" : "SLVERR", addr), UVM_LOW)
// 				$display("======================================================================================================");
// 			end
// 			return;
// 		end
// 		expected_data=mem.exists(addr)?mem[addr]:'0;
// 		if(txn.RDATA!==expected_data)begin
// 			fail_count++;
// 			$display("==============================================================================================================");
// 			`uvm_error("SB",$sformatf("READ FAIL:ADDR=%0h EXPECTED=%0h ACTUAL=%0h",addr,expected_data,txn.RDATA))
// 			$display("==================================================================================================================");
// 		end
// 		else begin
// 			pass_count++;
// 			$display("==============================================================================================================");
// 			`uvm_info("SB",$sformatf("READ PASS: ADDR=%0h DATA=%0h", addr, txn.RDATA),UVM_LOW)
// 			$display("=============================================================================================================");
// 		end
// 	endfunction

// 	function void report_phase(uvm_phase phase);
//         int total_count;
//         total_count = pass_count + fail_count;

//         `uvm_info("SB", "====================================================", UVM_NONE)
//         `uvm_info("SB", "             SCOREBOARD SUMMARY", UVM_NONE)
//         `uvm_info("SB", "====================================================", UVM_NONE)
//         `uvm_info("SB", $sformatf("WRITE TRANSACTIONS   : %0d", write_count), UVM_NONE)
//         `uvm_info("SB", $sformatf("READ TRANSACTIONS    : %0d", read_count), UVM_NONE)
//         `uvm_info("SB", $sformatf("WRITE SLVERR         : %0d", write_slverr_count), UVM_NONE)
//         `uvm_info("SB", $sformatf("WRITE DECERR         : %0d", write_decerr_count), UVM_NONE)
//         `uvm_info("SB", $sformatf("READ  SLVERR         : %0d", read_slverr_count), UVM_NONE)
//         `uvm_info("SB", $sformatf("READ  DECERR         : %0d", read_decerr_count), UVM_NONE)
//         `uvm_info("SB", $sformatf("TOTAL CHECKS         : %0d", total_count), UVM_NONE)
//         `uvm_info("SB", $sformatf("PASS COUNT           : %0d", pass_count), UVM_NONE)
//         `uvm_info("SB", $sformatf("FAIL COUNT           : %0d", fail_count), UVM_NONE)
//         `uvm_info("SB", $sformatf("MEMORY LOCATIONS     : %0d", mem.num()), UVM_NONE)

//         if (fail_count == 0)
//             `uvm_info("SB", "*************** TEST PASSED ***************", UVM_NONE)
//         else
//             `uvm_error("SB", "**************** TEST FAILED ****************")

//         `uvm_info("SB", "====================================================", UVM_NONE)
//     endfunction
// endclass
