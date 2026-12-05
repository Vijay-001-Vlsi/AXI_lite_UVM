`include "defines.svh"

package axi_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `include "seq_item.sv"

  `include "rd_seq.sv"
  `include "wr_seq.sv"

  `include "sequencer.sv"
  `include "driver.sv"

  `include "input_monitor.sv"
  `include "output_monitor.sv"

  `include "active_agent.sv"
  `include "passive_agent.sv"

  `include "scoreboard.sv"
  `include "coverage.sv"

  `include "environment.sv"

//  `include "tests/test_write.sv"
  //`include "tests/test_read.sv"
  //`include "tests/test_parallel.sv"
  `include "test.sv"

endpackage
