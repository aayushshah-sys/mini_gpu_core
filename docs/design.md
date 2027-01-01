# Design

What each block does, as built. Update this in the same branch as the Verilog.

## Cache (`RTL/cache.v`)

The storage and lookup part of a direct-mapped cache: each address has exactly one slot it can use.

| Choice | Value |
|---|---|
| Slots | 4, each holding one 8-bit value |
| Address | 8 bits: `addy[1:0]` picks the slot, `addy[7:2]` is the tag |
| Stored per slot | valid bit, 6-bit tag, 8-bit data |

| Port | Direction | Meaning |
|---|---|---|
| `clk` | in | Clock |
| `rst` | in | Empties the cache |
| `en_change` | in | 1 = save `change_data` for this address |
| `addy` | in | Address being looked up or filled |
| `change_data` | in | Data to save |
| `hit` | out | 1 = this address is in the cache |
| `out_data` | out | Its data, or 0 on a miss |

- **Lookup** is combinational, so the answer appears in the same cycle. It hits when the slot is valid and the tag matches.
- **Fill** happens on the rising clock edge when `en_change` is 1. It replaces whatever was in the slot.
- **Reset** is synchronous. It clears only the valid bits, and wins over a fill on the same edge.

**Not built yet:** handling a miss by itself. For now the testbench plays that part by driving `en_change`. Writes to memory are not built either; the plan is write-through.
