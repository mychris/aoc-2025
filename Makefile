
ODIN_FLAGS := -debug
#ODIN_FLAGS := $(ODIN_FLAGS) -vet -vet-style -vet-semicolon -vet-unused-imports -warnings-as-errors
ODIN_FLAGS := $(ODIN_FLAGS) -strict-style
ODIN_FLAGS := $(ODIN_FLAGS) -sanitize:memory
ODIN_FLAGS := $(ODIN_FLAGS) -microarch:native -o:speed
#ODIN_FLAGS := $(ODIN_FLAGS) -show-timings

all build:
	odin build . -build-mode:exe $(ODIN_FLAGS)

run:
	odin run . $(ODIN_FLAGS)

fmt:
	odinfmt -w .

clean:
	rm -f aoc-2025

.PHONY: all build run fmt clean
