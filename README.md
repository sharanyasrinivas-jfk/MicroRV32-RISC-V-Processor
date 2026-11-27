# MicroRV32 — RV32IM RISC-V CPU Core

**MicroRV32** (RTL file and module prefix: `urv`) is a compact, configurable, five-stage, in-order, single-issue RISC-V processor implementing the **RV32IM** instruction set. It is written in synthesizable SystemVerilog and is designed to provide a practical balance between hardware area and execution performance across FPGA and ASIC implementation flows.

**Project documentation maintained/customized by:** `SharanyaS`

<p align="center">
  <img src="doc/misc/microrv32.jpg" alt="MicroRV32 processor" width="400" />
</p>

## Table of contents

- [Key features](#key-features)
- [Repository structure](#repository-structure)
- [Getting started](#getting-started)
- [Configuration](#configuration)
- [Verification and testing](#verification-and-testing)
- [FPGA implementation results](#fpga-implementation-results)
- [Benchmark results](#benchmark-results)
- [Documentation](#documentation)
- [License and acknowledgements](#license-and-acknowledgements)

## Key features

| Area | Description |
|---|---|
| ISA | RV32IM, user-level specification v2.2; 45 instructions (37 base integer and 8 multiply/divide) |
| Pipeline | Five stages: Fetch, Decode, Execute, Memory Access, and Writeback; single-issue and in-order |
| Memory interface | Harvard architecture with separate instruction and data buses |
| Branch prediction | Static prediction or dynamic GShare prediction, with an optional Return Address Stack (RAS) |
| Multiplier | 32-bit radix-4 Booth multiplier (16 cycles), or FPGA DSP-based multiplier (3 cycles) |
| Divider | 32-bit non-restoring divider (32 cycles) |
| Cache | No on-core cache; external cache integration is possible |
| Privilege and interrupts | Not implemented; intended for bare-metal embedded applications |

<p align="center">
  <img src="doc/misc/microrv32_block_diagram.png" alt="MicroRV32 CPU block diagram" width="760" />
</p>

## Repository structure

| Directory | Contents |
|---|---|
| `src/` | SystemVerilog RTL: `core/`, `subsystem/`, `common/`, `include/`, and `memory/` |
| `assembler/` | `urvasm` assembler, example assembly programs, and golden output dumps |
| `riscv_tests/` | Standard RISC-V C test programs |
| `coremark/` | CoreMark benchmark port |
| `dhrystone/` | Dhrystone benchmark port |
| `configurator/` | Interactive processor and subsystem configurator |
| `urvFlash/` | UART-based program flasher |
| `scripts/` | Build and utility scripts used by the Makefile |
| `filelist/` | RTL source file lists |
| `doc/` | Build notes, repository layout, user guides, and supporting documentation |

For the complete annotated directory tree, see [`doc/repo_layout.md`](doc/repo_layout.md).

## Getting started

### Prerequisites

The project build flow uses the following tools:

- Linux, or Windows with MSYS/Git Bash
- GNU Make
- Python 3.9 or later
- Tcl
- ModelSim/QuestaSim for RTL simulation
- Xilinx Vivado for supported FPGA implementation flows
- RISC-V GCC 14.2.0 (newlib) for compiling the C programs

For installation details and toolchain configuration, refer to [`doc/build_notes.txt`](doc/build_notes.txt).

### Common commands

Run these commands from the repository root.

```bash
# Display available Makefile targets and options
make help

# Configure the CPU and subsystem interactively
make configurator
# Alternatively: ./configurator.sh

# List available assembly examples
make listasm

# Assemble an example, generate memories, and compile the design
make build ASM=01_test_regfile.s ISZ=8192 DSZ=4096

# Run RTL simulation (waveform/log output depends on the selected options)
make sim GUI=0

# Run the assembly regression suite
make regress

# Build software benchmarks and tests
make coremark
make dhryst
make listrvtest
make rvtest PGM=median

# Create the Vivado synthesis setup, then synthesize and implement
make build_synth
make synth

# Program the FPGA with the generated bitstream
make burn

# Flash a program binary over UART
make flash SP=<port> BAUD=<rate>
```

If the required Python packages are installed in a virtual environment, activate that environment in the same shell before running `make`.

To remove generated files, use the cleanup targets provided by the project:

```bash
make clean
make deep_clean
make asm_clean
```

## Configuration

Processor options are defined in `src/include/urv_core_macros.svh`. You can edit the macros directly or use the interactive configurator:

```bash
make configurator
```

| Macro | Purpose |
|---|---|
| `RF_ON_BRAM` | Maps the register file to Block RAM instead of LUT RAM or flip-flops |
| `BPREDICT_DYN` | Enables the dynamic GShare branch predictor |
| `BHT_IDW` | Sets the Branch History Table index width |
| `BHT_TYPE` | Selects the BHT storage implementation (Block RAM, LUT RAM, or flip-flops) |
| `RAS` | Enables the Return Address Stack predictor |
| `RAS_DPT` | Sets the RAS depth |
| `MULTDIV` | Enables the hardware multiplier and divider |
| `EN_FPGA_DSP_MULT` | Selects the FPGA DSP multiplier implementation |
| `MULT_PIPE_STAGES` | Sets the number of pipeline stages in the DSP multiplier |
| `PC_INIT` | Sets the reset program-counter value |

### Reference configurations

The project describes three base configurations:

- **Light:** static branch prediction.
- **Performance:** dynamic GShare branch prediction.
- **Performance++:** dynamic branch prediction with RAS.

The configurations can also be combined with the hardware multiplier/divider (**M**) or the FPGA DSP multiplier (**MDSP**), as applicable.

## Verification and testing

The repository includes several verification and software-testing resources:

- Standard [RISC-V benchmark programs](https://github.com/riscv-software-src/riscv-tests/tree/master/benchmarks).
- A regression suite of numbered assembly tests under `assembler/example_programs/`, with expected output dumps under `test_results/`.
- CoreMark® and Dhrystone benchmark ports for FPGA execution.
- FPGA hardware testing on Xilinx Artix-7 boards, including Basys-3 and CMOD-A7 35T.

The bundled **`urvasm`** assembler supports all 45 RV32IM instructions and 16 pseudo-instructions. It is used to assemble the example programs included in the repository.

## FPGA implementation results

The figures below are the reported results for **MicroRV32 Core v1.1** targeting the Artix-7 device `xc7a35tcpg236-1`, using balanced synthesis with hierarchy and equivalent registers kept.

| Configuration | LUTs | Flip-flops | BRAMs | DSPs | CoreMark/MHz | DMIPS/MHz | Fmax (MHz) |
|---|---:|---:|---:|---:|---:|---:|---:|
| Light | **954** | **565** | 0 | 0 | 0.97 | 1.05 | 114 |
| Performance | 1,094 | 642 | 0 | 0 | 1.01 | 1.11 | 114 |
| Performance++ | 1,266 | 770 | 0 | 0 | 1.03 | **1.19** | 114 |
| M Light | 1,388 | 888 | 0 | 0 | 1.85 | 1.04 | 114 |
| M Performance | 1,528 | 965 | 0 | 0 | 1.92 | 1.08 | 114 |
| M Performance++ | 1,700 | 1,093 | 0 | 0 | 1.93 | 1.15 | 114 |
| MDSP Light | 1,374 | 820 | 0 | 4 | 2.50 | 1.07 | 114 |
| MDSP Performance | 1,514 | 897 | 0 | 4 | 2.63 | 1.11 | 114 |
| MDSP Performance++ | 1,686 | 1,025 | 0 | 4 | **2.65** | 1.18 | 114 |

The reported maximum frequency for the fastest Artix-7 speed grade is **160 MHz** (Performance++ configuration).

## Benchmark results

The best reported FPGA benchmark result is for **MDSP Performance++**:

- **CoreMark:** 2.65 CoreMark/MHz (400 iterations)
- **Dhrystone:** 1.18 DMIPS/MHz (50,000 iterations)

Detailed reports:

- [`coremark/coremark_report.html`](coremark/coremark_report.html)
- [`dhrystone/dhrystone_report.html`](dhrystone/dhrystone_report.html)

## Documentation

| Document | Description |
|---|---|
| [`doc/build_notes.txt`](doc/build_notes.txt) | Toolchain requirements and build, simulation, and synthesis instructions |
| [`doc/repo_layout.md`](doc/repo_layout.md) | Annotated repository tree and script reference |
| [`doc/Programming_MicroRV32_with_urvFlash.pdf`](doc/Programming_MicroRV32_with_urvFlash.pdf) | `urvFlash` programming guide |
| [`doc/riscv/riscv-spec-v2.2.pdf`](doc/riscv/riscv-spec-v2.2.pdf) | RISC-V ISA specification v2.2 |
| [`CHANGELOG.md`](CHANGELOG.md) | Project release history |

## License and acknowledgements

This project is distributed under the [Apache License 2.0](LICENSE). Refer to [`NOTICE`](NOTICE) for the applicable copyright and attribution information.

MicroRV32 is derived from the open-source **Pequeno R5 (PQR5)** RISC-V core created by **Mitu Raj (Chipmunk Logic™)** and released under Apache-2.0. This derivative renames, reorganizes, and documents that project. The original copyright and attribution notices are retained in `NOTICE` and in source-file headers, as required by the license; the modification is also recorded in `NOTICE`.

Some bundled images and the PDF user guide may continue to display the original project name. Pequeno and Chipmunk Logic are not endorsing this derivative project.

CoreMark® is a registered trademark of EEMBC.

---

**README maintained/customized by SharanyaS.** Please preserve all upstream notices and license terms when redistributing or modifying the project.
