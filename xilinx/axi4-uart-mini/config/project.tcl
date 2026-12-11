# FPGA configuration

set PROJECT_NAME "zybo_design"

set FPGA_PART "xc7z010clg400-1"
set BORAD_PART "digilentinc.com:zybo-z7-10:part0:1.2"

set TOP_MODULE "top"

# Block Design configuration

set BD_NAME "design_uart"
set BD_FILE "./bd/$BD_NAME/$BD_NAME.bd"

# Generated wrapper
set BD_WRAPPER_DIR "./bd/$BD_NAME/hdl"
set BD_WRAPPER "$BD_WRAPPER_DIR/${BD_NAME}_wrapper.v"

# Optional custom IP repository
set IP_REPO "./ip_repo"

# Source directories
set RTL_DIR "./rtl"
set AXI4LITE_DIR "./$RTL_DIR/axi4-lite-slave"
set XDC_FILE "./constraints/zybo_z7.xdc"

# Build directories
set BUILD_DIR "./build"
set CHECKPOINT_DIR "$BUILD_DIR/checkpoints"
set REPORT_DIR "$BUILD_DIR/reports"

# Checkpoints
set SYNTH_DCP "$CHECKPOINT_DIR/synth.dcp"
set PLACE_DCP "$CHECKPOINT_DIR/place.dcp"
set ROUTE_DCP "$CHECKPOINT_DIR/route.dcp"

# Bitstream
set BITSTREAM "$BUILD_DIR/$TOP_MODULE.bit"
