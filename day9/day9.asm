extern fopen
extern fgets
extern printf
extern strlen
extern fclose
extern putc

section .note.GNU-stack noalloc noexec nowrite progbits

section .data
    filename db "./day9/input.txt", 0
    format_string db "%s", 10, 0
    format_number db "%d", 10, 0
    format_character db "%c", 0
    format_part_1 db "Part 1: %lld", 10, 0
    format_part_2 db "Part 2: %lld", 10, 0
    mode db "r", 0

; %define GRID_SIZE 140
; %define GRID_SIZE 10
%define GRID_SIZE 6

%define up_mask 0b0001
%define right_mask 0b0010
%define down_mask 0b0100
%define left_mask 0b1000

%define obstruction 0b0000
%define damaged_shape 0b1111
%define shape_L 0b0011
%define shape_F 0b0110
%define shape_7 0b1100
%define shape_J 0b1001
%define shape_horizontal 0b1010
%define shape_vertical 0b0101

%define value_vertical 2
%define value_horizontal 3
%define value_F 5
%define value_7 7
%define value_L 11
%define value_J 13

section .bss
    input_buffer resb 256
    grid resb GRID_SIZE * GRID_SIZE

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

    mov r12, 0

.read_loop:

    lea rdi, [rel input_buffer]
    mov rsi, 256
    mov rdx, rbx
    call fgets

    ; last line
    test rax, rax
    jz .done_read

    mov r8, 0


.read_character_loop:
    movzx r9, byte [rel input_buffer + r8]

    mov rax, r12
    imul rax, GRID_SIZE
    add rax, r8

    cmp r9, '.'
    je .case_period
    cmp r9, '#'
    je .case_hash
    cmp r9, 'L'
    je .case_L
    cmp r9, 'F'
    je .case_F
    cmp r9, '7'
    je .case_7
    cmp r9, 'J'
    je .case_J
    cmp r9, '-'
    je .case_horizontal
    cmp r9, '|'
    je .case_vertical
    
.case_period:
    mov byte [rel grid + rax], damaged_shape
    jmp .end_switch
    
.case_hash:
    mov byte [rel grid + rax], obstruction
    jmp .end_switch

.case_L:
    mov byte [rel grid + rax], shape_L
    jmp .end_switch
    
.case_F:
    mov byte [rel grid + rax], shape_F
    jmp .end_switch
    
.case_7:
    mov byte [rel grid + rax], shape_7
    jmp .end_switch
    
.case_J:
    mov byte [rel grid + rax], shape_J
    jmp .end_switch

.case_horizontal:
    mov byte [rel grid + rax], shape_horizontal
    jmp .end_switch

.case_vertical:
    mov byte [rel grid + rax], shape_vertical
    jmp .end_switch

.end_switch:
    inc r8
    cmp r8, GRID_SIZE
    jl .read_character_loop


    inc r12
    jmp .read_loop

.done_read:

.while_grid:
    call deduce_shapes

    cmp rax, 0
    jne .while_grid
    
    ; call print_grid

    call count_score

    lea rdi, [rel format_part_1]
    mov rsi, rax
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


; rax: bool if board changed
deduce_shapes:
    xor rax, rax

    mov r8, 0 ; i

.for_row:
    mov r9, 0 ; j

.for_col:
    push rax
    
    mov rdi, r9
    mov rsi, r8
    call get_from_grid

    cmp rax, damaged_shape
    jne .continue_col

    mov r10, 0b0000 ; available
    mov r11, 0b0000 ; forced

    ; up
    mov rdi, r9
    mov rsi, r8
    sub rsi, 1
    call get_from_grid

    mov rcx, rax
    and rcx, down_mask
    cmp rcx, 0
    je .skip_up

    or r10, up_mask

    cmp rax, damaged_shape
    je .skip_up
    
    or r11, up_mask

.skip_up:
    ; down
    mov rdi, r9
    mov rsi, r8
    add rsi, 1
    call get_from_grid

    mov rcx, rax
    and rcx, up_mask
    cmp rcx, 0
    je .skip_down

    or r10, down_mask

    cmp rax, damaged_shape
    je .skip_down
    
    or r11, down_mask

.skip_down:
    ; right
    mov rdi, r9
    add rdi, 1
    mov rsi, r8
    call get_from_grid

    mov rcx, rax
    and rcx, left_mask
    cmp rcx, 0
    je .skip_right

    or r10, right_mask

    cmp rax, damaged_shape
    je .skip_right
    
    or r11, right_mask

.skip_right:
    ; left
    mov rdi, r9
    sub rdi, 1
    mov rsi, r8
    call get_from_grid

    mov rcx, rax
    and rcx, right_mask
    cmp rcx, 0
    je .skip_left

    or r10, left_mask

    cmp rax, damaged_shape
    je .skip_left
    
    or r11, left_mask

