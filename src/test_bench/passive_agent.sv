class passive_agent extends uvm_agent;
        `uvm_component_utils(passive_agent)
        output_monitor outpmonh;
        uvm_analysis_port #(seq_item)ap;

        function new(string name="passive_agent",uvm_component parent);
                super.new(name,parent);
                ap=new("passive_agent_analysis_port",this);
        endfunction

        function void build_phase(uvm_phase phase);
                super.build_phase(phase);
                outpmonh=output_monitor::type_id::create("outpmonh",this);
        endfunction

        function void connect_phase(uvm_phase phase);
                super.connect_phase(phase);
                outpmonh.ap.connect(ap);
        endfunction
endclass
