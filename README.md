# 🔩 x86/x64 Assembly Experiments

> *An exploration of low-level programming — implementing classic algorithms in pure NASM assembly.*

This project is an experiment in taking algorithms that feel trivial in high-level languages and forcing them to exist entirely within the constraints of x86/x64 assembly. No standard library shortcuts, no compiler hand-holding — just registers, the stack, and raw instruction flow.

Four increasingly complex challenges are covered: a bracket validator using the hardware stack as a data structure, a fully recursive QuickSort and Binary Search, a recursive DFS graph traversal with a function-pointer API, and finally a set of higher-order functional primitives (`map` / `reduce`) implemented in 64-bit mode.

---

## 📂 Project Structure

```
.
├── task-1/
│   └── paranthesinator.asm   # Stack-based bracket matching
├── task-2/
│   ├── subtask_1.asm         # Recursive QuickSort (32-bit)
│   └── subtask_2.asm         # Recursive Binary Search (fastcall convention)
├── task-3/
│   └── task_3.asm            # Recursive DFS with function-pointer expansion
└── task-4/
    └── functional.asm        # map & reduce in 64-bit assembly
```

---

## 🧪 Experiments

### Task 1 — Bracket Validator (`paranthesinator.asm`)

**What it does:** Validates whether a string of mixed brackets — `()`, `[]`, `{}` — is correctly nested and balanced.

**The interesting constraint:** uses the *hardware call stack* (`push`/`pop`) as a data structure to track open brackets, rather than an auxiliary array.

```
"()[]"    → 0  (valid)
"{[}]"    → 1  (invalid — interleaved)
"{{}"     → 1  (invalid — unclosed)
```

**Signature:**
```c
int check_parantheses(char *str);
// Returns 0 if balanced, 1 if not.
```

**Algorithm sketch:**
- Iterate character-by-character using `ECX` as an index.
- On `(`, `[`, `{` → `push` onto the stack.
- On `)`, `]`, `}` → `pop` and compare; mismatch → return 1 immediately.
- On null terminator → return 0 (all brackets matched).

---

### Task 2 — Divide & Conquer (`subtask_1.asm`, `subtask_2.asm`)

Both algorithms must be **recursive**. This means managing nested stack frames manually, carefully preserving callee-saved registers (`EBX`, `ESI`, `EDI`) across recursive calls, and using `pusha`/`popa` to snapshot register state before recursive invocations.

#### QuickSort

```c
void quick_sort(int32_t *buff, uint32_t start, uint32_t end);
```

Implements the classic in-place pivot-based sort. The pivot is chosen as the middle element, swapped to the front, then the partition loop runs using a two-pointer `d`-flag trick to alternate which side advances.

**Key challenge:** No scratch memory. All working state (`i`, `j`, `d`, vector pointer) lives in `EAX`, `EBX`, `ECX`, `EDX`, `ESI`, `EDI` simultaneously.

#### Binary Search

```c
int32_t __attribute__((fastcall))
binary_search(int32_t *buff __ecx, uint32_t needle __edx, uint32_t start, uint32_t end);
```

Uses the **`fastcall`** calling convention — `ECX` carries the array pointer and `EDX` carries the needle. Start/end are passed on the stack. Each recursive call must replicate this convention exactly, passing `ECX`/`EDX` implicitly while pushing the new `start`/`end` range.

Returns `-1` (`0xFFFFFFFF`) if the element is not found.

---

### Task 3 — Graph DFS (`task_3.asm`)

**What it does:** Recursively traverses a directed graph from a source node, printing each visited node exactly once, using a caller-provided expansion function to discover neighbours.

```c
void dfs(uint32_t node, neighbours_t *(*expand)(uint32_t node));
```

The `expand` function pointer is passed as a parameter and called indirectly via `call ebx`. It returns a pointer to a `neighbours_t` structure:

```nasm
struc neighbours_t
    .num_neighs resd 1   ; number of neighbours
    .neighs     resd 1   ; pointer to neighbour id array
endstruc
```

**Visited state** is tracked in a global `.bss` array (`visited resd 10000`), indexed by node id. Nodes are printed via `printf` when first visited.

**Key challenge:** After an indirect `call ebx`, registers holding the loop state (`ECX` — neighbour count, `EDX` — neighbour array pointer) are clobbered. The solution wraps each `call dfs` with `pusha`/`popa` to snapshot and restore the full register context.

---

### Task 4 — Functional Primitives in 64-bit ASM (`functional.asm`)

Stepping up to **64-bit mode** (`[bits 64]`), this task implements two higher-order array functions using the System V AMD64 calling convention (arguments in `RDI`, `RSI`, `RDX`, `RCX`, `R8`, `R9`).

#### `map`

```c
void map(int64_t *dst, int64_t *src, int64_t n, int64_t(*f)(int64_t));
```

Applies a unary function `f` to each element of `src`, writing results into `dst`. The function pointer is called via `call rcx` with each element passed in `RDI`.

**Challenge:** Calling `f` overwrites `RDI` (which held `dst`). Solution: save `dst` into `R8` before the loop begins.

#### `reduce`

```c
int64_t reduce(int64_t *dst, int64_t *src, int64_t n, int64_t acc, int64_t(*f)(int64_t, int64_t));
```

Folds `src` into an accumulator using a binary function `f(acc, curr_elem)`. The accumulator lives in `RCX` (initially the 4th argument), updated each iteration with the return value in `RAX`.

**Challenge:** Preserving `n`, `src`, and the accumulator across `call r8` — solved by using `R9`–`R12` as scratch registers and `push rcx` for the initial accumulator value.

---

## 🏗️ Building & Running

The project targets a Linux x86/x64 environment (recommended: the PCLP2 virtual machine).

```bash
# Assemble and link a specific task (example: task-1)
nasm -f elf32 task-1/paranthesinator.asm -o paranthesinator.o

# Run the provided checker script
python3 local_checker.py --all

# Run a specific test suite
./checker qsort 3
./checker bsearch 10
```

> **Note:** Task 4 (`functional.asm`) targets 64-bit (`-f elf64`) while tasks 1–3 target 32-bit (`-f elf32`).

---

## 💡 What I Learned

| Challenge | Lesson |
|---|---|
| Using the hardware stack as a data structure | Registers ARE data structures when used deliberately |
| Recursive calls in assembly | Stack discipline is completely manual — every `push` needs a matching strategic `pop` |
| `fastcall` convention in x86 | Calling conventions are just agreements; you can implement them exactly in assembly |
| Indirect function calls (`call ecx`, `call r8`) | Function pointers are just addresses; assembly makes this obvious |
| Transition from 32-bit to 64-bit | Different calling conventions, more registers, larger operand sizes — but the mental model is the same |

---

## ⚙️ Requirements

- **NASM** ≥ 2.14
- **GCC** (for linking C test harnesses)
- **Python 3** (for the local checker script)
- **Linux x86/x64** (tested on the PCLP2 VM; 32-bit tasks require `ia32-libs` or a 32-bit environment)

---