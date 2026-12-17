CXX := g++
CXXFLAGS := -std=c++20 -Wall -Wextra -Wpedantic -O2 -Isrc
LDFLAGS :=

BUILD_DIR := build
TARGET := minic

SRCS := $(wildcard src/*.cpp) //picks up new .cpp files
OBJS := $(patsubst src/%.cpp,$(BUILD_DIR)/%.o,$(SRCS))

VALID_DIR := tests/valid
INVALID_DIR := tests/invalid

.PHONY: all test clean

all: $(TARGET)

$(TARGET): $(OBJS)
	$(CXX) $(CXXFLAGS) -o $@ $^ $(LDFLAGS)

$(BUILD_DIR)/%.o: src/%.cpp | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) -c -o $@ $<

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

test: $(TARGET)
	@echo "Running valid tests..."
	@if [ -d "$(VALID_DIR)" ]; then \
		for f in $(VALID_DIR)/*.ml; do \
			[ -e "$$f" ] || continue; \
			echo "  [valid] $$f"; \
			./$(TARGET) "$$f" -o "$(BUILD_DIR)/out.c" && gcc -fwrapv -O2 "$(BUILD_DIR)/out.c" -o "$(BUILD_DIR)/out_bin" && ./"$(BUILD_DIR)/out_bin" > /dev/null; \
		done; \
	fi
	@echo "Running invalid tests..."
	@if [ -d "$(INVALID_DIR)" ]; then \
		for f in $(INVALID_DIR)/*.ml; do \
			[ -e "$$f" ] || continue; \
			echo "  [invalid] $$f"; \
			if ./$(TARGET) "$$f" -o "$(BUILD_DIR)/out.c" > /dev/null 2>&1; then \
				echo "FAIL: expected non-zero exit for $$f"; \
				exit 1; \
			fi; \
		done; \
	fi
	@echo "Tests finished."

clean:
	rm -rf $(BUILD_DIR) $(TARGET)