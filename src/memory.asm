global alloc

section .bss
prog_brk resb 8

section .text
; void* alloc(size_t size)
alloc:
    ; Save r12 to stack (callee saved register)
    push    r12
    ; Save the rdi(size) to r12
    mov     r12, rdi
    
    xor     edi, edi ; void* addr = 0
    mov     rax, 12  ; sys_brk
    syscall

    mov    qword[prog_brk], rax ; Save the returned program break
    
    lea     rdi, [rax + r12]
    mov     rax, 12 ; sys_brk
    syscall

    mov     rax, [prog_brk]

    pop     r12 ; Restore r12
    ret

   