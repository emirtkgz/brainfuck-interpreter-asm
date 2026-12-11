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
; errors.asm
extern error_out_of_bounds

section .data
stack_size dq 30000

section .bss
; The brainfuck code inputed by the user
code   resb 1000

; ~~~ IO buffers ~~~
; A 1 byte buffer that stores the numbers (ascii) inputed
read_buffer resb 1
; A 2 byte buffer that stores the character to be printed and a null terminator
print_buffer resb 2

; ~~~ Brainfuck Stack Pointers ~~~
; Pointer to where the brainfuck program stack starts
bf_stack_start resq 1
; Pointer to where the brainfuck program stack ends
bf_stack_end   resq 1

section .text
main:
    ; Reserve space for Brainfuck stack
    sub     rsp, [stack_size]

    ; Initialize every value to 0 inside the stack
    mov     ecx, [stack_size]  ; number of bytes to write
    xor     eax, eax           ; value to write (0)
    lea     rdi, [rsp]         ; address to start
    rep stosb

    lea     rbx, [rsp]            ; rbx will be the stack pointer
    mov     [bf_stack_start], rbx ; Save the address of stack's beginning

    mov     [bf_stack_end], rbx      ; Copy the starting address to the end pointer
    mov     rax, [stack_size]
    add     qword[bf_stack_end], rax ; Then add the stack size to get to the end

    mov     rsi, 1000
    lea     rdi, [code]
    call    input ; Get the brainfuck code from the user
    
    mov     r13, rax    ; r13 will be the code size
    dec     r13         ; remove the new space
    lea     r12, [code] ; r12 will be the code pointer

    parse_code:
        ; Check for end of code (program counter - code start == code size)
        lea     rax, [r12]
        sub     rax, code
        cmp     rax, r13
        je      end

        ; Switch-case for the code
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
        cmp     byte [r12], 91 ; [
        je      loop_start
        cmp     byte [r12], 93 ; ]
        je      loop_end

        ; Continue if it is a different character
        jmp     continue
    move_right:
        ; Check if stack goes out of bounds
        cmp     rbx, [bf_stack_end]
        jne     _move_right.continue
        ; If so throw an error and end the program
        call    error_out_of_bounds
        jmp     end
    _move_right.continue:
        inc     rbx
        jmp     continue
    move_left:
        ; Check if stack goes out of bounds
        cmp     rbx, [bf_stack_start]
        jne     _move_left.continue
        ; If so throw an error and end the program
        call    error_out_of_bounds
        jmp     end
    _move_left.continue:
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
        mov     esi, 1 ; 1 digit to be read
        lea     rdi, [read_buffer]
        call    input

        mov     al, [read_buffer]
        mov     [rbx], al ; Replace the value in the stack with the value read
        
        jmp     continue

    ; ~~~~~~~~~~~~~~~~~~~~~~~~~~ Loop Start ~~~~~~~~~~~~~~~~~~~~~~~~~~
    loop_start:
        ; Push the address of '[' into the stack so it can be jumped back
        push    r12
        ; Check if the value in the stack is zero (Continue the execution if not)
        cmp     byte[rbx], 0
        je      _loop_start.jump_end

        ; If it is a non-zero value continue with the code
        jmp     continue

    _loop_start.jump_end:
        ; rcx will check the nestedness 
        ; E.g. 1      2  3    4
        ;      [ **** [**] ** ]
        ; The matching bracket for 1 is 4, but when code is looped 3 comes before 4.
        ; So have variable to check how much nested our code is to get the matching bracket
        ; rcx increases with [ and decreases with ] and the bracket is taken as matching only when rcx = 0
        xor     ecx, ecx

        _loop_start.jump_end.loop:
            ; Loop through the code to find the matching ']'
            inc     r12

            ; Increment rcx if character is [
            cmp     byte[r12], 91 ; '['
            je      _loop_start.jump_end.loop.case_91

            ; Check if character is ]
            cmp     byte[r12], 93 ; ']'
            je      _loop_start.jump_end.loop.case_93

            ; If it is a different character continue
            jmp     _loop_start.jump_end.loop
        _loop_start.jump_end.loop.case_91:
            inc     rcx
            jmp     _loop_start.jump_end.loop

        _loop_start.jump_end.loop.case_93:
            ; Check if rcx is zero (If so matching bracket is found)
            cmp     rcx, 0
            je      _loop_start.jump_end.loop_end

            ; If not decrement rcx
            dec     rcx
            jmp     _loop_start.jump_end.loop

        _loop_start.jump_end.loop_end:
            ; Program pointer is already at the adress of the matching ]
            ; So continue parsing the code normally
            jmp     parse_code

    ; ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

    ; ~~~~~~~~~~~~~~~~~~~~~~~~~~ Loop End ~~~~~~~~~~~~~~~~~~~~~~~~~~
    loop_end:
        ; Pop the address of the matching '[' into rcx
        pop     rcx

        ; Check if the value in the stack is non-zero (Continue the execution if not)
        cmp     byte [rbx], 0
        jne     _loop_end_jump_start

        ; If it is zero continue with the code
        jmp     continue

    _loop_end_jump_start:
        ; Move the program counter to the adress of matching '['
        mov     r12, rcx
        jmp     parse_code

    ; ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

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















