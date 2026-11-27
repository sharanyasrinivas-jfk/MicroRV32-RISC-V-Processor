####################################################################################################
#                                                                                                  #
#                         MicroRV32 FPGA Synthesis and Implementation                             #
#                                                                                                  #
####################################################################################################
# File Name        : run_synth.tcl
# Author           : SharanyaS
# Description      : Vivado Tcl script for synthesizing, implementing, and generating the
#                    bitstream for the MicroRV32 subsystem.
#
# Workflow:
#   1. Configure the FPGA part, top-level module, and XDC constraints.
#   2. Read RTL source files and timing/design constraints.
#   3. Run synthesis and generate utilization, timing, and power reports.
#   4. Perform placement, physical optimization, and routing.
#   5. Generate implementation reports, checkpoints, and the FPGA bitstream.
#
# Compatibility    : Xilinx Vivado
# Project Context  : MicroRV32 subsystem
# Copyright        : Refer to the original project's LICENSE and attribution requirements.
####################################################################################################


# =============================================================================
# 1. USER CONFIGURATION
# =============================================================================

# Update these values to match your FPGA board and project setup.
set xdcpath  "./xdc/top.xdc"
set topmdl   "urv_subsystem_top"
set fpgapart "xc7a35tcpg236-1"


# =============================================================================
# 2. OUTPUT DIRECTORY SETUP
# =============================================================================

set outputDir  "./synth_output"
set bitfileDir "./bitfile_output"

# Remove previous run outputs to ensure a clean implementation.
file delete -force $outputDir
file delete -force $bitfileDir

# Create output directories.
file mkdir $outputDir
file mkdir $bitfileDir


# =============================================================================
# 3. READ RTL SOURCES AND DESIGN CONSTRAINTS
# =============================================================================

read_verilog -sv [glob ./rtl_src/include/*.svh]
read_verilog -sv [glob ./rtl_src/common/urv_core_pkg.sv]
read_verilog -sv [glob ./rtl_src/common/urv_subsystem_pkg.sv]
read_verilog -sv [glob ./rtl_src/*/*.sv]
read_verilog -sv [glob ./rtl_src/*/*/*.sv]

read_xdc $xdcpath


# =============================================================================
# 4. LOGIC SYNTHESIS
# =============================================================================

synth_design -top $topmdl -part $fpgapart

write_checkpoint -force "$outputDir/post_synth.dcp"

report_utilization     -file "$outputDir/post_synth_utilization_summary.rpt"
report_timing_summary  -file "$outputDir/post_synth_timing_summary.rpt"
report_power           -file "$outputDir/post_synth_power.rpt"


# =============================================================================
# 5. PLACEMENT AND PHYSICAL OPTIMIZATION
# =============================================================================

opt_design
place_design
phys_opt_design

write_checkpoint -force "$outputDir/post_place.dcp"

report_timing_summary -file "$outputDir/post_place_timing_summary.rpt"


# =============================================================================
# 6. ROUTING AND IMPLEMENTATION REPORTS
# =============================================================================

route_design

write_checkpoint -force "$outputDir/post_route.dcp"

report_utilization       -file "$outputDir/post_route_utilization_summary.rpt"
report_timing_summary    -file "$outputDir/post_route_timing_summary.rpt"
report_timing            -sort_by group -max_paths 100 -path_type summary \
                         -file "$outputDir/post_route_timing.rpt"
report_clock_utilization -file "$outputDir/clock_util.rpt"
report_power             -file "$outputDir/post_route_power.rpt"
report_drc               -file "$outputDir/post_imp_drc.rpt"

# Export the implemented netlist.
write_verilog -force "$outputDir/impl_netlist.v"

# Uncomment to export the implementation constraints.
# write_xdc -no_fixed_only -force "$outputDir/impl.xdc"


# =============================================================================
# 7. FPGA BITSTREAM GENERATION
# =============================================================================

write_bitstream -force "$bitfileDir/$topmdl.bit"


# =============================================================================
# END OF SCRIPT
# =============================================================================
