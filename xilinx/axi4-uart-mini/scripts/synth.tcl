
source scripts/common.tcl

print_build_info "SYNTHESIS"

# --------------------------------------------------
# Initialize target device
# --------------------------------------------------

set_part $FPGA_PART

set_property board_part $BORAD_PART [current_project]
set_property target_language Verilog [current_project]
set_property default_lib work [current_project]
set_property source_mgmt_mode All [current_project]

# --------------------------------------------------
# Read additional RTL modules
# --------------------------------------------------

set verilog_files [glob -nocomplain "$RTL_DIR/*.v"]

if {[llength $verilog_files] == 0} {
    error "No Verilog source files found in $RTL_DIR"
}

foreach f $verilog_files {
    puts "Reading Verilog: $f"
    read_verilog $f
}

foreach f [glob -nocomplain "$RTL_DIR/*.sv"] {
    puts "Reading SystemVerilog: $f"
    read_verilog -sv $f
}

# --------------------------------------------------
# Prepare Block Design
# --------------------------------------------------

prepare_block_design

# --------------------------------------------------
# Read generated BD wrapper
# --------------------------------------------------

read_verilog $BD_WRAPPER

# --------------------------------------------------
# Read constraints
# --------------------------------------------------

require_file $XDC_FILE
read_xdc $XDC_FILE

# --------------------------------------------------
# Synthesis
# --------------------------------------------------

synth_design \
    -top "${BD_NAME}_wrapper" \
    -part $FPGA_PART \
    -flatten_hierarchy rebuilt

# --------------------------------------------------
# Save checkpoint
# --------------------------------------------------

save_checkpoint $SYNTH_DCP

puts "Synthesis completed successfully"

