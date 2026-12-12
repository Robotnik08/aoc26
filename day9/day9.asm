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

    x_dir dq 0, 1, 0, 0-1
    y_dir dq -1, 0, 1, 0

    head_x dq 0
    head_y dq 0
    start_x dq 0
    start_y dq 0

    seen_stamp dq 0

%define GRID_SIZE 140
; %define GRID_SIZE 10
; %define GRID_SIZE 6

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
    visited resb GRID_SIZE * GRID_SIZE
    queue_x resb GRID_SIZE * GRID_SIZE
    queue_y resb GRID_SIZE * GRID_SIZE
    direction_stack resb GRID_SIZE * GRID_SIZE
    seen resq GRID_SIZE * GRID_SIZE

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

    call find_loop
    
    ; call print_grid

    call count_score

    lea rdi, [rel format_part_2]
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

    mov rcx, 0 ; dir

.for_dir:
    mov rdi, r9
    add rdi, [rel x_dir + rcx * 8]
    mov rsi, r8
    add rsi, [rel y_dir + rcx * 8]

    call get_from_grid

    mov rdx, rcx
    xor rdx, 2 ; reverse dir

    bt rax, rdx
    jnc .continue_for_dir

    bts r10, rcx

    cmp rax, damaged_shape
    je .continue_for_dir

    bts r11, rcx

.continue_for_dir:
    inc rcx
    cmp rcx, 4
    jl .for_dir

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


; rdi: x
; rsi: y
; rdx: direction
; rax: 0 or 1
can_link:
    push rdi
    push rsi
    push rdx

    call get_from_grid

    bt rax, rdx
    jnc .return_false

    add rdi, [rel x_dir + rdx * 8]
    add rsi, [rel y_dir + rdx * 8]
    call get_from_grid

    xor rdx, 2 ; reverse direction
    bt rax, rdx
    jnc .return_false

    mov rax, 1

    pop rdx
    pop rsi
    pop rdi

    ret

.return_false:
    xor rax, rax
    
    pop rdx
    pop rsi
    pop rdi

    ret


find_loop:
    mov r12, 0 ; total traces
    mov r13, 0 ; depth
    mov r14, 0 ; next direction
    mov r15, 2 ; side it came from

    mov r8, 0 ; x

.for_count_x:
    mov r9, 0 ; y

.for_count_y:
    mov rdi, r8
    mov rsi, r9
    call get_from_grid

    cmp rax, obstruction
    je .continue_for_count_y

    inc r12

.continue_for_count_y:
    inc r9
    cmp r9, GRID_SIZE
    jl .for_count_y

    inc r8
    cmp r8, GRID_SIZE
    jl .for_count_x


    mov byte [rel visited], 1

.walk_loop:
    cmp r14, 4
    jne .next_direction
    
.step_back:
    mov rcx, [rel head_y]
    imul rcx, GRID_SIZE
    add rcx, [rel head_x]
    mov byte [rel visited + rcx], 0

    dec r13
    movzx r14, byte [rel direction_stack + r13]

    dec r14
    mov rcx, [rel x_dir + r14 * 8]
    sub [rel head_x], rcx
    mov rcx, [rel y_dir + r14 * 8]
    sub [rel head_y], rcx
    inc r14

    mov r15, 2

    cmp r13, 0
    je .depth_0

    dec r13

    movzx r15, byte [rel direction_stack + r13]
    sub r15, 1
    xor r15, 2

    inc r13

.depth_0:
    jmp .walk_loop

.next_direction:
    mov r11, r14 ; current direction
    inc r14

    cmp r11, r15
    je .walk_loop

    mov rdi, [rel head_x]
    mov rsi, [rel head_y]
    call get_from_grid

    bt rax, r11
    jnc .walk_loop


    mov rdi, [rel head_x]
    add rdi, [rel x_dir + r11 * 8]
    mov rsi, [rel head_y]
    add rsi, [rel y_dir + r11 * 8]
    call get_from_grid

    mov rcx, r11
    xor rcx, 2
    bt rax, rcx
    jnc .walk_loop

    mov rcx, rsi
    imul rcx, GRID_SIZE
    add rcx, rdi

    cmp byte [rel visited + rcx], 0
    je .not_visited

    cmp rdi, 0 ; x 0
    jne .walk_loop
    cmp rsi, 0 ; y 0
    jne .walk_loop
    cmp r11, 0 ; up
    jne .walk_loop

    mov rcx, r13
    inc rcx
    
    cmp rcx, r12
    jne .walk_loop

    jmp .exit_loop
    
.not_visited:

    mov byte [rel direction_stack + r13], r14b
    inc r13

    mov [rel head_x], rdi
    mov [rel head_y], rsi

    mov rcx, rsi
    imul rcx, GRID_SIZE
    add rcx, rdi

    mov byte [rel visited + rcx], 1

    mov r14, 0

    mov r15, r11
    xor r15, 2

    ; pruning
    sub rdi, [rel x_dir + r11 * 8]
    sub rsi, [rel y_dir + r11 * 8]
    call check_blocked_neighbours

    cmp rax, 1
    je .step_back

    call head_next_to_unconnectable
    cmp rax, 1
    jne .walk_loop

    mov rdi, r12
    sub rdi, r13
    sub rdi, 1
    call rest_connected
    cmp rax, 1
    jne .step_back


    jmp .walk_loop

.exit_loop:
    mov r8, 0 ; x
    mov r9, 0 ; y
    mov r10, 2 ; direction

    mov r11, 0 ; i

