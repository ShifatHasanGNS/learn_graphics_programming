SRC_DIR=src
OUTPUT_NAME=app

.PHONY: build test clean

build:
	@odin build $(SRC_DIR) -out:$(OUTPUT_NAME)

test:
	@odin run test.odin -file

clean:
	@rm -f $(OUTPUT_NAME)
	@rm -rf $(OUTPUT_NAME).dSYM
	@rm -rf $(SHADER_DIR)/bin
