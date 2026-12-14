# Analog Block Configuration
BLOCK = Op_Amp_Design
PROJECT = Op_Amp_Design
TOP_SCHEMATIC = Op_Amp_Design
TOP_LAYOUT = tt_um_sunezh_op_amp

# Sibling blocks this one is built from, space separated.
#
# A top-level block names the blocks it instantiates; a leaf names nothing. Listing a
# dependency puts its symbols and schematics on this block's xschem library path, so its
# symbol can be placed here, and makes `make deps` build it first.
#
# Set with: make AddAnalogBlock BLOCK_NAME=ota DEPENDS="bandgap diffpair"
DEPENDS = 

# Ground/substrate net name in the schematic, for KLayout LVS (`make -C build/validation
# lvs` and the Tools > LVS menu entry). Tiny Tapeout's top level calls it VGND.
LVS_SUB = VGND

# Simulator for `make -C build/sim`. ngspice is the one to trust for anything headed
# to silicon; vacask is the Verilog-A path, espice the faster-but-pre-release one.
BACKEND ?= ngspice
