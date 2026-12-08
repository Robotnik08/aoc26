extern fopen
extern fgets
extern printf
extern strlen
extern fclose
extern atoll

section .note.GNU-stack noalloc noexec nowrite progbits

section .data
    filename db "./day8/input.txt", 0
    format_string db "%s", 10, 0
    format_number db "%d", 10, 0
    format_part_1 db "Part 1: %s", 10, 0
    format_part_2 db "Part 2: %s", 10, 0
    mode db "r", 0
    seed_length dq 0
    

section .bss
    input_buffer resb 256
    seed resb 256
    result_buffer resb 256
    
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

; line 1
    lea rdi, [rel seed]
    mov rsi, 256
    mov rdx, rbx
    call fgets

    lea rdi, [rel seed]
    add rdi, 6
    xor rax, rax
    call strlen

    sub rax, 1

    mov [rel seed_length], rax

; line 2
    lea rdi, [rel input_buffer]
    mov rsi, 256
    mov rdx, rbx
    call fgets

    lea rdi, [rel input_buffer]
    add rdi, 16
    call atoll

    mov r12, rax ; start index

; line 3
    lea rdi, [rel input_buffer]
    mov rsi, 256
    mov rdx, rbx
    call fgets

    lea rdi, [rel input_buffer]
    add rdi, 17
    call atoll

    mov r13, rax ; password length

.done_read:
    mov rdi, r12
    mov rsi, r13
    call get_full_password

    lea rdi, [rel format_part_1]
    lea rsi, [rel result_buffer]
    xor rax, rax
    call printf

    mov rdi, 100000000000000
    add rdi, r12
    mov rsi, r13
    call get_full_password

    lea rdi, [rel format_part_2]
    lea rsi, [rel result_buffer]
    xor rax, rax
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

; rdi: position
; rax: char
char_at:
    mov rsi, [rel seed_length]

.trace_back:
    cmp rdi, rsi
    jb .return

    mov rax, rdi
    sub rax, rsi
    imul rax, 8
    add rax, 1

    cvtsi2sd xmm0, rax
    sqrtsd xmm0, xmm0
    cvttsd2si rax, xmm0

    sub rax, 1
    shr rax, 1 ; / 2

    mov rdx, rax
    inc rdx ; step
 
    mov rcx, rax
    imul rcx, rdx
    shr rcx, 1 ; / 2
    add rcx, rsi

    mov rax, rdi
    sub rax, rcx

    mov rdi, rdx
    imul rdi, 2
    sub rdi, 2
    sub rdi, rax
    

    cmp rdi, rsi
    jae .trace_back

.return:
    xor rax, rax
    lea rdx, [rel seed]
    movzx rax, byte [rdx + rdi + 6]
    ret

; rdi: start
; rsi: length
get_full_password:
    mov r8, 0 ; i

.for_each_character:
    push rdi
    push rsi

    add rdi, r8
    sub rdi, 1 ; fix off by one
    call char_at

    mov byte [rel result_buffer + r8], al

    pop rsi
    pop rdi

    inc r8
    cmp r8, rsi
    jl .for_each_character

    mov byte [rel result_buffer + rsi], 0

    ret