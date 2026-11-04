default rel

global strlen
global itoc
global itos
global atoi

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

; int64_t atoi(char*)
atoi:
    ; Set the number to be returned to 0 initially
    xor     eax, eax
    ; Set the counter to 0
    xor     ecx, ecx
    ; Clear the higher bytes of r11
    xor     r11d, r11d
    ; Set rsi to 10 for multiplication (no need to set it each time)
    mov     esi, 10
_atoi_loop:
    ; Check if the current character is the new line ('\n', decimal 10)
    mov     r11b, [rdi+rcx]
    cmp     r11b, 10
    je      _atoi_end

    ; Subtract 48 to convert ascii to integer
    sub     r11b, 48

    ; Multiply the number (rax) by 10 for each digit
    imul     esi

    ; Then add the next digit
    add     rax, r11

    inc     rcx
    jmp     _atoi_loop
_atoi_end:
    ret