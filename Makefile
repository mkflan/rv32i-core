IVERILOG  = iverilog
BUILD_DIR = build/
FLAGS     = -g2012 -o $(BUILD_DIR)/rv32i-core src/$(MODULE).v tb/$(MODULE).v 

.PHONY: build testbench clean

ifndef MODULE
$(error Please specify a MODULE.)
endif

build:
	mkdir -p $(BUILD_DIR)
	$(IVERILOG) $(FLAGS)

testbench: build
	vvp $(BUILD_DIR)/rv32i-core

clean:
	rm -rf $(BUILD_DIR)