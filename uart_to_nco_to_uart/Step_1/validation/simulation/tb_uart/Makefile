# This file is public domain, it can be freely copied without restrictions.
# SPDX-License-Identifier: CC0-1.0

# Makefile

# defaults
SIM ?= ghdl
TOPLEVEL_LANG ?= vhdl

SIM_ARGS+=--vcd=sim_uart.vcd

VHDL_SOURCES += $(PWD)/../../src/rtl/olo_base_pkg_attribute.vhd \
				$(PWD)/../../src/rtl/olo_base_pkg_array.vhd \
		        $(PWD)/../../src/rtl/olo_base_pkg_math.vhd \
				$(PWD)/../../src/rtl/olo_base_strobe_gen.vhd \
				$(PWD)/../../src/rtl/olo_intf_sync.vhd \
				$(PWD)/../../src/rtl/uart_interface.vhd 

# use VHDL_SOURCES for VHDL file

# COCOTB_TOPLEVEL is the name of the toplevel module in your Verilog or VHDL file
TOPLEVEL = olo_intf_uart

# COCOTB_TEST_MODULES is the basename of the Python test file(s)
MODULE = tb_uart

# include cocotb's make rules to take care of the simulator setup

include $(shell cocotb-config --makefiles)/Makefile.sim
