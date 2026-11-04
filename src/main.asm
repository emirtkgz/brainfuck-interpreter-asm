default rel

global main

; io.asm
extern print
extern input
; string.asm
extern itoc
extern itos
extern strlen
extern atoi
; memory.asm
extern alloc
; integer.asm
extern numDigits

section .data
stack_size dq 30000



section .bss
code   resb 1000
; A 11 byte buffer that stores the numbers (ascii) inputed and the new line 
read_buffer resb 11
; A 2 byte buffer that stores the character to be printed and a null terminator
print_buffer resb 2

section .text
main:
    ; Reserve space for Brainfuck stack
    sub     rsp, [stack_size]

    ; Initialize every value to 0 inside the stack
    mov     ecx, [stack_size]  ; number of bytes to write
    xor     eax, eax           ; value to write (0)
    lea     rdi, [rsp]         ; address to start
    rep stosb

    lea     rbx, [rsp] ; rbx will be the stack pointer

    mov     rsi, 1000
    lea     rdi, [code]
    call    input ; Get the brainfuck code from the user
    
    mov     r13, rax    ; r13 will be the code size
    dec     r13         ; remove the new space
    lea     r12, [code] ; r12 will be the code pointer

    parse_code:
        ; Check for end of code
        lea     rax, [r12]
        sub     rax, code
        cmp     rax, r13
        je      end

        cmp     byte [r12], 62 ; >
        je      move_right
        cmp     byte [r12], 60 ; <
        je      move_left
        cmp     byte [r12], 43 ; +
        je      increment
        cmp     byte [r12], 45 ; -
        je      decrement
        cmp     byte [r12], 46 ; .
        je      write
        cmp     byte [r12], 44 ; ,
        je      read

        ; Continue if it is a different character
        jmp     continue
    move_right:
        inc     rbx
        jmp     continue
    move_left:
        dec     rbx
        jmp     continue
    increment:
        inc     byte [rbx]
        jmp     continue
    decrement:
        dec     byte [rbx]
        jmp     continue
    write:
        mov     esi, 2                  ; 2 bytes to print
        mov     al, [rbx]               ; Read the value in the stack and put that byte into al register
        mov     byte[print_buffer], al  ; Move that value into the print buffer
        lea     rdi, [print_buffer]
        call    print

        jmp     continue
    read:
        mov     esi, 10 ; 10 digits max to be read
        lea     rdi, [read_buffer]
        call    input

        lea     rdi, [read_buffer]
        call    atoi ; Convert the ascii number to int

        mov     [rbx], rax ; Replace the value in the stack with the value read
        
        jmp     continue
    continue:
        inc     r12
        jmp     parse_code

    end:

    ; Print a new line
    mov     esi, 2
    mov     byte[print_buffer], 10 ; Character '\n'
    mov     rdi, print_buffer
    call    print

    xor     edi, edi ; EXIT_SUCCESS
    mov     eax, 60  ; sys_exit
    syscall















