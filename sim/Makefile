VERILATOR = verilator
VERILATOR_FLAGS = -Wall --trace --cc --exe --assert --x-assign unique --x-initial unique

RTL_SRCS = ../rtl/fifo_mem.sv \
           ../rtl/sync_ptr.sv \
           ../rtl/wptr_full.sv \
           ../rtl/rptr_empty.sv \
           ../rtl/async_fifo.sv

SVA_SRCS = ../sva/async_fifo_sva.sv
TB_SRC   = ../tb/tb_async_fifo.cpp

TOP_MODULE = async_fifo
BUILD_DIR  = sim_build
BIN        = ./$(BUILD_DIR)/V$(TOP_MODULE)

all: sim

compile:
	mkdir -p $(BUILD_DIR)
	$(VERILATOR) $(VERILATOR_FLAGS) \
		-I../rtl -I../sva \
		$(RTL_SRCS) $(SVA_SRCS) $(TB_SRC) \
		--top-module $(TOP_MODULE) \
		--Mdir $(BUILD_DIR)
	make -C $(BUILD_DIR) -f V$(TOP_MODULE).mk V$(TOP_MODULE)

# One run with the default clocks (write 10, read 24 time units).
sim: compile
	$(BIN) +seed=1

# Waveform for debugging.
wave: compile
	$(BIN) +seed=1 +trace=1 +cycles=20000
	gtkwave $(BUILD_DIR)/waveform.vcd &

# Regression: several seeds and clock ratios (fast writer, fast reader,
# near-equal and co-prime periods). Stops at the first failure.
regress: compile
	@for cfg in "10 24" "24 10" "10 12" "14 10" "10 46"; do \
	  set -- $$cfg; \
	  for s in 1 2 3 4 5; do \
	    $(BIN) +seed=$$s +wper=$$1 +rper=$$2 || exit 1; \
	  done; \
	done
	@echo "REGRESSION PASSED"

clean:
	rm -rf $(BUILD_DIR)

.PHONY: all compile sim wave regress clean
