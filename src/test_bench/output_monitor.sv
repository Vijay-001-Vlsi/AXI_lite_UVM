class output_monitor extends uvm_monitor;
       `uvm_component_utils(output_monitor)
	seq_item req;
        virtual axi_inf.MON vif;
	uvm_analysis_port#(seq_item)ap;

        function new(string name="output_monitor",uvm_component parent);
                super.new(name,parent);
		ap=new("output_monitor_analysis_port",this);
        endfunction

        function void build_phase(uvm_phase phase);
                super.build_phase(phase);
		if(!uvm_config_db #(virtual axi_inf.MON)::get(this,"","vif",vif))begin
                        `uvm_fatal(get_type_name(),"no interface found in output_montor")
		end
        endfunction

	task run_phase(uvm_phase phase);
        forever begin
        @(vif.mon);

        req = seq_item::type_id::create("req");

        req.AWREADY = vif.mon.AWREADY;
        req.WREADY  = vif.mon.WREADY;

        req.BRESP   = vif.mon.BRESP;
        req.BVALID  = vif.mon.BVALID;

        req.ARREADY = vif.mon.ARREADY;

        req.RDATA   = vif.mon.RDATA;
        req.RRESP   = vif.mon.RRESP;
        req.RVALID  = vif.mon.RVALID;
	$display("===================================================================================================================================================");

        `uvm_info(get_type_name(),
            $sformatf(
                "OUTPUT MONITOR: AWREADY=%0b WREADY=%0b BVALID=%0b BRESP=%0b ARREADY=%0b RVALID=%0b RDATA=%0h RRESP=%0b",
                req.AWREADY,
                req.WREADY,
                req.BVALID,
                req.BRESP,
                req.ARREADY,
                req.RVALID,
                req.RDATA,
                req.RRESP),
            UVM_LOW)
	$display("===================================================================================================================================================");

        ap.write(req);
    end
endtask
endclass
