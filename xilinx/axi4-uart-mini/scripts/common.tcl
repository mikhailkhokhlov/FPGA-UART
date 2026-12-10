
# Load project configuration
source ./config/project.tcl

# Create build directories
file mkdir $BUILD_DIR
file mkdir $CHECKPOINT_DIR
file mkdir $REPORT_DIR

# Prepare Block Design
proc prepare_block_design {} {

    global BD_FILE BD_NAME
    global BD_WRAPPER_DIR BD_WRAPPER
    global IP_REPO FPGA_PART

    require_file $BD_FILE

    # Register custom IP repository if present
    if {[file isdirectory $IP_REPO]} {
        set_property ip_repo_paths [list $IP_REPO] [current_project]
        update_ip_catalog
    }

    # Read existing Block Design
    read_bd $BD_FILE

    # Open Block Design
    open_bd_design $BD_FILE

    # Generate global synthesis output products
    set_property synth_checkpoint_mode None [get_files $BD_FILE]

    generate_target all [get_files $BD_FILE]

    # Create HDL wrapper
    file mkdir $BD_WRAPPER_DIR

    make_wrapper -files [get_files $BD_FILE] -top

    # Check generated wrapper
    require_file $BD_WRAPPER

    puts "Block Design preparation completed"
}

# Print build information
proc print_build_info {stage} {
    global PROJECT_NAME FPGA_PART TOP_MODULE

    puts ""
    puts "=========================================="
    puts "Project : $PROJECT_NAME"
    puts "FPGA    : $FPGA_PART"
    puts "Top     : $TOP_MODULE"
    puts "Stage   : $stage"
    puts "=========================================="
    puts ""
}

# Checkpoint validation
proc require_file {filename} {
    if {![file exists $filename]} {
        error "Required file does not exist: $filename"
    }
}

# Save checkpoint
proc save_checkpoint {filename} {
    puts "Saving checkpoint: $filename"
    write_checkpoint -force $filename
}

