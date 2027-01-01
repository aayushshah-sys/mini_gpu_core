# Mini GPU Core

A small GPU compute core in Verilog, built one block at a time. The finished core will apply one instruction to four pieces of data at once, and switch threads while one waits on memory.

The focus is verification: every block gets its own testbench, and design choices get measured.

## Status

| Stage | What it adds | State |
|---|---|---|
| 1. L1 cache | Direct-mapped cache, then miss handling, a memory port and non-blocking misses | In progress: storage and lookup work in simulation |
| 2. Pipeline | Four math lanes and a scoreboard that tracks busy registers | Planned |
| 3. Threads | Several threads and a scheduler that picks a ready one each cycle | Planned |
| 4. Results | Performance study, synthesis and timing on a Basys 3 (Artix-7) | Planned |

## The cache so far

- 4 slots of 8 bits, direct-mapped
- Lookup in the same cycle, fill on the clock edge
- Synchronous reset that wins over a fill

Ports and behavior are in [docs/design.md](docs/design.md).

## Run the tests

You need Vivado 2025.2 and Git Bash on Windows. If Vivado is installed somewhere else, set `VIVADO_BIN` to its `bin` folder.

```bash
bash scripts/sim.sh            # every testbench
bash scripts/sim.sh cache_tb   # one testbench
```

The script compiles the design, runs each testbench and reports whether its checks passed. `cache_tb` currently prints its results to read by eye; automatic checks are next.

## Folders

| Folder | Contents |
|---|---|
| `RTL/` | The design |
| `TB/` | Testbenches |
| `docs/` | How each block works |
| `scripts/` | Simulation script |
