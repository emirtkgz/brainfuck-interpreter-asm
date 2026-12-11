global error_out_of_bounds

; io.asm
extern print

section .rodata
msg_out_of_bounds db "Error: Stack pointer out of bounds!", 0
len_msg_out_of_bounds equ ($ - msg_out_of_bounds)

section .text
; An error function that prints the 
error_out_of_bounds:
    mov     rsi, len_msg_out_of_bounds
    mov     rdi, msg_out_of_bounds
    call    print
    ret