.for_depth:
    movzx rcx, byte [rel direction_stack + r11]
    dec rcx

    mov rax, r9
    imul rax, GRID_SIZE
    add rax, r8

    xor rdi, rdi
    bts rdi, r10
    bts rdi, rcx
    mov byte [rel grid + rax], dil

    add r8, [rel x_dir + rcx * 8]
    add r9, [rel y_dir + rcx * 8]
    
    mov r10, rcx
    xor r10, 2

    inc r11
    cmp r11, r13
    jl .for_depth

    mov rax, r9
    imul rax, GRID_SIZE
    add rax, r8

    xor rdi, rdi
    bts rdi, r10
    bts rdi, 0
    mov byte [rel grid + rax], dil

    ret

; rdi: x
; rsi: y
; rax: 0 or 1
check_blocked_neighbours:
    mov r8, 0 ; direction

.for_direction:
    push rdi
    push rsi

    add rdi, [rel x_dir + r8 * 8]
    add rsi, [rel y_dir + r8 * 8]
    
    mov rcx, rsi
    imul rcx, GRID_SIZE
    add rcx, rdi
    cmp byte [rel visited + rcx], 0
    jne .continue_for_direction
 
    call get_from_grid
    cmp rax, obstruction
    je .continue_for_direction

    xor rdx, rdx ; available directions

    mov r9, 0 ; inner direction

.for_inner_direction:
    push rdi
    push rsi

    add rdi, [rel x_dir + r9 * 8]
    add rsi, [rel y_dir + r9 * 8]
    call get_from_grid

    cmp rax, obstruction
    je .continue_for_inner_direction
    
    mov rcx, r9
    xor rcx, 2
    bt rax, rcx
    jnc .continue_for_inner_direction

    mov rcx, rsi
    imul rcx, GRID_SIZE
    add rcx, rdi
    cmp byte [rel visited + rcx], 1
    jne .continue_usable

    cmp rdi, [rel head_x]
    jne .check_start
    cmp rsi, [rel head_y]
    je .continue_usable

.check_start:
    cmp rdi, 0
    jne .continue_for_inner_direction
    cmp rsi, 0
    je .continue_usable

    jmp .continue_for_inner_direction

.continue_usable:
    bts rdx, r9

.continue_for_inner_direction:
    pop rsi
    pop rdi

    inc r9
    cmp r9, 4
    jl .for_inner_direction

    call get_from_grid

    and rdx, rax

    popcnt rax, rdx
    cmp rax, 2
    jge .continue_for_direction

    pop rsi
    pop rdi

    mov rax, 1
    ret

.continue_for_direction:
    pop rsi
    pop rdi

    inc r8
    cmp r8, 4
    jl .for_direction

    xor rax, rax
    ret


head_next_to_unconnectable:
    mov r8, 0 ; direction

.for_direction:
    cmp r8, r15
    je .continue_for_direction

    mov rdi, [rel head_x]
    mov rsi, [rel head_y]
    mov rdx, r8
    call can_link

    cmp rax, 0
    je .return_1

    mov rax, [rel head_y]
    add rax, [rel y_dir + r8 * 8]
    imul rax, GRID_SIZE
    add rax, [rel head_x]
    add rax, [rel x_dir + r8 * 8]

    cmp byte [rel visited + rax], 1
    je .return_1


.continue_for_direction:
    inc r8
    cmp r8, 4
    jl .for_direction

    xor rax, rax
    ret

.return_1:
    mov rax, 1
    ret


; rdi: remaining
; rax: 0 or 1
rest_connected:
    push r12
    push rdi

    cmp rdi, 0
    je .return_1

    mov rcx, 1
    imul rcx, GRID_SIZE
    cmp byte [rel visited + rcx], 1
    je .return_0

    mov rdi, 0
    mov rsi, 0
    mov rdx, 2
    call can_link
    
    cmp rax, 0
    je .return_0

    inc qword [rel seen_stamp]

    mov r8, 0 ; queue head
    mov r9, 0 ; queue tail
    mov r10, [rel head_x] ; x
    mov r11, [rel head_y] ; y

.queue_loop:
    mov r12, 0 ; direction

.for_direction:
    mov rdi, r10
    mov rsi, r11
    mov rdx, r12
    call can_link

    cmp rax, 0
    je .continue_for_direction

    add rdi, [rel x_dir + r12 * 8]
    add rsi, [rel y_dir + r12 * 8]
    mov rdx, rsi
    imul rdx, GRID_SIZE
    add rdx, rdi

    cmp byte [rel visited + rdx], 0
    jne .continue_for_direction
    
    mov rcx, qword [rel seen_stamp]
    cmp qword [rel seen + rdx * 8], rcx
    je .continue_for_direction

    mov qword [rel seen + rdx * 8], rcx
    mov byte [rel queue_x + r9], dil
    mov byte [rel queue_y + r9], sil
    inc r9

.continue_for_direction:
    inc r12
    cmp r12, 4
    jl .for_direction

    cmp r8, r9
    je .exit_loop

    movzx r10, byte [rel queue_x + r8]
    movzx r11, byte [rel queue_y + r8]
    inc r8

    jmp .queue_loop

.exit_loop:
    pop rdi
    push rdi

    cmp r9, rdi
    jne .return_0

    mov rcx, 1
    imul rcx, GRID_SIZE
    mov rcx, qword [rel seen + rcx * 8]
    cmp rcx, qword [rel seen_stamp]
    je .return_1
    jmp .return_0

.return_0:
    xor rax, rax
    jmp .return

.return_1:
    mov rax, 1
    jmp .return

.return:
    pop rdi
    pop r12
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