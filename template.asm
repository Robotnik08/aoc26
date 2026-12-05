extern fopen
extern fgets
extern printf
extern strlen
extern fclose

section .note.GNU-stack noalloc noexec nowrite progbits

section .data
    filename db "./dayX/input.txt", 0
    format_string db "%s", 10, 0
    format_number db "%d", 10, 0
    format_part_1 db "Part 1: %d", 10, 0
    format_part_2 db "Part 2: %d", 10, 0
    mode db "r", 0


section .bss
    input_buffer resb 256
    
section .text
    global main

main:
    push rbp
    mov rbp, rsp

    lea rdi, [rel filename]
    lea rsi, [rel mode]
    call fopen

    test rax, rax
    jz .error

    mov rbx, rax

.read_loop:
    lea rdi, [rel input_buffer]
    mov rsi, 256
    mov rdx, rbx
    call fgets

.done_read:



.cleanup:
    mov rdi, rbx
    call fclose

    add rsp, 8
    pop rbx
    xor eax, eax
    jmp .return

.error:
    mov eax, 1

.return:
    mov rsp, rbp
    pop rbp
    ret