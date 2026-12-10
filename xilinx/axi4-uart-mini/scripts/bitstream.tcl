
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

puts ""
puts "=========================================="
puts "BITSTREAM GENERATED SUCCESSFULLY"
puts "Output: $BITSTREAM"
puts "=========================================="

