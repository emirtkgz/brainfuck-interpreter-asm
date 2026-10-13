default rel

global print
global input

section .text
; void print(const char* message, size_t lenght)
print:
    mov     rdx, rsi; lenght
    mov     rsi, rdi ; message   
    mov     edi, 1 ; STDOUT = 1

    mov     eax, 1 ; sys_write
    syscall

    ret

; size_t input(char* buf, size_t max_size)
input:
    mov     rdx, rsi
    lea     rsi, [rdi]
    xor     edi, edi ; STDIN = 0
    xor     eax, eax ; sys_read
    syscall

    ret