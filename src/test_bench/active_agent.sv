class active_agent extends uvm_agent;
	`uvm_component_utils(active_agent)
	driver drvh;
	input_monitor monh;
	sequencer wr_sqrh;
	sequencer rd_sqrh;
	uvm_analysis_port#(seq_item)ap;

	function new(string name="active_agent",uvm_component parent);
		super.new(name,parent);
		ap=new("active_agenet_analysis_port",this);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		monh=input_monitor::type_id::create("monh",this);
		if(get_is_active()==UVM_ACTIVE)begin
			drvh=driver::type_id::create("drvh",this);
			wr_sqrh=sequencer::type_id::create("wr_seqrh",this);
			rd_sqrh=sequencer::type_id::create("rd_seqrh",this);
		end
	endfunction
	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		monh.ap.connect(ap);
		if(get_is_active()==UVM_ACTIVE)begin
			drvh.wr_port.connect(wr_sqrh.seq_item_export);
			drvh.rd_port.connect(rd_sqrh.seq_item_export);
		end
	endfunction

endclass



