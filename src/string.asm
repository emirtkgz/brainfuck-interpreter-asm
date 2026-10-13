default rel

global strlen
global itoc
global itos

section .text
; size_t strlen(const char* str)
strlen:
    xor     rax, rax
    jmp     _strlen_loop

_strlen_inc:
    inc     rax
_strlen_loop:
    cmp     byte [rdi + rax], 0 ; Compare the char to \0
    jne     _strlen_inc

    ret     

; char itoc(int x)
itoc:
    mov     rax, rdi
    add     rax, 48
    ret

; 
itos:
