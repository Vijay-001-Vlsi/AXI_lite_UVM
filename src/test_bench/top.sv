`include "../design/design.sv"
`include "interface.sv"
`include "package.sv"
module top;
    import uvm_pkg::*;
    import axi_pkg::*;

    logic ACLK;
    logic ARESETn;

    // 10ns clock period
    initial ACLK = 1'b0;
    always #5 ACLK = ~ACLK;

    // hold reset low for 4 clocks, then release
    initial begin
        ARESETn = 1'b0;
        repeat (4) @(posedge ACLK);
        ARESETn = 1'b1;
    end

    axi_inf vif (.ACLK(ACLK), .ARESETn(ARESETn));

    axi4_lite_slave #(
        .DATA_WIDTH (`DW),
        .ADDR_WIDTH (`AW)
    )dut (
        .ACLK     (ACLK),
        .ARESETn  (ARESETn),
        .AWADDR   (vif.AWADDR),
        .AWPROT   (vif.AWPROT),
        .AWVALID  (vif.AWVALID),
        .AWREADY  (vif.AWREADY),
        .WDATA    (vif.WDATA),
        .WSTRB    (vif.WSTRB),
        .WVALID   (vif.WVALID),
        .WREADY   (vif.WREADY),
        .BRESP    (vif.BRESP),
        .BVALID   (vif.BVALID),
        .BREADY   (vif.BREADY),
        .ARADDR   (vif.ARADDR),
        .ARPROT   (vif.ARPROT),
        .ARVALID  (vif.ARVALID),
        .ARREADY  (vif.ARREADY),
        .RDATA    (vif.RDATA),
        .RRESP    (vif.RRESP),
        .RVALID   (vif.RVALID),
        .RREADY   (vif.RREADY)
    );

    initial begin
        uvm_config_db#(virtual axi_inf.DRV)::set(null, "*", "vif", vif);
	 uvm_config_db#(virtual axi_inf.MON)::set(null, "*", "vif", vif);
        run_test("test");
    end


endmodule