.skip_left:
    cmp r10, shape_L
    je .deduction_available
    cmp r10, shape_F
    je .deduction_available
    cmp r10, shape_7
    je .deduction_available
    cmp r10, shape_J
    je .deduction_available
    cmp r10, shape_horizontal
    je .deduction_available
    cmp r10, shape_vertical
    je .deduction_available

    cmp r11, shape_L
    je .deduction_forced
    cmp r11, shape_F
    je .deduction_forced
    cmp r11, shape_7
    je .deduction_forced
    cmp r11, shape_J
    je .deduction_forced
    cmp r11, shape_horizontal
    je .deduction_forced
    cmp r11, shape_vertical
    je .deduction_forced

    jmp .continue_col

.deduction_available:
    mov rax, r8
    imul rax, GRID_SIZE
    add rax, r9

    mov byte [rel grid + rax], r10b

    pop rax
    mov rax, 1

    push rax
    jmp .continue_col

.deduction_forced:
    mov rax, r8
    imul rax, GRID_SIZE
    add rax, r9

    mov byte [rel grid + rax], r11b

    pop rax
    mov rax, 1

    push rax

.continue_col:
    pop rax

    inc r9
    cmp r9, GRID_SIZE
    jl .for_col

    inc r8
    cmp r8, GRID_SIZE
    jl .for_row

    ret 

; rdi: x
; rsi: y
; rax: value
get_from_grid:
    xor rax, rax

    cmp rdi, 0
    jl .out_of_bounds
    cmp rdi, GRID_SIZE
    jge .out_of_bounds

    cmp rsi, 0
    jl .out_of_bounds
    cmp rsi, GRID_SIZE
    jge .out_of_bounds

    mov rax, rsi
    imul rax, GRID_SIZE
    add rax, rdi
    
    movzx rax, byte [rel grid + rax]
    ret

.out_of_bounds:
    mov rax, obstruction ; out of bounds
    ret


; rdi: shape
; rax: score
get_score_base:
    cmp rdi, shape_L
    je .case_L
    cmp rdi, shape_F
    je .case_F
    cmp rdi, shape_7
    je .case_7
    cmp rdi, shape_J
    je .case_J
    cmp rdi, shape_horizontal
    je .case_horizontal
    cmp rdi, shape_vertical
    je .case_vertical

    xor rax, rax
    ret

.case_L:
    mov rax, value_L
    ret

.case_F:
    mov rax, value_F
    ret

.case_7:
    mov rax, value_7
    ret
    
.case_J:
    mov rax, value_J
    ret
    
.case_horizontal:
    mov rax, value_horizontal
    ret

.case_vertical:
    mov rax, value_vertical
    ret

; rax: score
count_score:
    xor rax, rax

    mov rsi, 0 ; i

.for_row:
    mov rdi, 0 ; j

.for_col:
    push rax
    push rdi
    push rsi

    call get_from_grid

    mov rdi, rax
    call get_score_base

    pop rsi
    pop rdi

    mov rcx, rdi
    imul rcx, 1000
    add rcx, rsi
    add rcx, 1
    imul rcx, rax

    pop rax

    add rax, rcx

    inc rdi
    cmp rdi, GRID_SIZE
    jl .for_col

    inc rsi
    cmp rsi, GRID_SIZE
    jl .for_row

    ret


print_grid:
    push rsi
    mov rsi, 0 ; i

.for_row:
    mov rdi, 0 ; j

.for_col:
    call get_from_grid

    cmp rax, obstruction
    je .case_hash
    cmp rax, shape_L
    je .case_L
    cmp rax, shape_F
    je .case_F
    cmp rax, shape_7
    je .case_7
    cmp rax, shape_J
    je .case_J
    cmp rax, shape_horizontal
    je .case_horizontal
    cmp rax, shape_vertical
    je .case_vertical

.case_period:
    mov rax, '.'
    jmp .end_switch
    
.case_hash:
    mov rax, '#'
    jmp .end_switch

.case_L:
    mov rax, 'L'
    jmp .end_switch
    
.case_F:
    mov rax, 'F'
    jmp .end_switch
    
.case_7:
    mov rax, '7'
    jmp .end_switch
    
.case_J:
    mov rax, 'J'
    jmp .end_switch

.case_horizontal:
    mov rax, '-'
    jmp .end_switch

.case_vertical:
    mov rax, '|'
    jmp .end_switch

.end_switch:

    push rdi
    push rsi

    lea rdi, [rel format_character]
    mov rsi, rax
    xor rax, rax
    call printf

    pop rsi
    pop rdi

    inc rdi
    cmp rdi, GRID_SIZE
    jl .for_col

    push rdi
    push rsi
    
    lea rdi, [rel format_character]
    mov rsi, 10
    xor rax, rax
    call printf
    
    pop rsi
    pop rdi

    inc rsi
    cmp rsi, GRID_SIZE
    jl .for_row

    pop rsi
    ret