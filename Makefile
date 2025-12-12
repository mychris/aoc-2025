
ODIN_OPT := -microarch:native -o:speed
ODIN_VET := -strict-style
ODIN_VET := -vet-style -vet-semicolon -vet-unused-imports -warnings-as-errors -strict-style
ODIN_SANITIZE := -sanitize:memory
ODIN_FLAGS := -debug
ODIN_FLAGS := $(ODIN_FLAGS) $(ODIN_VET) $(ODIN_SANITIZE) $(ODIN_OPT)
ODIN_FLAGS := $(ODIN_FLAGS) -show-timings

all build:
	odin build . -build-mode:exe -out:aoc-2025 $(ODIN_FLAGS)

aoc-2025: build

debug:
	odin build . -build-mode:exe -o:none -debug

run:
	odin run . -o:none

test check:
	odin test . -all-packages -o:none -debug

fmt:
	odinfmt -w .

clean:
	rm -f aoc-2025

.PHONY: all build run test check fmt clean
