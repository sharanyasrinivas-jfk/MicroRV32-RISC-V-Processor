#################################################################################################################################
##   _______   _                      __     __             _
##  / ___/ /  (_)__  __ _  __ _____  / /__  / /  ___  ___ _(_)___ TM
## / /__/ _ \/ / _ \/  ' \/ // / _ \/  '_/ / /__/ _ \/ _ `/ / __/                            ////  O P E N - S O U R C E ////
## \___/_//_/_/ .__/_/_/_/\_,_/_//_/_/\_\ /____/\___/\_, /_/\__/
##           /_/                                    /___/                                              chipmunklogic.com
#################################################################################################################################
#################################################################################################################################
# File Name        : Makefile
# Author           : SharanyaS
# Description      : Makefile to build the MicroRV32 subsystem with Instruction & Data memories.
#                    With this Makefile, you can:
#                    - Compile assembly programs and generate the pgm/data binaries with urvasm.
#                    - Generate IRAM and DRAM with the generated firmware binary.
#                    - Compile and simulate the core with firmware (HW-SW co-RTL-sim), and dump results.
#                    - Run regression test suite to validate the core.
#                    - On-board testing:
#                         - Synthesis, implementation for Xilinx FPGAs.
#                         - Generate bitstream & burn to the FPGA.
#                         - Flash the binary to the target (MicroRV32 on FPGA) using urvFlash.
#                    - Compile and build CoreMark® CPU Benchmark and generate the binary for on-board validation/simulation.
#                    - Compile and build Dhrystone CPU Benchmark and generate the binary for on-board validation/simulation.
#                    - Compile and build Standard RISC-V Test pgms (by riscv.org) with GCC for on-board validation/simulation.
#
# Last Modified on : Aug-2026
# Compatibility    : Linux/Unix, Windows require terminal programs like MSYS/Gitbash
#                    ModelSim/QuestaSim for RTL simulation
#                    MicroRV32 SW toolchain for ASM compiling, flashing MicroRV32
#                    Xilinx FPGA + Vivado for FPGA implementation
#                    RISC-V GNU GCC 14.2.0 tested
# Notes            : Items marked as [CONFIGURE] must be configured before invoking this Makefile.
#
# Copyright        : Open-source license, see LICENSE.
#################################################################################################################################

# Default target
.DEFAULT_GOAL := help

# Define shell
.ONESHELL:
SHELL:=/bin/bash

# [CONFIGURE] Python env path
#PYTHON:=~/my_workspace/python/myenv/bin/python
#PYTHON:=python

# Auto-detects python3/python on PATH
#
# NOTE if you use a venv: this just picks up whatever python3/python is first on PATH at the
# moment make runs. If your required packages are in a venv, activate it first in the SAME shell
# before running make (`source /path/to/venv/bin/activate`) so the venv's bin/ is what gets found here
# otherwise this will silently resolve to the system python instead, which won't have those packages.
PYTHON ?= $(shell command -v python3 2>/dev/null || command -v python 2>/dev/null)

# Define directories
SRC_DIR    = $(shell pwd)/src
SIM_DIR    = $(shell pwd)/sim
SYNTH_DIR  = $(shell pwd)/synth
SCRIPT_DIR = $(shell pwd)/scripts
ASM_DIR    = $(shell pwd)/assembler
COREMK_DIR = $(shell pwd)/coremark
DHRYST_DIR = $(shell pwd)/dhrystone
RVTEST_DIR = $(shell pwd)/riscv_tests
DUMP_DIR   = $(shell pwd)/dump
FL_DIR     = $(shell pwd)/filelist
FLASH_DIR  = $(shell pwd)/urvFlash

# List of RISC-V Test Programs
RVTESTS := median memcpy multiply qsort rsort towers

##### Make variables default values  ####
# GUI/Command line simulation
GUI  = 0
# IRAM/DRAM size in bytes
ISZ  = 1024
DSZ  = 1024
# Data width in RAMs
DTW  = 32
# Offset address in IRAM
OFT  = 0
# Assembly pgm passed to asm2bin
ASM  = 01_test_regfile.s
# CoreMark target arch; rv32im = M-extension enabled (HW mul/div)
ARCH = rv32i
# CoreMark/Dhrystone iterations, and CoreMark/Dhrystone/RISC-V test clock speed (MHz), override;
# empty = don't touch, use whatever's already in that program's own Makefile
ITER_CMK  =
ITER_DHRY =
CLK       =
# urvFlash flags
URF  =
# urvasm flags; -pcrel to generate relocatable (text) binary by default
ASMF = -pcrel
# RVTEST flags
PGM = median
#DATE = $$(date +'%d_%m_%Y') # Date in DD-MM-YYY

# Derived shell variables
IDPT = $(shell expr \( $(ISZ) + 3 \) / 4)# Depth of IRAM
DDPT = $(shell expr \( $(DSZ) + 3 \) / 4)# Depth of DRAM
IDPT_2n = $(shell n=$(IDPT); i=0; while [ $$((1 << $$i)) -lt $$n ]; do i=$$((i+1)); done; echo $$((1 << $$i)))
DDPT_2n = $(shell n=$(DDPT); i=0; while [ $$((1 << $$i)) -lt $$n ]; do i=$$((i+1)); done; echo $$((1 << $$i)))
ISZ_2n = $(shell expr $(IDPT_2n) \* 4)# Size of IRAM
DSZ_2n = $(shell expr $(DDPT_2n) \* 4)# Size of DRAM

# Bash/GUI Mode Selection
ifneq ($(GUI), 1)
BASH_FLAG = -c
else
BASH_FLAG =
endif

# Questasim flags
TOP        = urv_subsystem_top
VLOG_FLAGS =
VSIM_FLAGS = $(BASH_FLAG) -voptargs="+acc -O0" -logfile "$(SIM_DIR)/vsim.log" -do "do "run.do""

#--------------------------------------------------------------------------------------------------------------------------------
# Targets and Recipes
#--------------------------------------------------------------------------------------------------------------------------------
.PHONY: help configurator build_sim build_synth build_dump check_asm check_sim check_synth check_flash check_arch compile qcompile sim check_diff diff run_all asm2bin cmk2bin dhry2bin rvt2bin genram build coremark dhryst rvtest synth burn flash listasm listrvtest regress clean deep_clean asm_clean cmk_clean dhry_clean rvt_clean build_clean synth_clean full_clean sweep

# Help and usage
help:
	@echo ""
	@echo "MicroRV32 Subsystem Builder Makefile - Chipmunk Logic™ "
	@echo ""
	@echo "HELP"
	@echo "===="
	@echo "CONFIGURATOR"
	@echo "------------"
	@echo "1.  make configurator                                           -- Interactive menu to configure URV core & subsystem"
	@echo ""
	@echo "BUILD, COMPILE & SIMULATE"
	@echo "-------------------------"
	@echo "1.  make listasm                                                -- To display the list of example ASM programs"
	@echo "2.  make asm2bin ASM=<assembly file> ASMF=<>                    -- To compile an eg. ASM program with assembler and generate the binaries"
	@echo "3.  make genram ISZ=<IRAM size> DSZ=<DRAM size> OFT=<PC_INIT>   -- To generate IRAM & DRAM with binaries initialized"
	@echo "4.  make compile                                                -- To clean compile the URV subsystem RTL database"
	@echo "5.  make qcompile                                               -- To compile without clean"
	@echo "6.  make build ASM=<> ISZ=<> DSZ=<> OFT=<>                      -- To build the URV subsystem with FW: asm2bin + genram + compile"
	@echo "7.  make sim GUI=0/1                                            -- To simulate the URV subsystem"
	@echo "8.  make run_all GUI=0/1                                        -- To clean + compile + simulate"
	@echo ""
	@echo "BENCHMARKS & C PROGRAMS"
	@echo "-----------------------"
	@echo "1.  make coremark ISZ=<IRAM size> DSZ=<DRAM size> ARCH=<ISA>              -- To build CoreMark® CPU Benchmark"
	@echo "2.  make dhryst ISZ=<IRAM size> DSZ=<DRAM size> ARCH=<ISA>                -- To build Dhrystone CPU Benchmark"
	@echo "3.  make listrvtest                                                       -- To display the list of example RISC-V Test Programs in C"
	@echo "4.  make rvtest ISZ=<IRAM size> DSZ=<DRAM size> PGM=<Program> ARCH=<ISA>  -- To build RISC-V Test Program in C"
	@echo ""
	@echo "SYNTHESIS & FPGA VALIDATION"
	@echo "---------------------------"
	@echo "1.  make build_synth                             -- To generate a basic synthesis setup for Xilinx Vivado"
	@echo "2.  make synth                                   -- To perform synthesis, implementation, and generate bitfile"
	@echo "3.  make burn                                    -- To write the generated bitfile to the target FPGA"
	@echo "4.  make flash SP=<port> BAUD=<baudrate> URF=<>  -- To flash the program binary via serial port to the target"
	@echo ""
	@echo "CLEANERS"
	@echo "--------"
	@echo "1.  make clean        -- To clean sim + dump files"
	@echo "2.  make deep_clean   -- To clean sim + dump + generated RAM files"
	@echo "3.  make asm_clean    -- To clean ASM build files"
	@echo "4.  make cmk_clean    -- To clean CoreMark build files"
	@echo "5.  make dhry_clean   -- To clean Dhrystone build files"
	@echo "6.  make rvt_clean    -- To clean RISC-V Test Program build files"
	@echo "7.  make build_clean  -- To perform deep_clean + asm_clean + cmk_clean + dhry_clean + rvt_clean"
	@echo "8.  make synth_clean  -- To clean synth files"
	@echo "9.  make full_clean   -- To perform full clean = build_clean + synth_clean"
	@echo "10. make sweep        -- To perform full_clean + clear any left over regression dumps"
	@echo ""
	@echo "REGRESSION & CHECKERS"
	@echo "---------------------"
	@echo "1.  make regress      -- To run regressions and dump the results"
	@echo "2.  make diff         -- To diff simulation dumps of example ASM program with golden reference"
	@echo ""
	@echo "NOTES:"
	@echo "1) Pay attention to all errors/warnings of build before proceeding ahead..."
	@echo "2) Default values of flags:"
	@echo "   ASM=01_test_regfile.s"
	@echo "   ISZ/DSZ=1024"
	@echo "   OFT=0"
	@echo "   GUI=0"
	@echo "   ARCH=rv32i"
	@echo "   OFT, PC_INIT, .origin in ASM programs have constraints, refer to: doc/build_notes.txt"
	@echo "3) ASM flags (ASMF) available are: -pcrel. It is added by default for relocatable program binary."
	@echo "   Override ASMF=<empty> to create non-relocatable program binary"
	@echo "   For more details, refer to: urvasm_imanual.pdf"
	@echo "4) Flash flags (URF) available are -cleanimem, -reloc <addr>, -rebootonly"
	@echo "   For more details, refer to: Programming_MicroRV32_with_urvFlash.pdf"
	@echo "5) [Units] Baudrate = bps, IRAM/DRAM size = bytes"
	@echo ""

