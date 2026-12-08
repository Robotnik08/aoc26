extern fopen
extern fgets
extern printf
extern strlen
extern fclose
extern sscanf

section .note.GNU-stack noalloc noexec nowrite progbits

section .data
    filename db "./day7/input.txt", 0
    format_string db "%s", 10, 0
    format_number db "%d", 10, 0
    format_part_1 db "Part 1: %.0f,%.0f", 10, 0
    format_part_2 db "Part 2: %.0f,%.0f", 10, 0
    format_part_1_no_solution db "Part 1 not determined", 0
    format_part_2_no_solution db "Part 2 not determined", 0
    format_at db "%7s is at %lld,%lld", 0
    format_between db "%7s is between %7s and %7s", 0
    format_from db "%7s is %lld,%lld from %7s", 0
    mode db "r", 0
    part_1_x dq 0.0
    part_1_y dq 0.0
    part_2_x dq 0.0
    part_2_y dq 0.0
    name_part_1 dq "SHOVEL"
    name_part_2 dq "X"
    name_count dq 0
    row_count dq 0
    offset_x dq 0
    offset_y dq 0
    solved_value dq 0.0
    one_float dq 1.0
    two_float dq 2.0
    epsilon dq 1.0e-9
    

%define MAX_NAMES 1024
%define MAX_ROWS 1024
%define WIDTH 1025

section .bss
    input_buffer resb 256
    names resq MAX_NAMES
    pivot_row resq MAX_NAMES
    row_used resq MAX_ROWS
    x_matrix resq MAX_ROWS * WIDTH
    y_matrix resq MAX_ROWS * WIDTH
    name_buffer_a resb 8
    name_buffer_b resb 8
    name_buffer_c resb 8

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

    mov r12, qword [rel row_count] ; base
    imul r12, WIDTH

    mov qword [rel name_buffer_a], 0 ; set all 8 chars to 0
    mov qword [rel name_buffer_b], 0
    mov qword [rel name_buffer_c], 0


    lea rdi, [rel input_buffer]
    lea rsi, [rel format_at]
    lea rdx, [rel name_buffer_a]
    lea rcx, [rel offset_x]
    lea r8, [rel offset_y]
    xor eax, eax
    call sscanf

    cmp eax, 3
    je .line_at


    lea rdi, [rel input_buffer]
    lea rsi, [rel format_between]
    lea rdx, [rel name_buffer_a]
    lea rcx, [rel name_buffer_b]
    lea r8, [rel name_buffer_c]
    xor eax, eax
    call sscanf

    cmp eax, 3
    je .line_between


    lea rdi, [rel input_buffer]
    lea rsi, [rel format_from]
    lea rdx, [rel name_buffer_a]
    lea rcx, [rel offset_x]
    lea r8, [rel offset_y]
    lea r9, [rel name_buffer_b]
    xor eax, eax
    call sscanf

    cmp eax, 4
    je .line_from

    jmp .read_loop ; continue

.line_at:
    ; a = offset
    lea rdi, [rel name_buffer_a]
    call name_to_index

    mov rcx, r12
    add rcx, rax

    movsd xmm0, [rel x_matrix + rcx * 8]
    addsd xmm0, [rel one_float]
    movsd [rel x_matrix + rcx * 8], xmm0

    movsd xmm0, [rel y_matrix + rcx * 8]
    addsd xmm0, [rel one_float]
    movsd [rel y_matrix + rcx * 8], xmm0
    

    mov rcx, r12
    add rcx, MAX_NAMES

    cvtsi2sd xmm0, qword [rel offset_x]
    movsd [rel x_matrix + rcx * 8], xmm0
    
    cvtsi2sd xmm0, qword [rel offset_y]
    movsd [rel y_matrix + rcx * 8], xmm0

    jmp .end_if

