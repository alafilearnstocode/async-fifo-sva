VERILATOR = verilator
VERILATOR_FLAGS = -Wall --trace --cc --exe -assert

RTL_SRCS = ../rtl/fifo_mem.sv \
           ../rtl/sync_ptr.sv \
           ../rtl/wptr_full.sv \
           ../rtl/rptr_empty.sv \
           ../rtl/async_fifo.sv

SVA_SRCS = ../sva/async_fifo_sva.sv
TB_SRC   = ../tb/tb_async_fifo.cpp

TOP_MODULE = async_fifo
BUILD_DIR  = sim_build

all: sim

compile:
	mkdir -p $(BUILD_DIR)
	$(VERILATOR) $(VERILATOR_FLAGS) \
		-I../rtl -I../sva \
		$(RTL_SRCS) $(SVA_SRCS) $(TB_SRC) \
		--top-module $(TOP_MODULE) \
		--Mdir $(BUILD_DIR)
	make -C $(BUILD_DIR) -f V$(TOP_MODULE).mk V$(TOP_MODULE)

sim: compile
	./$(BUILD_DIR)/V$(TOP_MODULE)

wave: sim
	gtkwave $(BUILD_DIR)/waveform.vcd &

clean:
	rm -rf $(BUILD_DIR)

.PHONY: all compile sim wave clean