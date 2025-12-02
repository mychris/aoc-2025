
ODIN_OPT := -microarch:native -o:speed
#ODIN_OPT := -microarch:native -o:none
#ODIN_VET := -vet -vet-style -vet-semicolon -vet-unused-imports -warnings-as-errors
ODIN_VET := -strict-style
ODIN_SANITIZE := -sanitize:memory
ODIN_FLAGS := -debug
ODIN_FLAGS := $(ODIN_FLAGS) $(ODIN_VET) $(ODIN_SANITIZE) $(ODIN_OPT)
ODIN_FLAGS := $(ODIN_FLAGS) -show-timings

all build:
	odin build . -build-mode:exe $(ODIN_FLAGS)

debug:
	odin build . -build-mode:exe -o:none -debug

run:
	odin run . -o:none

test:
	odin test . -all-packages -o:none -debug

fmt:
	odinfmt -w .

clean:
	rm -f aoc-2025

.PHONY: all build run test fmt clean
