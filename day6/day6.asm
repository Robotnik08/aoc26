extern fopen
extern fgets
extern printf
extern strlen
extern fclose
extern atoll

section .note.GNU-stack noalloc noexec nowrite progbits

section .data
    filename db "./day6/input.txt", 0
    format_string db "%s", 10, 0
    format_number db "%d", 10, 0
    format_part_1 db "Part 1: %d", 10, 0
    format_part_2 db "Part 2: %d", 10, 0
    mode db "r", 0

; first qword, amount
; qwords after, which numbers
%define connection_size 40
%define connection_amount 2048

%define target_light 2026
; %define target_light 7

section .bss
    input_buffer resb 256
    connections resb connection_size * connection_amount

    queue resq connection_amount
    visited resb connection_amount
    distances resq connection_amount

    corners resq 4
    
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

    test rax, rax
    jz .done_read

    ; lea rdi, [rel format_string]
    ; lea rsi, [rel input_buffer]
    ; xor eax, eax
    ; call printf

    lea r12, [rel input_buffer]
    
    mov rdi, r12
    call atoll

    mov r13, rax ; left number
    
    ; lea rdi, [rel format_number]
    ; mov rsi, r13
    ; xor eax, eax
    ; call printf

.loop_until_minus:
    cmp byte [r12], '-'
    je .end_loop_minus

    inc r12
    jmp .loop_until_minus

.end_loop_minus:
    inc r12

.right_number_loop:
    mov rdi, r12
    call atoll

    mov rsi, r13
    mov rdi, rax
    call push_number_connection

    ; lea rdi, [rel format_number]
    ; mov rsi, rax
    ; xor eax, eax
    ; call printf

.comma_loop:
    cmp byte [r12], 0
    je .end_loop_right_number
    cmp byte [r12], ','
    je .end_comma_loop

    inc r12
    jmp .comma_loop

.end_comma_loop:
    inc r12

    jmp .right_number_loop

.end_loop_right_number:
    jmp .read_loop

.done_read:
    ; mov rdi, 2
    ; mov rsi, 3
    ; call distance_from

    ; lea rdi, [rel format_number]
    ; mov rsi, rax
    ; xor eax, eax
    ; call printf

; part 1
    ; push each corner onto the stack, corners are the ones with only 2 connections
    mov r8, 0 ; i
    mov r9, 0 ; corners
    
.for_each_number:
    mov r10, r8
    imul r10, connection_size
    cmp qword [connections + r10], 2
    jne .continue_for_each_number

    mov qword [corners + r9 * 8], r8
    inc r9

    cmp r9, 4
    je .break_for_each_number ; found all we need
    
.continue_for_each_number:
    inc r8
    cmp r8, connection_amount
    jl .for_each_number

.break_for_each_number:

    mov r8, 0 ; i
    
.for_each_number_corner_check:
    mov r10, r8
    imul r10, connection_size
    cmp qword [connections + r10], 4 ; only 4 directions are candidates
    jne .continue_for_each_number_corner_check

    mov r9, 0
    mov r10, 0 ; current_distance

.for_each_corner:
    mov rdi, qword [corners + r9 * 8]
    mov rsi, r8
    call distance_from

    cmp rax, -1
    je .continue_for_each_number_corner_check

    cmp r9, 0
    jne .skip_set_distance
    mov r10, rax ; initial

.skip_set_distance:
    cmp r10, rax
    jne .continue_for_each_number_corner_check


    inc r9
    cmp r9, 4
    jl .for_each_corner
    jmp .break_for_each_number_corner_check ; found center

.continue_for_each_number_corner_check:
    inc r8
    cmp r8, connection_amount
    jl .for_each_number_corner_check

.break_for_each_number_corner_check:

    lea rdi, [rel format_part_1]
    mov rsi, r8
    xor eax, eax
    call printf

; part 2

;; manually look in desmos, 
;; only info you need to triangulate it to two points is position of 1, 2, 3 and center, we can get possible center coords relative to 1 2 and 3
;; after that, compare center to 2026, only 2 possible coords will remain

    mov rdi, target_light
    mov rsi, 1
    call distance_from
    
    lea rdi, [rel format_number]
    mov rsi, rax
    xor eax, eax
    call printf
    
    mov rdi, target_light
    mov rsi, 2
    call distance_from
    
    lea rdi, [rel format_number]
    mov rsi, rax
    xor eax, eax
    call printf

    mov rdi, target_light
    mov rsi, 3
    call distance_from
    
    lea rdi, [rel format_number]
    mov rsi, rax
    xor eax, eax
    call printf

    

    mov rdi, 1480
    mov rsi, 1
    call distance_from
    
    lea rdi, [rel format_number]
    mov rsi, rax
    xor eax, eax
    call printf
    
    mov rdi, 1480
    mov rsi, 2
    call distance_from
    
    lea rdi, [rel format_number]
    mov rsi, rax
    xor eax, eax
    call printf

    mov rdi, 1480
    mov rsi, 3
    call distance_from
    
    lea rdi, [rel format_number]
    mov rsi, rax
    xor eax, eax
    call printf

    
    mov rdi, 1480
    mov rsi, target_light
    call distance_from
    
    lea rdi, [rel format_number]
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

; rdi: numB
; rsi: numA
push_number_connection:
    lea rcx, [rel connections]

    mov r10, rsi
    imul r10, connection_size

    mov r11, qword [rcx + r10]
    imul r11, 8
    add r11, 8
    add r10, r11
    
    mov qword [rcx + r10], rdi
    sub r10, r11
    inc qword [rcx + r10] ; up amount


    mov r10, rdi
    imul r10, connection_size

    mov r11, qword [rcx + r10]
    imul r11, 8
    add r11, 8
    add r10, r11
    
    mov qword [rcx + r10], rsi
    sub r10, r11
    inc qword [rcx + r10] ; up amount

    ret

; rdi: numB
; rsi: numA
; rax: distance
distance_from:
    push rdi
    
    lea rdi, [rel visited]
    xor eax, eax
    mov ecx, 2048
    rep stosb

    pop rdi

    mov qword [rel distances + rsi * 8], 0

    push r8
    push r9
    push r10

    cmp rsi, rdi
    je .found_zero

    mov r8, 0 ; q head
    mov r9, 0 ; q tail

    ; enqueue rsi
    mov [rel queue + r9 * 8], rsi
    inc r9

.while_queue_full:
    cmp r8, r9
    je .no_path

    ; dequeue to r10
    mov r10, [rel queue + r8 * 8]
    inc r8

    mov rdx, 0 ; i

.for_each_connection:
    push r10
    imul r10, connection_size
    mov r11, qword [rel connections + r10 + rdx * 8 + 8]
    pop r10

    cmp byte [rel visited + r11], 1
    je .continue_for_each_connection
    mov byte [rel visited + r11], 1

    ; set distance
    mov rcx, [rel distances + r10 * 8]
    inc rcx
    mov [rel distances + r11 * 8], rcx

    cmp r11, rdi
    je .found_path


    ; enqueue r11
    mov [rel queue + r9 * 8], r11
    inc r9

.continue_for_each_connection:
    inc rdx
    push r10
    imul r10, connection_size
    cmp rdx, qword [rel connections + r10]
    pop r10
    jl .for_each_connection

    jmp .while_queue_full

.no_path:
    xor rax, rax
    mov rax, -1 ; no path found
    jmp .return

.found_path:
    xor rax, rax
    mov rax, rcx
    jmp .return

.found_zero:
    xor rax, rax
    jmp .return

.return:
    pop r10
    pop r9
    pop r8

    ret