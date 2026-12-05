class coverage extends uvm_subscriber #(seq_item);
	`uvm_component_utils(coverage)

	seq_item txn;

	function new(string name="coverage",uvm_component parent);
		super.new(name,parent);
		cg=new();
	endfunction

	covergroup cg;
		option.per_instance=1;
		c1:coverpoint txn.AWADDR{
			bins mul_4={[0:60]}with(item%4==0);
			bins non_mul_4={[0:60]}with(item%4!=0);
		}
		c2:coverpoint txn.AWVALID{
			bins low={0};
			bins high={1};
		}
		c3:coverpoint txn.WDATA{
			bins other=default;
		}
		c4:coverpoint txn.WSTRB{
			bins zer0={4'b0000};
			bins max={4'b1111};
			bins other=default;
		}
		c5:coverpoint txn.WVALID{
			bins low={0};
			bins high={1};
		}
		c6:coverpoint txn.BREADY{
			bins low={0};
			bins high={1};
		}
		c7:coverpoint txn.ARADDR{
			bins mul_4={[0:60]}with(item%4==0);
			bins non_mul_4={[0:60]}with(item%4!=0);
		}
		c8:coverpoint txn.ARVALID{
			bins low={0};
			bins high={1};
		}
		c9:coverpoint txn.RREADY{
			bins low={0};
			bins high={1};
		}
	endgroup
	function void write(seq_item t);
		txn=t;
		cg.sample();
	endfunction
	function void report_phase(uvm_phase phase);
		`uvm_info("Input coverage",$sformatf("%0.2f%%",cg.get_coverage()),UVM_LOW)
	endfunction
endclass

