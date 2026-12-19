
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
write_hwdef -force $BUILD_DIR/$BD_NAME.hwdef

write_sysdef                         \
    -hwdef $BUILD_DIR/$BD_NAME.hwdef \
    -bitfile $BITSTREAM              \
    -file $HDF                       \
    -force

puts ""
puts "=========================================="
puts "BITSTREAM GENERATED SUCCESSFULLY"
puts "Outputs:"
puts "$BITSTREAM"
puts "$HDF"
puts "=========================================="

