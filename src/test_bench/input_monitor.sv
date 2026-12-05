class input_monitor extends uvm_monitor;
       `uvm_component_utils(input_monitor)
	virtual axi_inf.MON vif;
	seq_item req;
	uvm_analysis_port#(seq_item)ap;
	function new(string name="input_monitor",uvm_component parent);
		super.new(name,parent);	
		ap=new("input_monitor_analysis_port",this);
	endfunction

	function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		if(!uvm_config_db #(virtual axi_inf.MON)::get(this,"","vif",vif))begin
			`uvm_fatal(get_type_name(),"no interface found in input_montor")
		end
	endfunction

	task run_phase(uvm_phase phase);
    	forever begin
        @(vif.mon);

        req = seq_item::type_id::create("req");

        req.AWADDR  = vif.mon.AWADDR;
        req.AWPROT  = vif.mon.AWPROT;
        req.AWVALID = vif.mon.AWVALID;

        req.WDATA   = vif.mon.WDATA;
        req.WSTRB   = vif.mon.WSTRB;
        req.WVALID  = vif.mon.WVALID;

        req.BREADY  = vif.mon.BREADY;

        req.ARADDR  = vif.mon.ARADDR;
        req.ARPROT  = vif.mon.ARPROT;
        req.ARVALID = vif.mon.ARVALID;

        req.RREADY  = vif.mon.RREADY;
        req.AWREADY = vif.mon.AWREADY;
        req.WREADY  = vif.mon.WREADY;
        req.ARREADY = vif.mon.ARREADY;
	$display("===================================================================================================================================================");

        `uvm_info(get_type_name(),
            $sformatf(
                "INPUT MONITOR: AWADDR=%0h AWPROT=%0h AWVALID=%0b AWREADY=%0b WDATA=%0h WSTRB=%0h WVALID=%0b WREADY=%0b ARADDR=%0h ARPROT=%0h ARVALID=%0b ARREADY=%0b BREADY=%0b RREADY=%0b",
                req.AWADDR,
                req.AWPROT,
                req.AWVALID,
                req.AWREADY,
                req.WDATA,
                req.WSTRB,
                req.WVALID,
                req.WREADY,
                req.ARADDR,
                req.ARPROT,
                req.ARVALID,
                req.ARREADY,
                req.BREADY,
                req.RREADY),
            UVM_LOW)
	$display("===================================================================================================================================================");

        ap.write(req);
    end
endtask
	
endclass



	



