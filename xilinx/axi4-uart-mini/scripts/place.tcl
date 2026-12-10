
source scripts/common.tcl

print_build_info "PLACEMENT"

# --------------------------------------------------
# Load synthesized design
# --------------------------------------------------

require_file $SYNTH_DCP

open_checkpoint $SYNTH_DCP

# --------------------------------------------------
# Optimization
# --------------------------------------------------

opt_design

# --------------------------------------------------
# Placement
# --------------------------------------------------

place_design

# --------------------------------------------------
# Physical optimization
# --------------------------------------------------

phys_opt_design

# --------------------------------------------------
# Save placement checkpoint
# --------------------------------------------------

save_checkpoint $PLACE_DCP

puts "Placement completed successfully"

