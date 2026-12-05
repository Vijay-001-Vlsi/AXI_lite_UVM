/*`include "defines.svh"
interface axi_inf(input logic ACLK,input logic ARESETn);
	logic [`AW-1:0]AWADDR;
	logic AWVALID;
	logic [2:0]     AWPROT;
	logic [2:0]     ARPROT;
	logic AWREADY;

	logic [`DW-1:0]WDATA;
	logic [`DW/8-1:0]WSTRB;
	logic WVALID;
	logic WREADY;

	logic [1:0]BRESP;
	logic BVALID;
	logic BREADY;

	logic [`AW-1:0]ARADDR;
	logic ARVALID;
	logic ARREADY;

	logic [`DW-1:0]RDATA;
	logic [1:0]RRESP;
	logic RVALID;
	logic RREADY;

	property p1;
		@(posedge ACLK)
		AWVALID && !AWREADY |=> AWVALID;
	endproperty
	assert property(p1);

	property p2;
		@(posedge ACLK)
		WVALID && !WREADY |=> WVALID;
	endproperty
	assert property(p2);

	property p3;
		@(posedge ACLK)
		BVALID && !BREADY |=>BVALID;
	endproperty
	assert property(p3);

	property p4;
		@(posedge ACLK)
		ARVALID && !ARREADY |=>ARVALID;
	endproperty
	assert property(p4);

	property p5;
		@(posedge ACLK)
		RVALID && !RREADY|=>RVALID;
	endproperty
	assert property(p5);


	clocking drv @(posedge ACLK);
        default input #1 output #1;
        output AWADDR,AWPROT,AWVALID,WDATA,WSTRB,WVALID,BREADY,ARADDR,ARPROT,ARVALID,RREADY;
        input  AWREADY,WREADY,BRESP,BVALID,ARREADY,RDATA,RRESP,RVALID;
endclocking

clocking mon @(posedge ACLK);
        default input #1 output #1;
        input AWADDR,AWPROT,AWVALID,WDATA,WSTRB,WVALID,BREADY,ARADDR,ARPROT,ARVALID,RREADY;
        input AWREADY,WREADY,BRESP,BVALID,ARREADY,RDATA,RRESP,RVALID;
endclocking	
	modport DRV(clocking drv,input ARESETn);
	modport MON(clocking mon,input ARESETn);
endinterface*/
//=============================================================================
// axi_inf.sv
//
// NOTE ON ASSERT COVERAGE (read this before assuming these 5 properties will
// hit 100% just because you added more sequences):
//
// p1/p2/p4/p5 are all "stability while stalled" checks, e.g.:
//     AWVALID && !AWREADY |=> AWVALID
// Their antecedent only becomes true if AWREADY (a REGISTERED DUT output) is
// LOW on the same cycle AWVALID goes high. Looking at axi4_lite_slave.v:
//   - AWREADY/WREADY/ARREADY are driven high by default whenever the DUT is
//     idle (W_IDLE / W_ADDR / W_DATA / R_IDLE), i.e. the slave is "always
//     ready" the instant a new address/data phase can legally start.
//   - The driver in this environment never issues the next item until the
//     previous one has fully completed (item_done() is only called after
//     wait_bresp()/do_read() returns), and the DUT returns to an idle,
//     ready state on the very same cycle a transaction finishes.
// The practical result: with THIS driver and THIS DUT, AWREADY/WREADY/
// ARREADY will (almost) never be observed low while VALID is high -- no
// amount of new sequence content changes that, because it's a structural
// property of how the driver paces items, not a stimulus gap.
//
// To actually exercise p1/p2/p4 you need one of:
//   (a) A driver change that can present VALID before the DUT is ready to
//       accept it (e.g. drive AWVALID one cycle earlier, or add a
//       "hold BREADY low for N cycles after BVALID asserts" mode so p3/p5
//       get a real multi-cycle stall to check).
//   (b) An RTL change that adds genuine backpressure (e.g. a busy/wait
//       state before re-asserting *READY).
// The write_concurrent_awvalid_wvalid_seq / write_addr_after_data_seq
// sequences added in write_seq.sv get you the FSM transitions that overlap
// address/data phases, but they do not by themselves create a stalled
// VALID/READY handshake -- that needs (a) or (b) above. Happy to write the
// small driver patch for (a) if you want it; it's a few lines in
// wait_bresp()/drive_aw()/drive_w().
//
// p3 (BVALID/BREADY) and p5 (RVALID/RREADY) have a better chance of firing
// naturally once traffic is denser, since BREADY/RREADY are asserted by the
// driver slightly ahead of BVALID/RVALID in some timing windows -- keep an
// eye on their coverage after running the updated test.sv; if they are still
// at 0%, the same driver-side "hold ready low for a cycle" tweak fixes them.
//=============================================================================

`include "defines.svh"
interface axi_inf(input logic ACLK,input logic ARESETn);
        logic [`AW-1:0]AWADDR;
        logic AWVALID;
        logic [2:0]     AWPROT;
        logic [2:0]     ARPROT;
        logic AWREADY;

        logic [`DW-1:0]WDATA;
        logic [`DW/8-1:0]WSTRB;
        logic WVALID;
        logic WREADY;

        logic [1:0]BRESP;
        logic BVALID;
        logic BREADY;

        logic [`AW-1:0]ARADDR;
        logic ARVALID;
        logic ARREADY;

        logic [`DW-1:0]RDATA;
        logic [1:0]RRESP;
        logic RVALID;
        logic RREADY;

        // AWVALID must remain asserted until AWREADY is seen (no dropping
        // VALID mid-stall). See header note: only fires under backpressure.
        property p1;
                @(posedge ACLK)
                AWVALID && !AWREADY |=> AWVALID;
        endproperty
        assert property(p1);

        // WVALID must remain asserted until WREADY is seen.
        property p2;
                @(posedge ACLK)
                WVALID && !WREADY |=> WVALID;
        endproperty
        assert property(p2);

        // BVALID must remain asserted until BREADY is seen.
        property p3;
                @(posedge ACLK)
                BVALID && !BREADY |=>BVALID;
        endproperty
        assert property(p3);

        // ARVALID must remain asserted until ARREADY is seen.
        property p4;
                @(posedge ACLK)
                ARVALID && !ARREADY |=>ARVALID;
        endproperty
        assert property(p4);

        // RVALID must remain asserted until RREADY is seen.
        property p5;
                @(posedge ACLK)
                RVALID && !RREADY|=>RVALID;
        endproperty
        assert property(p5);


        clocking drv @(posedge ACLK);
        default input #1 output #1;
        output AWADDR,AWPROT,AWVALID,WDATA,WSTRB,WVALID,BREADY,ARADDR,ARPROT,ARVALID,RREADY;
        input  AWREADY,WREADY,BRESP,BVALID,ARREADY,RDATA,RRESP,RVALID;
endclocking

clocking mon @(posedge ACLK);
        default input #1 output #1;
        input AWADDR,AWPROT,AWVALID,WDATA,WSTRB,WVALID,BREADY,ARADDR,ARPROT,ARVALID,RREADY;
        input AWREADY,WREADY,BRESP,BVALID,ARREADY,RDATA,RRESP,RVALID;
endclocking
        modport DRV(clocking drv,input ARESETn);
        modport MON(clocking mon,input ARESETn);
endinterface
