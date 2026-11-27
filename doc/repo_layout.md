# Repository layout

```
.
├── README.md                 Project overview, quick start, results
├── CHANGELOG.md              Release history
├── LICENSE                   Apache License 2.0
├── NOTICE                    Copyright / attribution notice
├── Makefile                  Build, simulate, synthesize, regress (run `make help`)
├── configurator.sh           Launcher for the interactive configurator
│
├── src/                      RTL (SystemVerilog)
│   ├── core/                 5-stage CPU core: fetch, decode, execute, memory, writeback
│   │   └── MultDiv/          RV32M multiplier/divider (Booth radix-4, DSP, non-restoring)
│   ├── subsystem/            Core + memories + UART loader + reset controller
│   │   ├── dbgUART/          Debug UART address-map wrapper
│   │   └── loader/           UART-based program loader
│   ├── common/               Packages, CDC/reset synchronizers, UART IP
│   ├── include/              Core and subsystem configuration macros (*.svh)
│   └── memory/
│       └── model/            RAM reference models (generated RAMs land in src/memory/)
│
├── assembler/                urvasm assembler and example assembly programs
│   └── example_programs/     Numbered .s tests; test_results/ holds golden dumps
├── riscv_tests/              Standard RISC-V benchmarks in C (median, memcpy, multiply, qsort, rsort, towers)
├── coremark/                 CoreMark port (bare-metal)
├── dhrystone/                Dhrystone port (bare-metal)
│
├── configurator/             Interactive CPU/subsystem configurator (Python)
├── urvFlash/                 UART flasher tool
├── scripts/                  Helper scripts used by the Makefile
│   └── synth_setup/          Vivado synthesis / bitstream TCL scripts
├── filelist/                 RTL source file list for simulation and synthesis
│
└── doc/
    ├── build_notes.txt       Toolchain requirements and step-by-step build flow
    ├── repo_layout.md        This file
    ├── Programming_MicroRV32_with_urvFlash.pdf
    ├── misc/                 Block diagram and other images
    └── riscv/                RISC-V ISA specification
```

## Generated directories (not tracked)

| Path | Produced by | Contents |
|------|-------------|----------|
| `sim/` | `make compile`, `make sim` | Simulator libraries and logs |
| `dump/` | `make sim`, `make regress` | IMEM/DMEM/register-file dumps, VCD |
| `synth/` | `make build_synth` | Vivado project sources and scripts |
| `src/memory/*.sv` | `make genram` | Generated IRAM/DRAM with the firmware baked in |
| `assembler/sample*` | `make asm2bin`, `make cmk2bin`, ... | Binaries and hex text for the selected program |

## Scripts

| Script | Purpose |
|--------|---------|
| `urvgenram.py` / `urvgenwrap.py` | Generate IRAM/DRAM and their wrappers from binaries |
| `bin2urvbin.py` / `bin2hextxt.sh` | Convert GCC binaries to URV binary / hex text |
| `decode_offsetaddr.py` | Decode the offset address stored in a URV binary |
| `regress_run.sh` / `regress_check.sh` | Run and check the regression suite |
| `check_diff.sh` / `check_iram_dram_sync.sh` | Compare dumps; check IRAM/DRAM size consistency |
| `opserial.py` / `opserial.sh` | Open the debug UART serial port |
| `run.do` | ModelSim/QuestaSim run script |
