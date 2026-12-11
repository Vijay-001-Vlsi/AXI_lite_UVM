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
