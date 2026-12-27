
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

set verilog_files [list           \
    ../../lib/uart_tx.v           \
    ../../lib/uart_rx.v           \
    $RTL_DIR/uart-reset.v         \
    $RTL_DIR/reset-sync.v         \
    $RTL_DIR/dff-sync-rst.v       \
    $RTL_DIR/uart-ctrl-reg.v      \
    $RTL_DIR/uart-status-reg.v    \
    $RTL_DIR/uart-mini-reg-file.v \
    $RTL_DIR/uart-reg-file-impl.v \
    $RTL_DIR/async-fifo-fwft.v    \
    $RTL_DIR/axi-uart-mini.v      \
    $RTL_DIR/uart-mmcm-25mhz.v    \
    $RTL_DIR/cdc-single.v         \
]

set axi4l_verilog_files [glob -nocomplain "$AXI4LITE_DIR/*.v"]
lappend verilog_files {*}$axi4l_verilog_files

foreach f $verilog_files {
    puts "Reading Verilog: $f"
    read_verilog $f
}

# --------------------------------------------------
# Enable XPM recognition
# --------------------------------------------------

auto_detect_xpm

#foreach f [glob -nocomplain "$RTL_DIR/*.sv"] {
#    puts "Reading SystemVerilog: $f"
#    read_verilog -sv $f
#}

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

synth_design                    \
    -top "${BD_NAME}_wrapper"   \
    -part $FPGA_PART            \
    -include_dirs $AXI4LITE_DIR \
    -flatten_hierarchy rebuilt

# --------------------------------------------------
# Save checkpoint
# --------------------------------------------------

save_checkpoint $SYNTH_DCP

puts "Synthesis completed successfully"

