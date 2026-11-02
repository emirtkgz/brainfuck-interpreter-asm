global numDigits

section .text
; uint64_t numDigits(uint64_t num);
numDigits:
    ; Set counter=0
    xor     ecx, ecx

    ; Dividend (num)
    mov     rax, rdi
    ; Divisor (10)
    mov     rdi, 10
    
_numDigits_loop:
    ; Set higher bits to zero
    xor     edx, edx

    ; Continue dividing the quotient
    div     rdi
    inc     rcx

    ; Check if quotient is zero
    test    rax, rax
    jnz     _numDigits_loop

    mov     rax, rcx
    ret