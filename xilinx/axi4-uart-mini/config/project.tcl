# FPGA configuration
set PROJECT_NAME "UART_mini_design"

# FPGA part and board part
set FPGA_PART "xc7z010clg400-1"
set BORAD_PART "digilentinc.com:zybo-z7-10:part0:1.2"

# Top module
set TOP_MODULE "uart_top"

# Project dir
set PROJECT_DIR [pwd]

# Block Design configuration
set BD_NAME "design_uart"
set BD_FILE "$PROJECT_DIR/bd/$BD_NAME/$BD_NAME.bd"

# Generated wrapper
set BD_WRAPPER_DIR "$PROJECT_DIR/bd/$BD_NAME/hdl"
set BD_WRAPPER "$BD_WRAPPER_DIR/${BD_NAME}_wrapper.v"

# Optional custom IP repository
set IP_REPO "$PROJECT_DIR/ip_repo"

# Source directories
set RTL_DIR "$PROJECT_DIR/rtl"
set AXI4LITE_DIR "$RTL_DIR/axi4-lite-slave"
set XDC_FILE "$PROJECT_DIR/constraints/zybo_z7.xdc"

# Build directories
set BUILD_DIR "$PROJECT_DIR/build"
set CHECKPOINT_DIR "$BUILD_DIR/checkpoints"
set REPORT_DIR "$BUILD_DIR/reports"

# Checkpoints
set SYNTH_DCP "$CHECKPOINT_DIR/synth.dcp"
set PLACE_DCP "$CHECKPOINT_DIR/place.dcp"
set ROUTE_DCP "$CHECKPOINT_DIR/route.dcp"

# Bitstream
set BITSTREAM "$BUILD_DIR/$TOP_MODULE.bit"

# Hardware definition
set HDF "$BUILD_DIR/$TOP_MODULE.hdf"
