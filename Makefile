# -------------------------------
# FPGA Build System (Ice40 / Yosys / nextpnr / iceprog)
# -------------------------------

# Parameters (override via `make TOP=foo PCF=boards/myboard.pcf`)
TOP       ?= top
DEVICE    ?= up5k
PACKAGE   ?= sg48
PCF       ?= boards/icebreaker.pcf

# Build artifacts
GEN       := _gen
JSON      := $(GEN)/$(TOP).json
ASC       := $(GEN)/$(TOP).asc
BITSTREAM := $(GEN)/$(TOP).bin

# Sources (all .sv files, skipping hidden/_ dirs)
SRCS := $(shell find rtl -name '*.sv')

# Default target
all: $(BITSTREAM)

# Ensure build dir exists
$(GEN):
	@mkdir -p $(GEN)

# Yosys: RTL -> JSON
$(JSON): $(SRCS) | $(GEN)
	yosys -q -p "synth_ice40 -top $(TOP) -json $@" $(SRCS)

# nextpnr: Place & Route
$(ASC): $(JSON) $(PCF) | $(GEN)
	nextpnr-ice40 --$(DEVICE) --package $(PACKAGE) --json $(JSON) --pcf $(PCF) --asc $(ASC)

# icepack: Bitstream
$(BITSTREAM): $(ASC) | $(GEN)
	icepack $(ASC) $(BITSTREAM)

# Program FPGA
prog: $(BITSTREAM)
	iceprog $(BITSTREAM)

# Clean
clean:
	rm -rf $(GEN)

# Debugging helper
test:
	@echo "SRCS:      $(SRCS)"
	@echo "TOP:       $(TOP)"
	@echo "DEVICE:    $(DEVICE)"
	@echo "PACKAGE:   $(PACKAGE)"
	@echo "PCF:       $(PCF)"
	@echo "BITSTREAM: $(BITSTREAM)"

