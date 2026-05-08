# ⚙️ LEGv8 Array Processor — Assembly Language Project

A LEGv8 assembly program that iterates an integer array, filters positive values, calls a transformation subroutine (doubling each element), and accumulates the result — demonstrating manual stack-frame management and memory-mapped I/O.

---

## 📌 Project Overview

Built for the Computer Organization course (2024). The task was to implement a non-trivial program in LEGv8 assembly, including a subroutine call with correct callee-save register conventions and stack frame allocation/deallocation.

---

## 🛠️ Tech Stack

| Component | Details |
|---|---|
| Language | LEGv8 Assembly |
| Simulator | LEGv8 Simulator (course-provided) |
| Course | Computer Organization & Architecture |

---

## 🧠 What the Program Does

```
Array in memory: [10, -5, 15, -3, 20]

For each element:
  if element > 0:
    call transform(element)   → returns element × 2
    sum += result

Final sum stored at memory address 0x40
Expected result: (10×2) + (15×2) + (20×2) = 90
```

---

## 📐 Program Structure

```
main:
  ├── Initialize array in memory (mem[0]–mem[32])
  ├── Set N=5, sum=0, i=0, pointer=base
  └── LOOP:
        ├── Load array[i]
        ├── Skip if array[i] ≤ 0
        ├── Save return address + array pointer to stack
        ├── BL transform
        ├── Restore return address + pointer from stack
        ├── sum += transform result
        └── i++  →  repeat

transform:
  ├── Save X22 to stack (callee-save)
  ├── Compute: result = X0 × 2
  ├── Restore X22 from stack
  └── Return to caller

DONE:
  └── Store final sum to mem[0x40]
```

---

## 📦 Stack Frame Layout

The main loop allocates a 2-register stack frame (16 bytes) before each `BL transform`:

```
Stack (grows downward from X28 = 512):

  BEFORE CALL:          AFTER CALL:
  X28 → [X4  @ +0 ]    X28 → restored
         [X30 @ +8 ]
```

The transform function allocates its own 1-register frame (8 bytes) for X22.

---

## 📂 Files

```
project_solution.s    # Full assembly source with comments
```

---

## 🚀 How to Run

1. Open the LEGv8 simulator provided by your course
2. Load `project_solution.s`
3. Run the program
4. Inspect memory at address `0x40` — the value should be `90`

---

## 🔍 Key Concepts Demonstrated

- **Load/Store architecture** — all data access via `LDUR` / `STUR`
- **Pointer arithmetic** — advancing through array using `ADDI X4, X4, #1`
- **Conditional branching** — `CBZ`, `B.LE` for loop control and sign filtering
- **Subroutine calls** — `BL` with manual save/restore of `X30` (return address)
- **Callee-save registers** — `transform` preserves `X22` on the stack per ABI convention
- **Stack management** — manual allocation (`SUBI X28`) and deallocation (`ADDI X28`)

---

## 👤 Author

**Tasmiya Fathima Shabeer Ahmed** — [github.com/tasmiiya](https://github.com/tasmiiya) · [linkedin.com/in/tasmiyafathima](https://www.linkedin.com/in/tasmiyafathima/)
