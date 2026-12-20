
# Makefile for NASM assembly programs (64-bit Linux)

# Compiler and flags
ASM     = nasm
ASMFLAGS = -g -f elf64      # Output format for 64-bit Linux
LD      = gcc
LDFLAGS = -no-pie                # Add linker flags if needed

# Target program name (without extension)
TARGET  = app

# Source and object files
SRC     = $(TARGET).asm
INC     = $(TARGET).impl.asm
MCR     = $(TARGET).macro.asm
OBJ     = $(TARGET).o

# Default build target
all: $(TARGET)

# Rule to build the executable
$(TARGET): $(OBJ)
	$(LD) $(LDFLAGS) -o $@ $^

# Rule to assemble the source file
$(OBJ): $(SRC) $(INC) $(MCR)
	$(ASM) $(ASMFLAGS) -o $@ $<

# Clean up build files
clean:
	rm -f $(OBJ) $(TARGET)

# Run the program
run: $(TARGET)
	./$(TARGET)

debug: $(TARGET)
	gdb ./$(TARGET) --silent --tui
