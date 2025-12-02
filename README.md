# Advent of Code 2025

Odin project with AoC 2025 solutions.

Developed with `odin version dev-2025-11:e5153a937`.

Use the official tools to build/run/fmt, or have a look at the `Makefile`:

* `odin build .`
* `odin run .`
* `odinfmt -w .`

The executable can run the examples, or a single day as well:

```
Usage:
        aoc-2025 [-day] [-example]
Flags:
        -day:<int>, multiple  | Run the given day. Can be given multiple times
        -example              | Run the example instead of the input
```

The file `main.odin` implements a small entry point which handles argument 
parsing and invokes the solver for the respective day(s).  It requires the
`inputs` directory to be populated with input files for each day, like
`inputs/day01.txt`.  See the `main.odin` file for all input file names.

For each day, one file is present in the `aoc2025` package.  Each day
implements a `run` and an `example` function.  `run` expects the input of the
problem as a string and prints the result to `stdout`.  To run the provided
examples, input files are already available in the `inputs` directory.

# Links

* https://odin-lang.org/
* https://adventofcode.com/2025

# License

Copyright (c) 2025 Christoph Göttschkes

Licensed under the [MIT](https://opensource.org/licenses/MIT) License.
See the `LICENSE` file for more info.