# configurator
.PHONY: configurator
configurator:
	$(PYTHON) ./configurator/configurator.py

# build_sim
build_sim:
	if [ ! -d $(SIM_DIR) ]; then echo "| MAKE URV: sim directory doesn't exist..."; \
		echo "| MAKE_URV: Building sim directory..."; \
		echo ""; \
		mkdir -pv $(SIM_DIR); \
	else \
		echo ""; \
		echo "| MAKE_URV: sim directory FOUND..."; \
		echo ""; \
	fi

# build_synth
build_synth: synth_clean
	if [ ! -d $(SYNTH_DIR) ]; then echo "| MAKE URV: synth directory doesn't exist..."; \
		echo "| MAKE_URV: Building synth directory..."; \
		echo ""; \
		mkdir -pv $(SYNTH_DIR); \
	else \
		echo ""; \
		echo "| MAKE_URV: synth directory FOUND..."; \
		echo ""; \
	fi
	@cp $(SCRIPT_DIR)/synth_setup/write_bitstream.tcl $(SYNTH_DIR)/
	@cp $(SCRIPT_DIR)/synth_setup/run_synth.tcl $(SYNTH_DIR)/
	@mkdir -pv $(SYNTH_DIR)/rtl_src
	@mkdir -pv $(SYNTH_DIR)/xdc
	@cp -r $(SRC_DIR)/* $(SYNTH_DIR)/rtl_src/
	@rm -rf $(SYNTH_DIR)/rtl_src/memory/model
	@echo ""
	@echo "| MAKE_URV: Synthesis setup ready, please make appropriate changes to tcl/src/xdc files in ./synth folder before synthesising..."

# build_dump
build_dump:
	@echo ""
	@echo "| MAKE_URV: Building dump directory..."
	@echo ""
	@mkdir -pv $(DUMP_DIR)

# check_asm
check_asm:
	@if [ -z "$(ASM)" ]; then \
		echo "| MAKE_URV: Assembler launch aborted because ASM is empty!!"; \
		exit 1; \
	fi

# check_sim
check_sim:
	#$(shell test $(SIM_DIR) || echo "| MAKE_URV: sim directory not found - please compile first. OR run make help")
	if [ -d $(SIM_DIR) ]; then echo "| MAKE URV: sim library found..."; fi
	if [ ! -d $(SIM_DIR) ]; then echo "| MAKE URV: sim library NOT FOUND!... please compile first. OR run make help"; exit 1; fi

# check_synth
check_synth:
	#$(shell test $(SYNTH_DIR) || echo "| MAKE_URV: synth directory not found - please build_synth first. OR run make help")
	if [ -d $(SYNTH_DIR) ]; then echo "| MAKE URV: synth directory found..."; fi
	if [ ! -d $(SYNTH_DIR) ]; then echo "| MAKE URV: synth directory NOT FOUND!... please build_synth first. OR run make help"; exit 1; fi

# check_flash
check_flash:
	@if [ -z "$(SP)" ]; then \
		echo "| MAKE_URV: **CRITICAL ERROR** Flasher launch aborted because SP is empty!!"; \
		exit 1; \
	fi
	@if [ -z "$(BAUD)" ]; then \
		echo "| MAKE_URV: **CRITICAL ERROR** Flasher launch aborted because BAUD is empty!!"; \
		exit 1; \
	fi

# check_arch
check_arch:
	@if [ "$(ARCH)" = "rv32im" ]; then \
		if grep -qE '^`define[[:space:]]+MULTDIV\b' $(SRC_DIR)/include/urv_core_macros.svh; then \
			echo "| MAKE_URV: ARCH=rv32im, MULTDIV is enabled -- HW Multiplier/Divider will be exercised."; \
		else \
			echo "| MAKE_URV: **CRITICAL ERROR** ARCH=rv32im requires MULTDIV to be defined in the core"; \
			echo "             macros, else these opcodes will be misdecoded by the core."; \
			echo "             Run make configurator, or manually update MULTDIV, to fix this."; \
			exit 1; \
		fi; \
	fi

# compile
compile: clean build_sim
	@echo ""
	@echo "| MAKE_URV: Compiling design..."
	@echo ""
	@set -e
	vlog -logfile $(SIM_DIR)/vlog.log $(VLOG_FLAGS) -work $(SIM_DIR)/work -f "$(FL_DIR)/all_design_src_files.txt"

# qcompile
qcompile: build_sim
	@echo ""
	@echo "| MAKE_URV: Compiling design..."
	@echo ""
	@set -e
	vlog -logfile $(SIM_DIR)/vlog.log $(VLOG_FLAGS) -work $(SIM_DIR)/work -f "$(FL_DIR)/all_design_src_files.txt"

# sim
sim: check_sim build_dump
	@echo ""
	@echo "| MAKE_URV: Removing dump files, if any..."
	@echo ""
	@rm -rf $(DUMP_DIR)/*
	@echo ""
	@if [ -e $(SCRIPT_DIR)/run.do ]; then \
		cp $(SCRIPT_DIR)/run.do ./; \
		echo "| MAKE_URV: DO file found... copying..."; \
	else \
		echo "| MAKE_URV: No DO file found..."; \
	fi
	@echo "| MAKE_URV: Simulating design..."
	@echo ""
	vsim $(VSIM_FLAGS) $(SIM_DIR)/work.$(TOP) -t ns
	@rm -f $(shell pwd)/*.do
	@mv -f $(shell pwd)/*.vcd $(DUMP_DIR) 2>/dev/null; true
	@mv -f $(shell pwd)/*_dump.txt $(DUMP_DIR) 2>/dev/null; true

# check_diff
check_diff:
	if [ ! -d $(ASM_DIR)/asm_pgm_dump_ref/ ]; then echo "| MAKE URV: ref dump NOT FOUND! please recheck ASM source..."; exit 1; fi
	if [ ! -d $(DUMP_DIR) ]; then echo " MAKE URV: dump NOT FOUND! please run simulation first..."; exit 1; fi

# diff
diff: check_diff
	@echo ""
	@echo "| MAKE_URV: Invoking diff tool to verify the dumps with golden reference dumps after simulation..."
	@rm -rf $(DUMP_DIR)/ref
	@mkdir -v $(DUMP_DIR)/ref
	@cp -f $(ASM_DIR)/asm_pgm_dump_ref/*_dump.txt $(DUMP_DIR)/ref/
	@bash $(SCRIPT_DIR)/check_diff.sh

# run_all
run_all: compile sim

# asm2bin
asm2bin: check_asm asm_clean
	@echo ""
	@echo "| MAKE_URV: Invoking urvasm Assembler..."
	@echo ""
	@set -e
	@cp $(ASM_DIR)/example_programs/$(ASM) $(ASM_DIR)/sample.s
	$(PYTHON) $(ASM_DIR)/urvasm.py -file=$(ASM_DIR)/sample.s $(ASMF)
	@mkdir $(ASM_DIR)/asm_pgm_dump_ref
	@cp -f $(ASM_DIR)/example_programs/test_results/$(ASM)/*_dump.txt $(ASM_DIR)/asm_pgm_dump_ref/
	@echo "The program built by the assembler is: $(ASM)" > $(ASM_DIR)/asm_pgm_info.txt
	$(PYTHON) $(SCRIPT_DIR)/decode_offsetaddr.py $(ASM_DIR)/sample_imem.bin $(ASM_DIR)/sample_imem_offsetaddr.txt
	$(PYTHON) $(SCRIPT_DIR)/decode_offsetaddr.py $(ASM_DIR)/sample_dmem.bin $(ASM_DIR)/sample_dmem_offsetaddr.txt

# cmk2bin
cmk2bin: asm_clean cmk_clean check_arch
	@echo ""
	@echo "CoreMark® CPU Benchmark Build"
	@echo "-----------------------------"
	@echo "This will compile the CoreMark and build the MicroRV32 subsystem with the CoreMark binaries initialized on RAMs."
	@echo ""
	@echo "PRE-REQUISITES to build CoreMark for MicroRV32 subsystem"
	@echo "1. Configure the test parameters and environment in CoreMark Makefile."
	@echo "   . ITERATIONS     = <no. of CoreMark iterations to be performed>"
	@echo "   . CLOCKS_PER_SEC = <Core clock speed>"
	@echo "2. Configure CoreMark linker.ld."
	@echo "   . IRAM ORIGIN = 0x00000000"
	@echo "   . IRAM LENGTH = ISZ = $(ISZ) bytes, min. 32 kB"
	@echo "   . DRAM ORIGIN = 0x80000000"
	@echo "   . DRAM LENGTH = DSZ = $(DSZ) bytes, min. 8 kB"
	@echo "3. Configure the URV subsystem macros:"
	@echo "   . BENCHMARK     = Enabled"
	@echo "   . DBGUART       = Enabled"
	@echo "   . DBGUART_BRATE = <Targetted baudrate>"
	@echo "   . FCLK          = CLOCKS_PER_SEC"
	@echo "   . IRAM_SIZE     = ISZ = $(ISZ) bytes = IRAM LENGTH, min. 32 kB"
	@echo "   . DRAM_SIZE     = DSZ = $(DSZ) bytes = DRAM LENGTH, min. 8 kB"
	@echo "   . SUBSYS_DBG    = Enabled if RTL simulation is required"
	@echo "4. Configure CPU Core macros:"
	@echo "   . PC_INIT           = 0x00000000"
	@echo "   . SIMEXIT_INSTR_END = Enabled if you require RTL simulation with exit on END"
	@if [ "$(ARCH)" = "rv32im" ]; then \
		echo "   . MULTDIV           = Must be enabled (ARCH=rv32im requires the HW Multiplier/Divider)"; \
	fi
	@echo ""
	@read -p "Press ENTER to continue... ELSE ctrl+C to break... OR run make configurator to setup CoreMark build easily!" dummy
	@echo ""
	@echo "| MAKE_URV: Building CoreMark for the system..."
	@echo ""
	@set -e
	@master_dir=$$(pwd); \
	cd $(COREMK_DIR); \
	extra=""; \
	[ -n "$(ITER_CMK)" ] && extra="$$extra ITERATIONS=$(ITER_CMK)"; \
	[ -n "$(CLK)" ] && extra="$$extra CLOCKS_PER_SEC=$$(( $(CLK) * 1000000 ))"; \
	make all ARCH=$(ARCH) $$extra; \
	cd "$$master_dir"
	@echo ""
	$(PYTHON) $(SCRIPT_DIR)/bin2urvbin.py -binfile $(COREMK_DIR)/coremark_urv_iram.bin -outfile $(ASM_DIR)/sample_imem.bin -offsetaddr 0x0
	$(PYTHON) $(SCRIPT_DIR)/bin2urvbin.py -binfile $(COREMK_DIR)/coremark_urv_dram.bin -outfile $(ASM_DIR)/sample_dmem.bin -offsetaddr 0x0
	@echo ""
	bash $(SCRIPT_DIR)/bin2hextxt.sh $(COREMK_DIR)/coremark_urv_iram.bin $(ASM_DIR)/sample_imem_hex.txt
	bash $(SCRIPT_DIR)/bin2hextxt.sh $(COREMK_DIR)/coremark_urv_dram.bin $(ASM_DIR)/sample_dmem_hex.txt
	@echo "The program built by the Make is: CoreMark " > $(ASM_DIR)/asm_pgm_info.txt
	@echo "0x00000000" > $(ASM_DIR)/sample_imem_offsetaddr.txt
	@echo "0x00000000" > $(ASM_DIR)/sample_dmem_offsetaddr.txt
	@echo ""
	@echo "| MAKE_URV: Finished building the CoreMark !!!"
	@echo ""

# dhry2bin
dhry2bin: asm_clean dhry_clean check_arch
	@echo ""
	@echo "Dhrystone CPU Benchmark Build"
	@echo "-----------------------------"
	@echo "This will compile the Dhrystone and build the MicroRV32 subsystem with the Dhrystone binaries initialized on RAMs."
	@echo ""
	@echo "PRE-REQUISITES to build Dhrystone for MicroRV32 subsystem"
	@echo "1. Configure the test parameters and environment in Dhrystone Makefile."
	@echo "   . ITERATIONS     = <no. of Dhrystone runs to be performed>"
	@echo "   . CLOCKS_PER_SEC = <Core clock speed>"
	@echo "2. Configure Dhrystone linker.ld."
	@echo "   . IRAM ORIGIN = 0x00000000"
	@echo "   . IRAM LENGTH = ISZ = $(ISZ) bytes, min. 32 kB"
	@echo "   . DRAM ORIGIN = 0x80000000"
	@echo "   . DRAM LENGTH = DSZ = $(DSZ) bytes, min. 32 kB"
	@echo "3. Configure the URV subsystem macros:"
	@echo "   . BENCHMARK     = Enabled"
	@echo "   . DBGUART       = Enabled"
	@echo "   . DBGUART_BRATE = <Targetted baudrate>"
	@echo "   . FCLK          = CLOCKS_PER_SEC"
	@echo "   . IRAM_SIZE     = ISZ = $(ISZ) bytes = IRAM LENGTH, min. 32 kB"
	@echo "   . DRAM_SIZE     = DSZ = $(DSZ) bytes = DRAM LENGTH, min. 32 kB"
	@echo "   . SUBSYS_DBG    = Enabled if RTL simulation is required"
	@echo "4. Configure CPU Core macros:"
	@echo "   . PC_INIT           = 0x00000000"
	@echo "   . SIMEXIT_INSTR_END = Enabled if you require RTL simulation with exit on END"
	@if [ "$(ARCH)" = "rv32im" ]; then \
		echo "   . MULTDIV           = Must be enabled (ARCH=rv32im requires the HW Multiplier/Divider)"; \
	fi
	@echo ""
	@read -p "Press ENTER to continue... ELSE ctrl+C to break... OR run make configurator to setup Dhrystone build easily!" dummy
	@echo ""
	@echo "| MAKE_URV: Building Dhrystone for the system..."
	@echo ""
	@set -e
	@master_dir=$$(pwd); \
	cd $(DHRYST_DIR); \
	extra=""; \
	[ -n "$(ITER_DHRY)" ] && extra="$$extra ITERATIONS=$(ITER_DHRY)"; \
	[ -n "$(CLK)" ] && extra="$$extra CLOCKS_PER_SEC=$$(( $(CLK) * 1000000 ))"; \
	make all ARCH=$(ARCH) $$extra; \
	cd "$$master_dir"
	@echo ""
	$(PYTHON) $(SCRIPT_DIR)/bin2urvbin.py -binfile $(DHRYST_DIR)/dhrystone_urv_iram.bin -outfile $(ASM_DIR)/sample_imem.bin -offsetaddr 0x0
	$(PYTHON) $(SCRIPT_DIR)/bin2urvbin.py -binfile $(DHRYST_DIR)/dhrystone_urv_dram.bin -outfile $(ASM_DIR)/sample_dmem.bin -offsetaddr 0x0
	@echo ""
	bash $(SCRIPT_DIR)/bin2hextxt.sh $(DHRYST_DIR)/dhrystone_urv_iram.bin $(ASM_DIR)/sample_imem_hex.txt
	bash $(SCRIPT_DIR)/bin2hextxt.sh $(DHRYST_DIR)/dhrystone_urv_dram.bin $(ASM_DIR)/sample_dmem_hex.txt
	@echo "The program built by the Make is: Dhrystone " > $(ASM_DIR)/asm_pgm_info.txt
	@echo "0x00000000" > $(ASM_DIR)/sample_imem_offsetaddr.txt
	@echo "0x00000000" > $(ASM_DIR)/sample_dmem_offsetaddr.txt
	@echo ""
	@echo "| MAKE_URV: Finished building the Dhrystone !!!"
	@echo ""

# rvt2bin
rvt2bin: asm_clean rvt_clean check_arch
	@echo ""
	@echo "RISC-V Test Program Build"
	@echo "-------------------------"
	@echo "This will compile the test program and build the MicroRV32 subsystem with the binaries initialized on RAMs."
	@echo ""
	@echo "PRE-REQUISITES to build the test program for MicroRV32 subsystem"
	@echo "1. Configure the test parameters and environment in the program's Makefile."
	@echo "   . CLOCK_SPEED_MHZ = <Core clock speed, in MHz>"
	@echo "   . ITERATIONS is not supported/used by these test programs' C source"
	@echo "2. Configure the program's linker.ld."
	@echo "   . IRAM ORIGIN = 0x00000000"
	@echo "   . IRAM LENGTH = ISZ = $(ISZ) bytes, min. 16 kB"
	@echo "   . DRAM ORIGIN = 0x80000000"
	@echo "   . DRAM LENGTH = DSZ = $(DSZ) bytes, min. 16 kB (assumes data set <= 1024)"
	@echo "3. Configure the URV subsystem macros:"
	@echo "   . BENCHMARK     = Enabled"
	@echo "   . DBGUART       = Enabled"
	@echo "   . DBGUART_BRATE = <Targetted baudrate>"
	@echo "   . FCLK          = CLOCKS_PER_SEC"
	@echo "   . IRAM_SIZE     = ISZ = $(ISZ) bytes = IRAM LENGTH, min. 16 kB"
	@echo "   . DRAM_SIZE     = DSZ = $(DSZ) bytes = DRAM LENGTH, min. 16 kB"
	@echo "   . SUBSYS_DBG    = Enabled if RTL simulation is required"
	@echo "4. Configure CPU Core macros:"
	@echo "   . PC_INIT           = 0x00000000"
	@echo "   . SIMEXIT_INSTR_END = Enabled if you require RTL simulation with exit on END"
	@if [ "$(ARCH)" = "rv32im" ]; then \
		echo "   . MULTDIV           = Must be enabled (ARCH=rv32im requires the HW Multiplier/Divider)"; \
	fi
	@echo ""
	@read -p "Press ENTER to continue... ELSE ctrl+C to break" dummy
	@echo ""
	@echo "| MAKE_URV: Building the test program for the system..."
	@echo ""
	@set -e
	@master_dir=$$(pwd); \
	cd $(RVTEST_DIR)/$(PGM); \
	extra=""; \
	[ -n "$(CLK)" ] && extra="$$extra CLOCK_SPEED_MHZ=$(CLK)"; \
	make all ARCH=$(ARCH) $$extra; \
	cd "$$master_dir"
	@echo ""
	$(PYTHON) $(SCRIPT_DIR)/bin2urvbin.py -binfile $(RVTEST_DIR)/$(PGM)/$(PGM)_urv_iram.bin -outfile $(ASM_DIR)/sample_imem.bin -offsetaddr 0x0
	$(PYTHON) $(SCRIPT_DIR)/bin2urvbin.py -binfile $(RVTEST_DIR)/$(PGM)/$(PGM)_urv_dram.bin -outfile $(ASM_DIR)/sample_dmem.bin -offsetaddr 0x0
	@echo ""
	bash $(SCRIPT_DIR)/bin2hextxt.sh $(RVTEST_DIR)/$(PGM)/$(PGM)_urv_iram.bin $(ASM_DIR)/sample_imem_hex.txt
	bash $(SCRIPT_DIR)/bin2hextxt.sh $(RVTEST_DIR)/$(PGM)/$(PGM)_urv_dram.bin $(ASM_DIR)/sample_dmem_hex.txt
	@echo "The program built by the Make is: RISC-V Test Program - $(PGM) " > $(ASM_DIR)/asm_pgm_info.txt
	@echo "0x00000000" > $(ASM_DIR)/sample_imem_offsetaddr.txt
	@echo "0x00000000" > $(ASM_DIR)/sample_dmem_offsetaddr.txt
	@echo ""
	@echo "| MAKE_URV: Finished building the RISC-V Test Program - $(PGM) !!!"
	@echo ""

# genram
genram:
	@set -e
	@echo ""
	@echo "| MAKE URV: Analyzing binary files for Instruction & Data RAM offset addresses..."
	@imem_offsetaddr=$$(cat $(ASM_DIR)/sample_imem_offsetaddr.txt); \
	echo "| MAKE URV: Parsed program offset address         = $$imem_offsetaddr"; \
	echo "| MAKE URV: User requested program offset address = 0x$$(printf '%08X' $$(($(OFT))))";\
	dmem_offsetaddr=$$(cat $(ASM_DIR)/sample_dmem_offsetaddr.txt); \
	echo "| MAKE URV: Parsed data offset address            = $$dmem_offsetaddr"
	@echo ""
	@echo "| MAKE_URV: Invoking GENRAM to generate Instruction RAM with program binary initialized..."
	@echo ""
	$(PYTHON) $(SCRIPT_DIR)/urvgenram.py $(ASM_DIR)/sample_imem_hex.txt $(SRC_DIR)/memory/model/ram.sv iram $(IDPT) $(DTW) $(OFT) 0
	@mv $(SRC_DIR)/memory/model/iram.sv $(SRC_DIR)/memory/iram.sv
	@echo ""
	@echo ""
	@echo "| MAKE_URV: Invoking GENRAM to generate Data RAM with data binary initialized..."
	@echo ""
	$(PYTHON) $(SCRIPT_DIR)/urvgenram.py $(ASM_DIR)/sample_dmem_hex.txt $(SRC_DIR)/memory/model/dram_model.sv dram $(DDPT) $(DTW) $(OFT) 1
	@mv $(SRC_DIR)/memory/model/dram_b*.sv $(SRC_DIR)/memory/
	@mv $(SRC_DIR)/memory/model/dram_4x8.sv $(SRC_DIR)/memory/dram_4x8.sv
	@echo ""
	@echo "| MAKE_URV: Generating wrapper for Instruction RAM..."
	@echo ""
	$(PYTHON) $(SCRIPT_DIR)/urvgenwrap.py $(SRC_DIR)/memory/model/iram_top_model.sv imem_top $(IDPT) $(DTW) 0
	@mv $(SRC_DIR)/memory/model/imem_top.sv $(SRC_DIR)/memory/imem_top.sv
	@echo ""
	@echo ""
	@echo "| MAKE_URV: Generating wrapper for Data RAM..."
	@echo ""
	$(PYTHON) $(SCRIPT_DIR)/urvgenwrap.py $(SRC_DIR)/memory/model/dmem_top_model.sv dmem_top $(DDPT) $(DTW) 1
	@mv $(SRC_DIR)/memory/model/dmem_top.sv $(SRC_DIR)/memory/dmem_top.sv
	@echo ""
	@echo "| MAKE_URV: Generation of RAMs successfully completed."
	@echo ". IRAM size = $(ISZ_2n) Bytes"
	@echo ". DRAM size = $(DSZ_2n) Bytes"

# build
build: asm2bin genram compile
	@bash $(SCRIPT_DIR)/check_iram_dram_sync.sh $(ISZ_2n) $(DSZ_2n)

# coremark
coremark: cmk2bin genram compile
	@echo ""
	@echo "| MAKE_URV: Built the system with CoreMark® successfully!!"
	@echo ""
	@echo "  SUMMARY"
	@echo "  -------"
	@echo ". Compiled the CoreMark and generated the binary for URV."
	@echo ". Generated IRAM and DRAM with the CoreMark binary initialized."
	@echo "  IRAM size = $(ISZ_2n) Bytes"
	@echo "  DRAM size = $(DSZ_2n) Bytes"
	@echo "  Program binary offset address = 0x00000000 @IRAM"
	@echo "  Data binary offset address    = 0x00000000 @DRAM"
	@echo ". Compiled the URV subsystem successfully."
	@echo ""
	@bash $(SCRIPT_DIR)/check_iram_dram_sync.sh $(ISZ_2n) $(DSZ_2n)

# dhrystone
dhryst: dhry2bin genram compile
	@echo ""
	@echo "| MAKE_URV: Built the system with Dhrystone successfully!!"
	@echo ""
	@echo "  SUMMARY"
	@echo "  -------"
	@echo ". Compiled the Dhrystone and generated the binary for URV."
	@echo ". Generated IRAM and DRAM with the Dhrystone binary initialized."
	@echo "  IRAM size = $(ISZ_2n) Bytes"
	@echo "  DRAM size = $(DSZ_2n) Bytes"
	@echo "  Program binary offset address = 0x00000000 @IRAM"
	@echo "  Data binary offset address    = 0x00000000 @DRAM"
	@echo ". Compiled the URV subsystem successfully."
	@echo ""
	@bash $(SCRIPT_DIR)/check_iram_dram_sync.sh $(ISZ_2n) $(DSZ_2n)

# rvtest
rvtest: rvt2bin genram compile
	@echo ""
	@echo "| MAKE_URV: Built the system with the RISC-V test program successfully!!"
	@echo ""
	@echo "  SUMMARY"
	@echo "  -------"
	@echo ". Compiled the RISC-V test program - $(PGM) and generated the binary for URV."
	@echo ". Generated IRAM and DRAM with the program binary initialized."
	@echo "  IRAM size = $(ISZ_2n) Bytes"
	@echo "  DRAM size = $(DSZ_2n) Bytes"
	@echo "  Program binary offset address = 0x00000000 @IRAM"
	@echo "  Data binary offset address    = 0x00000000 @DRAM"
	@echo ". Compiled the URV subsystem successfully."
	@echo ""
	@bash $(SCRIPT_DIR)/check_iram_dram_sync.sh $(ISZ_2n) $(DSZ_2n)

# synth
synth: check_synth
	@echo ""
	@echo "| MAKE_URV: Initiating Synthesis, Implementation, and Bitfile generation in Vivado..."
	@echo ""
	@set -e
	@master_dir=$$(pwd); \
	cd $(SYNTH_DIR); \
	vivado -mode batch -source run_synth.tcl; \
	cd "$$master_dir"

# burn
burn: check_synth
	@echo ""
	@echo "| MAKE_URV: Programming the FPGA with bitfile..."
	@echo ""
	@master_dir=$$(pwd); \
	cd $(SYNTH_DIR); \
	vivado -mode batch -source write_bitstream.tcl; \
	cd "$$master_dir"

# flash
flash: check_flash
	@echo ""
	@echo "| MAKE_URV: Invoking urvFlash Flasher..."
	@echo ""
	@$(PYTHON) $(FLASH_DIR)/urvflash.py -serport $(SP) -baud $(BAUD) -imembin "$(ASM_DIR)/sample_imem.bin" -dmembin "$(ASM_DIR)/sample_dmem.bin" $(URF)

# listasm
listasm:
	@echo ""
	@echo "List of Example ASM Programs"
	@echo "----------------------------"
	@ls $(ASM_DIR)/example_programs/*.s | sed -r 's/^.+\///'

# listrvtest
listrvtest:
	@echo ""
	@echo "List of RISC-V Test Programs"
	@echo "----------------------------"
	@ls $(RVTEST_DIR) | sed -r 's/^.+\///'

# regress
regress:
	@echo ""
	@echo "Running Regressions in the CPU"
	@echo "==============================="
	@echo "Running regressions validate the functionality of the URV subsystem built."
	@echo "This will run all example programs in the CPU and dump the results in dump/regress_run_dump"
	@echo ""
	@echo "Following configuration should be set before running regression."
	@echo ""
	@echo "URV subsystem macros:"
	@echo "   . IRAM_SIZE  = 1024"
	@echo "   . DRAM_SIZE  = 1024"
	@echo "   . SUBSYS_DBG = Enable"
	@echo "   . MEM_DBG    = Enable"
	@echo "   . SIMLIMIT   = Enable"
	@echo "CPU core macros:"
	@echo "   . PC_INIT           = 32'h00000000"
	@echo "   . REGFILE_DUMP      = 1"
	@echo "   . SIMEXIT_INSTR_END = Enable"
	@echo ""
	@read -p "Press ENTER to continue... ELSE ctrl+C to break" dummy
	@echo ""
	@echo "| MAKE_URV: Initiating regression runs..."
	@echo ""
	@set -e
	bash $(SCRIPT_DIR)/regress_run.sh 1024 1024
	@echo "|| Regression result ||"
	@cat $(DUMP_DIR)/regress_run_dump/regress_result.txt
	bash $(SCRIPT_DIR)/regress_check.sh

# clean
clean:
	@echo ""
	@echo "| MAKE_URV: Cleaning all simulation and dump files..."
	@echo ""
	@rm -rf $(SIM_DIR)
	@rm -rf $(DUMP_DIR)
	@rm -f *.do
	@rm -f transcript
	@rm -rf *.vstf
	@rm -rf *.wlf
	@rm -rf *.vcd
	@rm -rf *_dump.txt
	@rm -rf *.log
	@rm -rf ./configurator/__pycache__

# deep_clean
deep_clean: clean
	@echo "| MAKE_URV: Cleaning all generated RAM files..."
	@echo ""
	@rm -rf $(SRC_DIR)/memory/iram*.sv
	@rm -rf $(SRC_DIR)/memory/imem*.sv
	@rm -rf $(SRC_DIR)/memory/dram*.sv
	@rm -rf $(SRC_DIR)/memory/dmem*.sv

# asm_clean
asm_clean:
	@echo "| MAKE_URV: Cleaning all ASM build files..."
	@echo ""
	@rm -rf $(ASM_DIR)/sample*.*
	@rm -rf $(ASM_DIR)/asm_pgm_dump_ref
	@rm -rf $(ASM_DIR)/asm_pgm_info.txt

# cmk_clean
cmk_clean:
	@echo "| MAKE_URV: Cleaning all CoreMark build files..."
	@echo ""
	@master_dir=$$(pwd); \
	cd $(COREMK_DIR); \
	make clean ; \
	cd "$$master_dir"

# dhry_clean
dhry_clean:
	@echo "| MAKE_URV: Cleaning all Dhrystone build files..."
	@echo ""
	@master_dir=$$(pwd); \
	cd $(DHRYST_DIR); \
	make clean ; \
	cd "$$master_dir"

# rvt_clean
rvt_clean:
	@echo "| MAKE_URV: Cleaning all RISC-V Test Program build files..."
	@echo ""
	@master_dir=$$(pwd); \
	for d in $(RVTESTS); do \
		cd "$(RVTEST_DIR)/$$d" && make clean; \
	done; \
	cd "$$master_dir"

# build_clean
build_clean: deep_clean asm_clean cmk_clean dhry_clean rvt_clean
	@echo "| MAKE_URV: Full build clean finished..."
	@echo ""

# synth_clean
synth_clean:
	@echo "| MAKE_URV: Cleaning all synthesis & implementation files..."
	@echo ""
	@rm -rf $(SYNTH_DIR)

# full_clean
full_clean: build_clean synth_clean
	@echo "| MAKE_URV: Full clean finished..."
	@echo ""

# sweep - in case failed regression leaves junk
sweep: full_clean
	@rm -rf regress_run_dump
	@echo "| MAKE_URV: Clearing regression dumps if any..."
	@echo ""
