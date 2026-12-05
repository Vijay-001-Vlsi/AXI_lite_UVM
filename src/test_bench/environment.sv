class environment extends uvm_env;
    `uvm_component_utils(environment)
    active_agent  a;
    passive_agent p;
    scoreboard    sb;
	coverage c;

	function new(string name="environment",uvm_component parent);
		super.new(name,parent);
	endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        uvm_config_db#(uvm_active_passive_enum)::set(this,"a","is_active",UVM_ACTIVE);
        uvm_config_db#(uvm_active_passive_enum)::set(this,"p","is_active",UVM_PASSIVE);
        a  = active_agent::type_id::create("a",this);
        p  = passive_agent::type_id::create("p",this);
        sb = scoreboard::type_id::create("sb",this);
	c  = coverage::type_id::create("c",this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        a.ap.connect(sb.fifo_in.analysis_export);
        p.ap.connect(sb.fifo_out.analysis_export);
        a.ap.connect(c.analysis_export);
    endfunction
endclass
