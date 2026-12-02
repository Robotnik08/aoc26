extern fopen
extern fgets
extern printf
extern strlen
extern fclose

section .note.GNU-stack noalloc noexec nowrite progbits

section .data
    filename db "./day2/input.txt", 0
    format db "Format: %s, len %d", 10, 0
    format_step_debug db "Current character: %c, Last character: %c, Step amount: %d", 10, 0
    format_result_1 db "Result 1: %d", 10, 0
    format_result_2 db "Result 2: %d", 10, 0
    mode db "r", 0
    walk_cycle db "roygbv"

%define INPUT_SIZE 2000
%define WALK_CYCLE_LENGTH 6

section .bss
    input resb INPUT_SIZE
    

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

    lea rdi, [rel input]
    mov rsi, INPUT_SIZE
    mov rdx, rbx
    call fgets
    
    ; length
    lea rdi, [rel input]
    call strlen

    mov r12, rax
    lea r13, [rel input]

    ; lea rdi, [rel format]
    ; lea rsi, [rel input]
    ; mov rdx, r12
    ; xor eax, eax
    ; call printf

.done_read:
    mov r14, 0 ; i
    mov r15, 0 ; amount steps

    mov r10b, 'r'

.walk_loop:
    xor rdi, rdi
    mov dil, byte [r13 + r14]

    mov rsi, r10
    call find_next_walk_cycle

    add r15, rax

    mov r10b, [r13 + r14]
    
    inc r14
    cmp r14, r12
    jl .walk_loop ; i < len


    lea rdi, [rel format_result_1]
    mov rsi, r15
    xor eax, eax
    call printf

    mov r15, r12
    imul r15, 6
    sub r15, 5
    
    lea rdi, [rel format_result_2]
    mov rsi, r15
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

; dil: current char
; sil: next chat
find_next_walk_cycle:
    sub rsp, 8

    lea r11, [rel walk_cycle]

    mov r8, 0 ; index current char
    mov r9, 0 ; index last char
    mov r10, 0 ; i for loop

.find_indexes_loop:

    cmp dil, byte [r11 + r10]
    jne .skip_set_current

    mov r8, r10
.skip_set_current:

    cmp sil, byte [r11 + r10]
    jne .skip_set_last

    mov r9, r10
.skip_set_last:

    inc r10
    cmp r10, WALK_CYCLE_LENGTH
    jne .find_indexes_loop

    ; roygbv
    ; (6 - (r9 - r8)) % 6
    ; edgecase, same letter should be 6
    cmp r8, r9
    je .edgecase

    sub r9, r8
    mov rax, 6
    sub rax, r9

    mov rcx, 6
    xor rdx, rdx
    div rcx

    mov r9, rdx
    jmp .end_func

.edgecase:
    mov r9, 6

.end_func:

    mov [rsp], r9

    ; ; copy for print
    ; mov r10b, dil
    ; mov r11b, sil
    ; lea rdi, [rel format_step_debug]
    ; mov sil, r10b
    ; mov dl, r11b
    ; mov rcx, r9
    ; xor eax, eax
    ; call printf


    mov rax, [rsp]
    add rsp, 8
    ret

    ret