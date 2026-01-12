BUILD_DIR ?= build
INC_DIR   ?= include
SRC_DIR   ?= src
TEST_DIR  ?= test
VERBOSE   ?= 0

IVERILOG ?= iverilog
IVERILOG_FLAGS ?= -g2012 -I$(SRC_DIR) -I$(INC_DIR)

VERILATOR ?= verilator
VERILATOR_FLAGS += --Mdir $(BUILD_DIR) -I$(SRC_DIR) -I$(INC_DIR)

HEADERS   := $(wildcard $(INC_DIR)/*.svh)
TEST_SRCS := $(wildcard $(TEST_DIR)/*.cpp)
TEST_BINS := $(patsubst $(TEST_DIR)/%.cpp,$(BUILD_DIR)/%,$(TEST_SRCS))

# Prettify output
PRINTF := @printf "%-8s %s\n"
ifeq ($(VERBOSE), 0)
	Q := @
endif

all: $(TEST_BINS)
	$(PRINTF) "TEST"
	$Qfor bin in $^; do printf "\t%-30s: " "$(TEST_DIR)/$$(basename $$bin)"; ./$$bin; done

test: $(BUILD_DIR)/$(MODULE)
	$(PRINTF) "TEST" "$(MODULE)"
	$Q$<

simulate: $(SRC_DIR)/$(MODULE).sv $(TEST_DIR)/$(MODULE).sv $(HEADERS)
	$(PRINTF) "IVERILOG" "$(MODULE)"
	$Qmkdir -p $(BUILD_DIR)
	$Q$(IVERILOG) $(IVERILOG_FLAGS) -o $(BUILD_DIR)/$(MODULE)_sim \
		$(SRC_DIR)/$(MODULE).sv $(TEST_DIR)/$(MODULE).sv
	$(PRINTF) "SIMULATE" "$(BUILD_DIR)/$(MODULE)_sim"
	$Qvvp $(BUILD_DIR)/$(MODULE)_sim

$(BUILD_DIR)/%: $(SRC_DIR)/%.sv $(TEST_DIR)/%.cpp $(HEADERS)
	$Qmkdir -p $(@D)
	$(PRINTF) "VERILATE" $@
	$Q$(VERILATOR) $(VERILATOR_FLAGS) --top-module $(@F) --cc $< \
		--exe $(word 2,$^) --build -o $(@F)

clean:
	$(PRINTF) "CLEAN" $(BUILD_DIR)
	$Q$(RM) -r $(BUILD_DIR)

.PHONY: all test simulate clean
