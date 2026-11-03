default rel

global strlen
global itoc
global itos

; integer.asm
extern numDigits
; memory.asm
extern alloc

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
; (char*, size) itos(uint64_t x)
itos:
    ; Save the r12, r13, rbx, r14 (call-preserved)
    push    r12
    push    r13
    push    rbx
    push    r14

    ; Save the x to r12
    mov     r12, rdi

    ; Get the size and save it to r14
    call    numDigits
    mov     r14, rax
    inc     r14       ; Increment the size by one for '\0'

    ; Allocate memory for the string
    mov     rdi, r14
    call    alloc

    ; Save the char* to r13
    mov     r13, rax

    ; Get the x to rax
    mov     rax, r12

    ; Set counter to zero
    xor     ebx, ebx
_itos_loop:
    ; Set higher bits to zero
    xor     edx, edx
    ; Divisor(10)
    mov     rdi, 10
    div     rdi

    ; Save the quotient
    push    rax

    ; Convert the remainder to char
    mov     rdi, rdx
    call    itoc

    ; Write the chars to the string
    lea     rcx, [r13 + r14-2]  ; index(rcx) = address + size - 2 - i
    sub     rcx, rbx
    mov     [rcx], al ; Move only the first byte of rax (otherwise other bytes at rcx are set to 0)

    ; Increment the counter
    inc     rbx

    ; Restore the quotient
    pop     rax

    ; Check if quotient is 0 (No digits left)
    cmp     rax, 0
    jne     _itos_loop
_itos_end:
    ; Put the null terminator to the end of the string
    mov     byte[r13+rbx], 0

    mov     rax, r13
    mov     rdx, r14

    pop     r14
    pop     rbx
    pop     r13
    pop     r12

    ret


