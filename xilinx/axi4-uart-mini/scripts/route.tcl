
source scripts/common.tcl

print_build_info "ROUTING"

# --------------------------------------------------
# Load placed design
# --------------------------------------------------

require_file $PLACE_DCP

open_checkpoint $PLACE_DCP

# --------------------------------------------------
# Routing
# --------------------------------------------------

route_design

# --------------------------------------------------
# Post-route physical optimization
# --------------------------------------------------

phys_opt_design

# --------------------------------------------------
# Save routed checkpoint
# --------------------------------------------------

save_checkpoint $ROUTE_DCP

puts "Routing completed successfully"

