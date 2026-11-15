IVERILOG  = iverilog
BUILD_DIR = build/
FLAGS     = -g2012 -o $(BUILD_DIR)/rv32i-core src/regfile.v tb/regfile.v  # Currently only testing regfile implementation.

build:
	mkdir $(BUILD_DIR)
	$(IVERILOG) $(FLAGS)

test: build
	vvp rv32i-core

clean:
	rm -rf $(BUILD_DIR)