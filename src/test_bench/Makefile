VCS        := vcs
SIMV       := simv
FILELIST   := files.f
UVM_OPTS   := -ntb_opts uvm-1.2
VCS_FLAGS  := -sverilog -full64 -debug_access+all -kdb -lca $(UVM_OPTS)
LOGDIR     := logs
COVDIR     := coverage_report
NUM_SEEDS  := 5

.PHONY: all compile run regression clean covreport help

all: compile run

compile:
	$(VCS) $(VCS_FLAGS) -f $(FILELIST) -o $(SIMV)

run: compile
	mkdir -p $(LOGDIR)
	./$(SIMV) -cm line+cond+fsm+branch+tgl +UVM_TESTNAME=test -l $(LOGDIR)/run.log

regression: compile
	mkdir -p $(LOGDIR)
	@for seed in $(shell seq 1 $(NUM_SEEDS)); do \
	  echo "=== Running seed $$seed ==="; \
	  ./$(SIMV) -cm line+cond+fsm+branch+tgl +UVM_TESTNAME=test +ntb_random_seed=$$seed -l $(LOGDIR)/run_seed$$seed.log; \
	done
	@echo "=== Regression summary ==="
	@for seed in $(shell seq 1 $(NUM_SEEDS)); do \
	  if grep -q "TEST PASSED" $(LOGDIR)/run_seed$$seed.log; then \
	    echo "seed $$seed : PASS"; \
	  else \
	    echo "seed $$seed : FAIL"; \
	    grep "UVM_ERROR" $(LOGDIR)/run_seed$$seed.log | tail -5; \
	  fi; \
	done

covreport:
	urg -dir simv.vdb -report $(COVDIR)

clean:
	rm -rf $(SIMV) $(SIMV).daidir csrc *.vdb ucli.key vc_hdrs.h $(LOGDIR) $(COVDIR) DVEfiles novas.* *.log inter.vpd

