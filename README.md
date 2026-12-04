# brainfuck-interpreter-asm
 
A [Brainfuck](https://en.wikipedia.org/wiki/Brainfuck) interpreter written in x86-64 assembly (NASM syntax) for Linux. It uses raw syscalls for all I/O and has no libc dependency.
 
## Features
 
- Supports all eight Brainfuck commands: `> < + - . , [ ]`
- 30,000-byte tape on the stack, zero-initialized, with 8-bit wrapping cells
- Nested loops
- Tiny codebase split into small modules (I/O, strings, integers, memory)
 
## Requirements
 
- Linux x86-64
- [NASM](https://www.nasm.us/)
- GNU `ld` (binutils)
 
## Usage
 
Run the interpreter, type a Brainfuck program (up to 1000 bytes, on a single line), and press Enter:
 
```bf
./out/bf
>++++++++[<+++++++++>-]<.>++++[<+++++++>-]<+.+++++++..+++.>>++++++[<+++++++>-]<++.------------.>++++++[<+++++++++>-]<+.<.+++.------.--------.>>>++++[<++++++++>-]<+.
Hello, World!
```
 
### I/O behavior
 
| Command | Behavior |
|---------|----------|
| `.` | Writes the current cell's byte to stdout |
| `,` | Reads one character from stdin parses its ASCII decimal value and stores it in the current cell |
 
The program itself is read from stdin first, so `,` input comes from the lines that follow it.
 
## Instruction set
 
| Command | Meaning |
|---------|---------|
| `>` | Move the data pointer right |
| `<` | Move the data pointer left |
| `+` | Increment the current cell |
| `-` | Decrement the current cell |
| `.` | Output the current cell |
| `,` | Read a number into the current cell |
| `[` | Jump past the matching `]` if the current cell is 0 |
| `]` | Jump back to the matching `[` if the current cell is non-zero |
 
Any other character is ignored.
 
## How it works
 
1. `main` reserves 30,000 bytes on the stack for the tape and zeroes it with `rep stosb`.
2. The program is read from stdin into a 1000-byte buffer.
3. The interpreter loop dispatches on the byte at the code pointer (`r12`); `rbx` is the data pointer.
4. On `[`, the address is pushed onto the stack. If the cell is 0, the code is scanned forward with a nesting counter to find the matching `]`. On `]`, the address is popped and execution jumps back if the cell is non-zero.
5. When the end of the code is reached, a newline is printed and the process exits via `sys_exit`.
 
## Known limitations
 
- Linux x86-64 only
- The data pointer is not bounds-checked
- Programs are limited to 1000 bytes and must be entered on one line
 
## Helpful Resources
- https://github.com/sunjay/brainfuck/blob/master/brainfuck.md (Brainfuck Specification)
- https://gist.github.com/roachhd/dce54bec8ba55fb17d3a (Brainfuck Basics)
- https://sange.fi/esoteric/brainfuck/impl/interp/i.html (Online Brainfuck Interpreter)
- https://blog.rchapman.org/posts/Linux_System_Call_Table_for_x86_64/ (Linux Syscalls)
- https://www.uclibc.org/docs/psABI-x86_64.pdf (System V AMD64 ABI)

## License
 
[MIT](LICENSE)
 