.line_between:
    ; 2a - b - c = 0
    lea rdi, [rel name_buffer_a]
    call name_to_index

    mov rcx, r12
    add rcx, rax

    movsd xmm0, [rel x_matrix + rcx * 8]
    addsd xmm0, [rel two_float]
    movsd [rel x_matrix + rcx * 8], xmm0

    movsd xmm0, [rel y_matrix + rcx * 8]
    addsd xmm0, [rel two_float]
    movsd [rel y_matrix + rcx * 8], xmm0

    
    lea rdi, [rel name_buffer_b]
    call name_to_index

    mov rcx, r12
    add rcx, rax

    movsd xmm0, [rel x_matrix + rcx * 8]
    subsd xmm0, [rel one_float]
    movsd [rel x_matrix + rcx * 8], xmm0

    movsd xmm0, [rel y_matrix + rcx * 8]
    subsd xmm0, [rel one_float]
    movsd [rel y_matrix + rcx * 8], xmm0
    

    lea rdi, [rel name_buffer_c]
    call name_to_index

    mov rcx, r12
    add rcx, rax

    movsd xmm0, [rel x_matrix + rcx * 8]
    subsd xmm0, [rel one_float]
    movsd [rel x_matrix + rcx * 8], xmm0

    movsd xmm0, [rel y_matrix + rcx * 8]
    subsd xmm0, [rel one_float]
    movsd [rel y_matrix + rcx * 8], xmm0

    jmp .end_if

.line_from:
    ; a - b = offset
    lea rdi, [rel name_buffer_a]
    call name_to_index

    mov rcx, r12
    add rcx, rax

    movsd xmm0, [rel x_matrix + rcx * 8]
    addsd xmm0, [rel one_float]
    movsd [rel x_matrix + rcx * 8], xmm0

    movsd xmm0, [rel y_matrix + rcx * 8]
    addsd xmm0, [rel one_float]
    movsd [rel y_matrix + rcx * 8], xmm0


    lea rdi, [rel name_buffer_b]
    call name_to_index

    mov rcx, r12
    add rcx, rax

    movsd xmm0, [rel x_matrix + rcx * 8]
    subsd xmm0, [rel one_float]
    movsd [rel x_matrix + rcx * 8], xmm0

    movsd xmm0, [rel y_matrix + rcx * 8]
    subsd xmm0, [rel one_float]
    movsd [rel y_matrix + rcx * 8], xmm0
    

    mov rcx, r12
    add rcx, MAX_NAMES

    cvtsi2sd xmm0, qword [rel offset_x]
    movsd [rel x_matrix + rcx * 8], xmm0
    
    cvtsi2sd xmm0, qword [rel offset_y]
    movsd [rel y_matrix + rcx * 8], xmm0

    jmp .end_if

.end_if:
    inc qword [rel row_count]

    jmp .read_loop

.done_read:
    lea rdi, [rel name_part_1]
    call name_to_index
    mov r12, rax

    lea rdi, [rel name_part_2]
    call name_to_index
    mov r13, rax

    ; get both x solutions

    lea rdi, [rel x_matrix]
    call rref

    lea rdi, [rel x_matrix]
    mov rsi, r12
    call solve

    cmp rax, 1
    je .found_solution_1_x

    ; no solution p1 x
    lea rdi, [rel format_part_1_no_solution]
    xor eax, eax
    call printf

    jmp .cleanup

.found_solution_1_x:
    movsd xmm0, [rel solved_value]
    movsd [rel part_1_x], xmm0


    lea rdi, [rel x_matrix]
    mov rsi, r13
    call solve

    cmp rax, 1
    je .found_solution_2_x

    ; no solution p2 x
    lea rdi, [rel format_part_2_no_solution]
    xor eax, eax
    call printf

    jmp .cleanup

.found_solution_2_x:
    movsd xmm0, [rel solved_value]
    movsd [rel part_2_x], xmm0

    ; get both y solutions

    lea rdi, [rel y_matrix]
    call rref

    lea rdi, [rel y_matrix]
    mov rsi, r12
    call solve

    cmp rax, 1
    je .found_solution_1_y

    ; no solution p1 y
    lea rdi, [rel format_part_1_no_solution]
    xor eax, eax
    call printf

    jmp .cleanup

.found_solution_1_y:
    movsd xmm0, [rel solved_value]
    movsd [rel part_1_y], xmm0


    lea rdi, [rel y_matrix]
    mov rsi, r13
    call solve

    cmp rax, 1
    je .found_solution_2_y

    ; no solution p2 y
    lea rdi, [rel format_part_2_no_solution]
    xor eax, eax
    call printf

    jmp .cleanup

.found_solution_2_y:
    movsd xmm0, [rel solved_value]
    movsd [rel part_2_y], xmm0


    lea rdi, [rel format_part_1]
    movsd xmm0, [rel part_1_x]
    movsd xmm1, [rel part_1_y]
    mov eax, 2
    call printf
    
    lea rdi, [rel format_part_2]
    movsd xmm0, [rel part_2_x]
    movsd xmm1, [rel part_2_y]
    mov eax, 2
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
; rax: index
name_to_index:
    mov rdi, qword [rdi]
    mov rax, 0 ; i

