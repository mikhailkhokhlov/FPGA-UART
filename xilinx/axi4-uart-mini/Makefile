
# ==================================================
# Vivado Non-Project Mode Build System
# ==================================================

# Vivado executable
VIVADO       ?= vivado

VIVADO_FLAGS ?= -mode batch -nolog -nojournal -notrace

# Project configuration
TOP          := uart_top

# Directories
BUILD_DIR    := build
CHECKPOINTS  := $(BUILD_DIR)/checkpoints
REPORTS      := $(BUILD_DIR)/reports

# Checkpoints
SYNTH_DCP    := $(CHECKPOINTS)/synth.dcp
PLACE_DCP    := $(CHECKPOINTS)/place.dcp
ROUTE_DCP    := $(CHECKPOINTS)/route.dcp

# Bitstream
BITSTREAM    := $(BUILD_DIR)/$(TOP).bit

# Tcl scripts
SYNTH_TCL    := scripts/synth.tcl
PLACE_TCL    := scripts/place.tcl
ROUTE_TCL    := scripts/route.tcl
BIT_TCL      := scripts/bitstream.tcl
REPORT_TCL   := scripts/reports.tcl

COMMON_TCL   := scripts/common.tcl
CONFIG_TCL   := config/project.tcl

# Source files
RTL_SOURCES := $(wildcard rtl/*.v)      \
               $(wildcard rtl/*.sv)     \
               $(wildcard rtl/*.vhd)    \
               $(wildcard ../../lib/*.v)

XDC_SOURCES := $(wildcard constraints/*.xdc)

# ==================================================
# Default target
# ==================================================

.PHONY: all
all: bitstream reports

# ==================================================
# Synthesis
# ==================================================

.PHONY: synth
synth: $(SYNTH_DCP)

$(SYNTH_DCP): $(SYNTH_TCL) $(COMMON_TCL) \
              $(CONFIG_TCL) $(RTL_SOURCES) $(XDC_SOURCES)

	@echo "=================================="
	@echo "Running Vivado synthesis"
	@echo "=================================="

	@mkdir -p $(CHECKPOINTS) $(REPORTS)

	$(VIVADO) $(VIVADO_FLAGS) -source $(SYNTH_TCL)

	@test -f $@

# ==================================================
# Placement
# ==================================================

.PHONY: place
place: $(PLACE_DCP)

$(PLACE_DCP): $(SYNTH_DCP) $(PLACE_TCL) $(COMMON_TCL)

	@echo "Running Vivado placement"

	$(VIVADO) $(VIVADO_FLAGS) -source $(PLACE_TCL)

	@test -f $@

# ==================================================
# Routing
# ==================================================

.PHONY: route
route: $(ROUTE_DCP)

$(ROUTE_DCP): $(PLACE_DCP) $(ROUTE_TCL) $(COMMON_TCL)

	@echo "Running Vivado routing"

	$(VIVADO) $(VIVADO_FLAGS) -source $(ROUTE_TCL)

	@test -f $@

# ==================================================
# Bitstream generation
# ==================================================

.PHONY: bitstream
bitstream: $(BITSTREAM)

$(BITSTREAM): $(ROUTE_DCP) $(BIT_TCL) $(COMMON_TCL)

	@echo "Generating FPGA bitstream"

	$(VIVADO) $(VIVADO_FLAGS) -source $(BIT_TCL)

	@test -f $@

# ==================================================
# Reports
# ==================================================

.PHONY: reports
reports: $(REPORTS)/.reports_done

$(REPORTS)/.reports_done: $(ROUTE_DCP) $(REPORT_TCL) $(COMMON_TCL)

	@echo "Generating implementation reports"

	$(VIVADO) $(VIVADO_FLAGS) -source $(REPORT_TCL)

	@touch $@

# ==================================================
# Full build
# ==================================================

.PHONY: build
build: all

# ==================================================
# Clean
# ==================================================

.PHONY: clean
clean:
	rm -rf $(BUILD_DIR)
	rm -rf .Xil
	rm -f vivado*.log vivado*.jou

# ==================================================
# Force rebuild
# ==================================================

.PHONY: rebuild
rebuild: clean all

# ==================================================
# Help
# ==================================================

.PHONY: help
help:
	@echo "Vivado FPGA build targets:"
	@echo ""
	@echo "  make              - Build bitstream and reports"
	@echo "  make synth        - Run synthesis"
	@echo "  make place        - Run placement"
	@echo "  make route        - Run routing"
	@echo "  make bitstream    - Generate bitstream"
	@echo "  make reports      - Generate reports"
	@echo "  make clean        - Remove build files"
	@echo "  make rebuild      - Clean and rebuild everything"
	@echo ""
	@echo "Configuration:"
	@echo "  make VIVADO=/path/to/vivado"
	@echo "  make PART=xc7z020clg400-1"

