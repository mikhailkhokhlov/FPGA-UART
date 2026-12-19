
source scripts/common.tcl

print_build_info "BITSTREAM GENERATION"

# --------------------------------------------------
# Load routed design
# --------------------------------------------------

require_file $ROUTE_DCP

open_checkpoint $ROUTE_DCP

# --------------------------------------------------
# Generate bitstream
# --------------------------------------------------

write_bitstream -force $BITSTREAM

#---------------------------------------------------
# Generate hardware system definition
# --------------------------------------------------
#
write_hwdef -force $BUILD_DIR/design_uart.hwdef

write_sysdef \
    -hwdef $BUILD_DIR/design_uart.hwdef \
    -bitfile $BUILD_DIR/$BITSTREAM \
    -file $BUILD_DIR/design_uart.hdf \
    -force

puts ""
puts "=========================================="
puts "BITSTREAM GENERATED SUCCESSFULLY"
puts "Output: $BITSTREAM"
puts "=========================================="