.loop_names:
    cmp rdi, qword [rel names + rax * 8]
    je .return

    inc rax
    cmp rax, qword [rel name_count]
    jl .loop_names

    mov rax, qword [rel name_count]
    mov qword [rel names + rax * 8], rdi

    inc qword [rel name_count]

.return:
    ret

; rdi: matrix*
rref:
    mov rax, 0x7FFFFFFFFFFFFFFF
    movq xmm10, rax

    mov r8, 0

.for_row_reset:
    mov qword [rel row_used + r8 * 8], 0

    inc r8
    cmp r8, qword [rel row_count]
    jl .for_row_reset

    mov r8, 0 ; col

.for_main_col:
    mov qword [rel pivot_row + r8 * 8], -1

    mov rsi, -1 ; highest row
    movsd xmm11, [rel epsilon] ; highest value
    mov r9, 0 ; row

.for_row_highest:
    cmp qword [rel row_used + r9 * 8], 0
    jne .continue_for_row_highest

    mov rax, r9
    imul rax, WIDTH
    add rax, r8
    movsd xmm0, [rdi + rax * 8]
    andpd xmm0, xmm10
    
    ucomisd xmm0, xmm11
    jbe .continue_for_row_highest

    movsd xmm11, xmm0
    mov rsi, r9

.continue_for_row_highest:
    inc r9
    cmp r9, qword [rel row_count]
    jl .for_row_highest

    cmp rsi, -1
    je .continue_for_main_col

    mov qword [rel row_used + rsi * 8], 1
    mov qword [rel pivot_row + r8 * 8], rsi
    mov rdx, rsi ; pivot base
    imul rdx, WIDTH

    mov rax, rdx
    add rax, r8


    movsd xmm11, [rdi + rax * 8] ; pivot
    mov r9, 0 ; col

.for_col_pivot_set:
    mov rax, rdx
    add rax, r9

    movsd xmm0, [rdi + rax * 8]
    divsd xmm0, xmm11

    movsd [rdi + rax * 8], xmm0

    inc r9
    cmp r9, WIDTH
    jl .for_col_pivot_set


    mov r9, 0 ; row

.for_row_elimate_column:
    cmp r9, rsi
    je .continue_for_row_elimate_column

    mov rax, r9
    imul rax, WIDTH
    add rax, r8

    movsd xmm11, [rdi + rax * 8] ; factor

    movsd xmm12, xmm11
    andpd xmm12, xmm10
    ucomisd xmm12, [rel epsilon]
    jbe .continue_for_row_elimate_column


    mov r10, 0 ; col

.for_col_inner:
    mov rax, rdx
    add rax, r10
    movsd xmm12, [rdi + rax * 8]
    
    mov rax, r9
    imul rax, WIDTH
    add rax, r10
    movsd xmm13, [rdi + rax * 8]

    mulsd xmm12, xmm11
    subsd xmm13, xmm12

    movsd [rdi + rax * 8], xmm13

    inc r10
    cmp r10, WIDTH
    jl .for_col_inner

.continue_for_row_elimate_column:
    inc r9
    cmp r9, [rel row_count]
    jl .for_row_elimate_column

    
.continue_for_main_col:
    inc r8
    cmp r8, qword [rel name_count]
    jl .for_main_col

    ret

; rdi: matrix*
; rsi: value
; rax: 1 if determined, 0 if not
; [solved_value]: put solution
solve:
    mov rax, 0x7FFFFFFFFFFFFFFF
    movq xmm10, rax

    mov rdx, [rel pivot_row + rsi * 8] ; row
    cmp rdx, -1
    je .return_0

    imul rdx, WIDTH ; row base

    mov r8, 0 ; col

.for_col:
    cmp r8, rsi
    je .continue_for_col

    mov rax, r8
    add rax, rdx
    movsd xmm0, [rdi + rax * 8]
    andpd xmm0, xmm10
    ucomisd xmm0, [rel epsilon]
    jbe .continue_for_col

    jmp .return_0

.continue_for_col:
    inc r8
    cmp r8, [rel name_count]
    jl .for_col

    mov rax, rdx
    add rax, MAX_NAMES

    movsd xmm0, [rdi + rax * 8]
    movsd [rel solved_value], xmm0

    mov rax, 1
    ret

.return_0:
    xor rax, rax
    ret