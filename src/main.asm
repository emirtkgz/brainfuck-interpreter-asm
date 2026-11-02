default rel

global main

; io.asm
extern print
extern input
; string.asm
extern itoc
extern itos
extern strlen
; memory.asm
extern alloc
; integer.asm
extern numDigits

section .data
msg   db "Hello", 10, 0

section .bss
code   resb 1000

section .text
main:
    push    rbp
    mov     rbp, rsp

    sub     rsp, 30000 ; Brainfuck stack
    mov     ecx, 30000
    xor     eax, eax
    lea     rdi, [rsp]
    rep stosb          ; Init stack to 0
    lea     rbx, [rsp] ; rbx will be the start of the stack

    mov     rsi, 1000
    lea     rdi, [code]
    call    input ; Get the brainfuck code from the user
    
    mov     r13, rax    ; r13 will be the code size
    lea     r12, [code] ; r12 will be the code pointer


    ; Just a prototype
    ; parse_code:
    ; mov     rdi, msg
    ; mov     rsi, 10
    ; call    print

    ;     lea     rax, [r12]
    ;     sub     rax, code
    ;     cmp     rax, r13
    ;     je      end

    ;     cmp     byte [r12], 62 ; >
    ;     je      move_right
    ;     cmp     byte [r12], 60 ; <
    ;     je      move_left
    ;     cmp     byte [r12], 43 ; +
    ;     je      increment
    ;     cmp     byte [r12], 45 ; -
    ;     je      decrement
    ;     cmp     byte [r12], 46 ; .
    ;     je      write
    ; move_right:
    ;     inc     rbx
    ;     jmp     continue
    ; move_left:
    ;     dec     rbx
    ;     jmp     continue
    ; increment:
    ;     inc     byte [rbx]
    ;     jmp     continue
    ; decrement:
    ;     dec     byte [rbx]
    ;     jmp     continue
    ; write:
    ;     mov     rsi, 1
    ;     mov     rdi, [rbx]
    ;     call    print
    ;     jmp     continue
    ; read:
    ;     mov     rsi, 1
    ;     lea     rdi, [rbx]
    ;     call    input
    ;     jmp     continue
    ; continue:
    ;     inc     r12
    ;     jmp     parse_code

    ; end:

    mov     rsp, rbp
    pop     rbp

    xor     rax, rax ; EXIT_SUCCESS
    ret















