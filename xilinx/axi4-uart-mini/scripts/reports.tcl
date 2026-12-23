source scripts/common.tcl

print_build_info "REPORT GENERATION"

# --------------------------------------------------
# Load routed design
# --------------------------------------------------

require_file $ROUTE_DCP

open_checkpoint $ROUTE_DCP

# --------------------------------------------------
# Timing summary
# --------------------------------------------------

report_timing_summary                      \
    -delay_type min_max                    \
    -max_paths 20                          \
    -file "$REPORT_DIR/timing_summary.rpt"

# --------------------------------------------------
# Detailed timing paths
# --------------------------------------------------

report_timing                              \
    -delay_type max                        \
    -max_paths 50                          \
    -sort_by slack                         \
    -file "$REPORT_DIR/timing_details.rpt"

# --------------------------------------------------
# Resource utilization
# --------------------------------------------------

report_utilization \
    -file "$REPORT_DIR/utilization.rpt"

# Hierarchical utilization
report_utilization                                   \
    -hierarchical                                    \
    -file "$REPORT_DIR/utilization_hierarchical.rpt"

# --------------------------------------------------
# Clock utilization
# --------------------------------------------------

report_clock_utilization \
    -file "$REPORT_DIR/clock_utilization.rpt"

# --------------------------------------------------
# Clock domain crossing
# --------------------------------------------------

report_cdc                                 \
    -details                               \
    -file "$REPORT_DIR/cdc.rpt"

# --------------------------------------------------
# Design Rule Check
# --------------------------------------------------

report_drc \
    -file "$REPORT_DIR/drc.rpt"

# --------------------------------------------------
# Design methodology checks
# --------------------------------------------------

report_methodology \
    -file "$REPORT_DIR/methodology.rpt"

# --------------------------------------------------
# Power estimation
# --------------------------------------------------

report_power \
    -file "$REPORT_DIR/power.rpt"

puts ""
puts "=========================================="
puts "REPORT GENERATION COMPLETED"
puts "Reports directory: $REPORT_DIR"
puts "=========================================="

