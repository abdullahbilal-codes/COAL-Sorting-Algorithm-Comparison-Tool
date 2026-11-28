# Sorting Algorithm Comparison Tool (COAL Lab)

A console-based 32-bit Assembly Language (MASM) project that compares the efficiency of three sorting algorithms: Bubble Sort, Selection Sort, and Insertion Sort. 

## 📌 Features
- Runs all three algorithms on a fresh copy of the same input array.
- Accurately counts Comparisons and Swaps for each algorithm.
- Supports both Ascending and Descending sorting orders.
- Displays a dynamic Comparison Table.
- Identifies the most efficient algorithm based on the data arrangement.

## 🛠️ Tools & Technologies
- **Language:** x86 Assembly (32-bit)
- **Assembler:** MASM (Microsoft Macro Assembler)
- **Library:** Irvine32
- **IDE:** Visual Studio (x86)

## 🧠 COAL Concepts Applied
- Nested Loops & Stack Operations (`PUSH`/`POP` for ECX)
- Indirect Array Addressing (`[ESI*4]` for DWORD arrays)
- Conditional Jumps (`CMP`, `JE`, `JGE`, `JLE`, etc.)
- Modular Programming (Separate Procedures)

## 🚀 How to Run
1. Open the project in Visual Studio.
2. Ensure MASM build customizations are enabled and set to x86.
3. Run `main.asm`.
