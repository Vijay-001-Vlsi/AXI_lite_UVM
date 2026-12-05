typedef enum bit[1:0]{write_txn,read_txn}txn_kind_e;
class seq_item extends uvm_sequence_item;
         bit rst;
    rand bit[`AW-1:0] AWADDR;
    rand bit          AWVALID;
         bit          AWREADY;

     rand txn_kind_e kind;

    rand bit[`DW-1:0] WDATA;
    rand bit[`DW/8-1:0] WSTRB;
	rand bit[2:0]AWPROT;
    rand bit          WVALID;
         bit          WREADY;

         bit[1:0]     BRESP;
         bit          BVALID;
    rand bit          BREADY;

    rand bit[`AW-1:0] ARADDR;
    rand bit          ARVALID;
	rand bit [2:0]ARPROT;
         bit          ARREADY;

         bit[`DW-1:0] RDATA;
         bit[1:0]     RRESP;
         bit          RVALID;
    rand bit          RREADY;
	`uvm_object_utils_begin(seq_item)
	`uvm_field_enum(txn_kind_e, kind, UVM_ALL_ON)
        `uvm_field_int(AWADDR,UVM_ALL_ON)
        `uvm_field_int(AWVALID,UVM_ALL_ON)
	`uvm_field_int(AWREADY,UVM_ALL_ON)
	`uvm_field_int(AWPROT,  UVM_ALL_ON)

	`uvm_field_int(WDATA,UVM_ALL_ON)
	`uvm_field_int(WSTRB,UVM_ALL_ON)
	`uvm_field_int(WVALID,UVM_ALL_ON)
	`uvm_field_int(WREADY,UVM_ALL_ON)

	`uvm_field_int(BRESP,UVM_ALL_ON)
	`uvm_field_int(BVALID,UVM_ALL_ON)
	`uvm_field_int(BREADY,UVM_ALL_ON)

	`uvm_field_int(ARPROT, UVM_ALL_ON)
	`uvm_field_int(ARADDR,UVM_ALL_ON)
	`uvm_field_int(ARVALID,UVM_ALL_ON)
	`uvm_field_int(ARREADY,UVM_ALL_ON)

	`uvm_field_int(RDATA,UVM_ALL_ON)
	`uvm_field_int(RRESP,UVM_ALL_ON)
	`uvm_field_int(RVALID,UVM_ALL_ON)
	`uvm_field_int(RREADY,UVM_ALL_ON)
	`uvm_object_utils_end

	function new(string name="seq_item");
		super.new(name);
	endfunction

	constraint c_channel{
		//AWVALID == (kind == write_txn);
		//WVALID  == (kind == write_txn);
		BREADY  == (kind == write_txn);
		ARVALID == (kind == read_txn);
		 RREADY  == (kind == read_txn);
	}
	/*constraint c2{
		(kind==write_txn)->WSTRB == 4'hF;
	}*/

endclass

