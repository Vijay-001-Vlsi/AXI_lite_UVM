/*class driver extends uvm_driver#(seq_item);
    `uvm_component_utils(driver)
    virtual axi_inf.DRV vif;
    uvm_seq_item_pull_port #(seq_item) wr_port;
    uvm_seq_item_pull_port #(seq_item) rd_port;

    function new(string name = "driver", uvm_component parent);
        super.new(name, parent);
        wr_port = new("wr_port", this);
        rd_port = new("rd_port", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual axi_inf.DRV)::get(this, "", "vif", vif)) begin
            `uvm_fatal("NO_VIF", "no interface found in driver")
        end
    endfunction

    task run_phase(uvm_phase phase);
        fork
            write_task();
            read_task();
        join_none
    endtask


    task write_task();
        seq_item req_w;
        forever begin
            wr_port.get_next_item(req_w);
            do_write(req_w);
            wr_port.item_done();
        end
    endtask

    task do_write(seq_item req);
        if (req.AWVALID && req.WVALID) begin
            fork
                drive_aw(req);
                drive_w(req);
            join
            wait_bresp(req);
            `uvm_info(get_type_name(),$sformatf("WRITE DRIVER (combined): AWADDR=%0h WDATA=%0h WSTRB=%0h",req.AWADDR, req.WDATA, req.WSTRB), UVM_LOW)
        end
        if (req.AWVALID && !req.WVALID) begin
            drive_aw(req);
                     $display("=======================================================================================================================================");
            `uvm_info(get_type_name(),$sformatf("WRITE DRIVER (addr only): AWADDR=%0h", req.AWADDR), UVM_LOW)
                        $display("=======================================================================================================================================");
        end
        if (!req.AWVALID && req.WVALID) begin
            drive_w(req);
            wait_bresp(req);
                        $display("=======================================================================================================================================");
            `uvm_info(get_type_name(),
                $sformatf("WRITE DRIVER (data only): WDATA=%0h WSTRB=%0h",req.WDATA, req.WSTRB), UVM_LOW)
                $display("=======================================================================================================================================");
        end
       // else begin
        //              $display("=======================================================================================================================================");
          //  `uvm_warning(get_type_name(),
            //    "do_write called with neither AWVALID nor WVALID set")
        //              $display("=======================================================================================================================================");
        //end
    endtask

    task drive_aw(seq_item req);
        @(vif.drv);
        vif.drv.AWADDR  <= req.AWADDR;
        vif.drv.AWPROT  <= req.AWPROT;
        vif.drv.AWVALID <= req.AWVALID;
        do
                @(vif.drv);
        while(!vif.drv.AWREADY);
            //@(vif.drv);
        vif.drv.AWVALID <= 1'b0;
    endtask

    task drive_w(seq_item req);
        @(vif.drv);
        vif.drv.WDATA  <= req.WDATA;
        vif.drv.WSTRB  <= req.WSTRB;
        vif.drv.WVALID <= req.WVALID;
        do
                @(vif.drv);
        while (!vif.drv.WREADY);
            //@(vif.drv);
        vif.drv.WVALID <= 1'b0;
    endtask

    task wait_bresp(seq_item req);
        @(vif.drv);
        vif.drv.BREADY <= req.BREADY;
        do
                @(vif.drv);
        while (!vif.drv.BVALID);
            //@(vif.drv);
        vif.drv.BREADY <= 1'b0;
        //wr_port.item_done();
    endtask


    task read_task();
        seq_item req_r;
        forever begin
            rd_port.get_next_item(req_r);
            do_read(req_r);
            rd_port.item_done();
        end
    endtask

    task do_read(seq_item req);
        fork
            begin
                @(vif.drv);
                vif.drv.ARADDR  <= req.ARADDR;
                vif.drv.ARPROT  <= req.ARPROT;
                vif.drv.ARVALID <= req.ARVALID;
                if (req.ARVALID) begin
                        do
                                @(vif.drv);
                                while (!vif.drv.ARREADY);
                end
                 //  @(vif.drv);
                vif.drv.ARVALID <= 1'b0;
            end
            begin
                @(vif.drv);
                vif.drv.RREADY <= req.RREADY;
                if (req.RREADY) begin
                        do
                                @(vif.drv);
                                while (!vif.drv.RVALID);
                end
                   // @(vif.drv);
                vif.drv.RREADY <= 1'b0;
            end
        join
        $display("=======================================================================================================================================");
        `uvm_info(get_type_name(),$sformatf("READ DRIVER: ARADDR=%0h ARPROT=%0h ARVALID=%0b RREADY=%0b",req.ARADDR, req.ARPROT, req.ARVALID, req.RREADY), UVM_LOW)
                    $display("=======================================================================================================================================");
    endtask
endclass*/
class driver extends uvm_driver#(seq_item);
    `uvm_component_utils(driver)
    virtual axi_inf.DRV vif;
    uvm_seq_item_pull_port #(seq_item) wr_port;
    uvm_seq_item_pull_port #(seq_item) rd_port;

    bit aw_seen;
    bit w_seen;

    function new(string name = "driver", uvm_component parent);
        super.new(name, parent);
        wr_port = new("wr_port", this);
        rd_port = new("rd_port", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual axi_inf.DRV)::get(this, "", "vif", vif)) begin
            `uvm_fatal("NO_VIF", "no interface found in driver")
        end
        aw_seen = 0;
        w_seen  = 0;
    endfunction

    task run_phase(uvm_phase phase);
        fork
            write_task();
            read_task();
        join_none
    endtask


    task write_task();
        seq_item req_w;
        forever begin
            wr_port.get_next_item(req_w);
            do_write(req_w);
            wr_port.item_done();
        end
    endtask

    task do_write(seq_item req);
        if (req.AWVALID && req.WVALID) begin
            fork
                drive_aw(req);
                drive_w(req);
            join
            wait_bresp(req);
            aw_seen = 0;
            w_seen  = 0;
            `uvm_info(get_type_name(),
                $sformatf("WRITE DRIVER (combined): AWADDR=%0h WDATA=%0h WSTRB=%0h",
                          req.AWADDR, req.WDATA, req.WSTRB), UVM_LOW)
        end
        else if (req.AWVALID && !req.WVALID) begin
            drive_aw(req);
            aw_seen = 1;
            $display("=======================================================================================================================================");
            `uvm_info(get_type_name(),
                $sformatf("WRITE DRIVER (addr only): AWADDR=%0h", req.AWADDR), UVM_LOW)
            $display("=======================================================================================================================================");

            if (aw_seen && w_seen) begin
                wait_bresp(req);
                aw_seen = 0;
                w_seen  = 0;
            end
        end
        else if (!req.AWVALID && req.WVALID) begin
            drive_w(req);
            w_seen = 1;
            $display("=======================================================================================================================================");
            `uvm_info(get_type_name(),
                $sformatf("WRITE DRIVER (data only): WDATA=%0h WSTRB=%0h", req.WDATA, req.WSTRB), UVM_LOW)
            $display("=======================================================================================================================================");

            if (aw_seen && w_seen) begin
                wait_bresp(req);
                aw_seen = 0;
                w_seen  = 0;
            end
        end
        else begin
            $display("=======================================================================================================================================");
            `uvm_warning(get_type_name(),
                "do_write called with neither AWVALID nor WVALID set")
            $display("=======================================================================================================================================");
        end
    endtask

    task drive_aw(seq_item req);
        @(vif.drv);
        vif.drv.AWADDR  <= req.AWADDR;
        vif.drv.AWPROT  <= req.AWPROT;
        vif.drv.AWVALID <= req.AWVALID;
        do
            @(vif.drv);
        while (!vif.drv.AWREADY);
        vif.drv.AWVALID <= 1'b0;
    endtask

    task drive_w(seq_item req);
        @(vif.drv);
        vif.drv.WDATA  <= req.WDATA;
        vif.drv.WSTRB  <= req.WSTRB;
        vif.drv.WVALID <= req.WVALID;
        do
            @(vif.drv);
        while (!vif.drv.WREADY);
        vif.drv.WVALID <= 1'b0;
    endtask

    task wait_bresp(seq_item req);
        @(vif.drv);
        vif.drv.BREADY <= req.BREADY;
        do
            @(vif.drv);
        while (!vif.drv.BVALID);
        vif.drv.BREADY <= 1'b0;
    endtask


    task read_task();
        seq_item req_r;
        forever begin
            rd_port.get_next_item(req_r);
            do_read(req_r);
            rd_port.item_done();
        end
    endtask

    task do_read(seq_item req);
        fork
            begin
                @(vif.drv);
                vif.drv.ARADDR  <= req.ARADDR;
                vif.drv.ARPROT  <= req.ARPROT;
                vif.drv.ARVALID <= req.ARVALID;
                if (req.ARVALID) begin
                    do
                        @(vif.drv);
                    while (!vif.drv.ARREADY);
                end
                vif.drv.ARVALID <= 1'b0;
            end
            begin
                @(vif.drv);
                vif.drv.RREADY <= req.RREADY;
                if (req.RREADY) begin
                    do
                        @(vif.drv);
                    while (!vif.drv.RVALID);
                end
                vif.drv.RREADY <= 1'b0;
            end
        join
        $display("=======================================================================================================================================");
        `uvm_info(get_type_name(),
            $sformatf("READ DRIVER: ARADDR=%0h ARPROT=%0h ARVALID=%0b RREADY=%0b",
                      req.ARADDR, req.ARPROT, req.ARVALID, req.RREADY), UVM_LOW)
        $display("=======================================================================================================================================");
    endtask
endclass
/*class driver extends uvm_driver#(seq_item);

    `uvm_component_utils(driver)

    virtual axi_inf.DRV vif;

    uvm_seq_item_pull_port #(seq_item) wr_port;
    uvm_seq_item_pull_port #(seq_item) rd_port;

    bit aw_seen;
    bit w_seen;


    function new(string name = "driver", uvm_component parent);
        super.new(name, parent);

        wr_port = new("wr_port", this);
        rd_port = new("rd_port", this);
    endfunction


    //========================================================
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual axi_inf.DRV)::get(this, "", "vif", vif)) begin
            `uvm_fatal("NO_VIF", "no interface found in driver")
        end

        aw_seen = 0;
        w_seen  = 0;
    endfunction


    //========================================================
    // Run Phase
    //========================================================
    task run_phase(uvm_phase phase);

        fork
            write_task();
            read_task();
        join_none

    endtask


    //========================================================
    // WRITE TASK
    //========================================================
    task write_task();

        seq_item req_w;

        forever begin

            wr_port.get_next_item(req_w);

            do_write(req_w);

            wr_port.item_done();

        end

    endtask


    //========================================================
    // WRITE
    //========================================================
    task do_write(seq_item req);

        //====================================================
        // AW and W arrive together
        //====================================================
        if (req.AWVALID && req.WVALID) begin

            fork
                drive_aw(req);
                drive_w(req);
            join

            aw_seen = 1;
            w_seen  = 1;

            `uvm_info(get_type_name(),
                $sformatf("WRITE DRIVER (AW + W): AWADDR=%0h WDATA=%0h WSTRB=%0h",
                          req.AWADDR,
                          req.WDATA,
                          req.WSTRB),
                UVM_LOW)

        end


        //====================================================
        // AW arrives only
        //====================================================
        else if (req.AWVALID && !req.WVALID) begin

            drive_aw(req);

            aw_seen = 1;

            `uvm_info(get_type_name(),
                $sformatf("WRITE DRIVER (AW only): AWADDR=%0h",
                          req.AWADDR),
                UVM_LOW)

        end


        //====================================================
        // W arrives only
        //====================================================
        else if (!req.AWVALID && req.WVALID) begin

            drive_w(req);

            w_seen = 1;

            `uvm_info(get_type_name(),
                $sformatf("WRITE DRIVER (W only): WDATA=%0h WSTRB=%0h",
                          req.WDATA,
                          req.WSTRB),
                UVM_LOW)

        end


        //====================================================
        // Neither AW nor W
        //====================================================
        else begin

            `uvm_warning(get_type_name(),
                "do_write called with neither AWVALID nor WVALID set")

        end


        //====================================================
        // AW and W both received
        //====================================================
        if (aw_seen && w_seen) begin

            // B channel is independent
            wait_bresp();

            aw_seen = 0;
            w_seen  = 0;
        end
    endtask


    task drive_aw(seq_item req);
        @(vif.drv);
        vif.drv.AWADDR  <= req.AWADDR;
        vif.drv.AWPROT  <= req.AWPROT;
        vif.drv.AWVALID <= req.AWVALID;

        do begin
            @(vif.drv);
        end
        while (!vif.drv.AWREADY);
        vif.drv.AWVALID <= 1'b0;
    endtask


    task drive_w(seq_item req);

        @(vif.drv);

        vif.drv.WDATA  <= req.WDATA;
        vif.drv.WSTRB  <= req.WSTRB;
        vif.drv.WVALID <= req.WVALID;
        do begin
            @(vif.drv);
        end
        while (!vif.drv.WREADY);
        vif.drv.WVALID <= 1'b0;

    endtask


    task wait_bresp();
        @(vif.drv);
        vif.drv.BREADY <= 1'b1;
        do begin
            @(vif.drv);
        end
        while (!vif.drv.BVALID);
        vif.drv.BREADY <= 1'b0;
        `uvm_info(get_type_name(),
            "WRITE RESPONSE RECEIVED",
            UVM_LOW)

    endtask

    task read_task();
        seq_item req_r;
        forever begin
            rd_port.get_next_item(req_r);
            do_read(req_r);
            rd_port.item_done();
        end
    endtask


    task do_read(seq_item req);

        fork
            begin
                @(vif.drv);
                vif.drv.ARADDR  <= req.ARADDR;
                vif.drv.ARPROT  <= req.ARPROT;
                vif.drv.ARVALID <= req.ARVALID;

                if (req.ARVALID) begin
                    do begin
                        @(vif.drv);
                    end
                    while (!vif.drv.ARREADY);
                end
                vif.drv.ARVALID <= 1'b0;

            end


            begin
                @(vif.drv);
                vif.drv.RREADY <= req.RREADY;
                if (req.RREADY) begin
                    do begin
                        @(vif.drv);
                    end
                    while (!vif.drv.RVALID);
                end
                vif.drv.RREADY <= 1'b0;
            end
        join


        `uvm_info(get_type_name(),
            $sformatf("READ DRIVER: ARADDR=%0h ARPROT=%0h ARVALID=%0b RREADY=%0b",
                      req.ARADDR,
                      req.ARPROT,
                      req.ARVALID,
                      req.RREADY),
            UVM_LOW)

    endtask

endclass*/
