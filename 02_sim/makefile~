.PHONY: sim
sim:
	@echo "-> COMPILING WITH VCS"
	@vcs -full64 -sverilog -debug_access+all -fsdb -f ./flist.f -l compile.log
	@echo "-> RUNNING SIMULATION"
	@./simv -l simulate.log

.PHONY: wave
wave:
	@echo "-> OPENING WAVEFORM IN VERDI"
	@$(VERDI_HOME)/bin/verdi -ssf wave.fsdb &

.PHONY: gui
gui:
	@echo "-> COMPILING WITH VCS"
	@vcs -full64 -sverilog -debug_access+all -fsdb -f ./flist.f -l compile.log
	@echo "-> OPENING VCS GUI"
	@./simv -gui &

.PHONY: clean
clean:
	@echo "-> CLEAN"
	@rm -rf simv simv.daidir csrc ucli.key *.vpd *.vcd *.fsdb *.log DVEfiles verdiLog novas.*

.PHONY: create_filelist
create_filelist:
	@rm -f flist.f
	@echo "# =============== Included testbench files ==============="
	@find ./../01_tb \( -name "*.sv" -o -name "*.v" -o -name "*.svh" \) -exec echo "Included file:" {} \;

	@echo "# =============== Included source code files ==============="
	@find ./../00_src \( -name "*.sv" -o -name "*.v" -o -name "*.svh" \) -exec echo "Included file:" {} \;

	@echo "-sverilog" >> flist.f
	@echo "-timescale=1ns/100ps" >> flist.f
	@echo "" >> flist.f

	@echo "# SOURCE CODE FILES" >> flist.f
	@find ./../00_src \( -name "*.v" -o -name "*.sv" -o -name "*.svh" \) \
	 | awk -F'/' '{print NF, $$0}' \
	 | sort -k1,1nr \
	 | cut -d' ' -f2- >> flist.f

	@echo "" >> flist.f
	@echo "# TESTBENCH FILES" >> flist.f
	@find ./../01_tb \( -name "*.v" -o -name "*.sv" -o -name "*.svh" \) \
	 | awk -F'/' '{print NF, $$0}' \
	 | sort -k1,1nr \
	 | cut -d' ' -f2- >> flist.f
