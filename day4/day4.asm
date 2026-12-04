extern fopen
extern fgets
extern printf
extern strlen
extern fclose

section .note.GNU-stack noalloc noexec nowrite progbits

section .data
    filename db "./day4/input.txt", 0
    format_string db "%s", 10, 0
    format_number db "%d", 10, 0
    format_part_1 db "Part 1: %d", 10, 0
    format_part_2 db "Part 2: %d", 10, 0
    mode db "r", 0

section .bss
    input_buffer resb 256
    full_buffer resb 51200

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

    mov r12, 0 ; p1
    mov r13, 0 ; full code length
    lea r14, [rel full_buffer]
    lea r15, [rel input_buffer]
.read_loop:
    lea rdi, [rel input_buffer]
    mov rsi, 256
    mov rdx, rbx
    call fgets

    test rax, rax
    jz .done_read

    lea rdi, [rel input_buffer]
    call strlen

    ; add input_buffer to full_buffer
    mov r8, 0
.string_append_loop:
    movzx rcx, byte [r15 + r8]
    cmp rcx, 10 ; '\n'
    je .end_append_loop
    cmp rcx, 13 ; '\r'
    je .end_append_loop

    mov byte [r14 + r13], cl
    inc r13
    inc r8
    cmp r8, rax
    jl .string_append_loop
.end_append_loop:

    lea rdi, [rel input_buffer]
    mov rsi, rax
    call get_lowest_pattern

    add r12, rax

    ; lea rdi, [rel format_number]
    ; mov rsi, rax
    ; xor eax, eax
    ; call printf

    jmp .read_loop

.done_read:
    lea rdi, [rel format_part_1]
    mov rsi, r12
    xor eax, eax
    call printf
    
    mov rdi, r14
    mov rsi, r13
    call get_lowest_pattern
    
    lea rdi, [rel format_part_2]
    mov rsi, rax
    xor eax, eax
    call printf
    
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


; rdi: char*
; rsi: len
get_lowest_pattern:
    mov r8, 1 ; lowest pattern tester, n < len

.for_length:
    mov r9, 0 ; each offset, i < r8

.for_offset:
    mov r10, r9 ; each character per offset, j < len

    mov r11, 0 ; current_char

.for_char:
    movzx rcx, byte [rdi + r10]
    cmp rcx, 10 ; '\n'
    je .continue_for_char
    cmp rcx, 13 ; '\r'
    je .continue_for_char
    cmp rcx, '?'
    je .continue_for_char

    cmp r11, 0
    jne .skip_set_character

    mov r11, rcx

.skip_set_character:
    
    cmp r11, rcx
    jne .continue_for_length ; not a match, try different length

.continue_for_char:
    add r10, r8
    cmp r10, rsi
    jl .for_char

.continue_for_offset:
    inc r9
    cmp r9, r8
    jl .for_offset

    ; no conflicts
    jmp .found_match

.continue_for_length:
    inc r8
    cmp r8, rsi
    jl .for_length

.found_match:
    xor rax, rax
    mov rax, r8 ; lowest pattern
    ret
    