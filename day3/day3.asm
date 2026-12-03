extern fopen
extern fgets
extern printf
extern strlen
extern fclose

section .note.GNU-stack noalloc noexec nowrite progbits

section .data
    filename db "./day3/input.txt", 0
    format_input db "%s", 10, 0
    format_number db "%d", 10, 0
    format_part_1 db "Part 1: %d", 10, 0
    format_part_2 db "Part 2: %d", 10, 0
    mode db "r", 0

%define GRID_SIZE 141

section .bss
    input_buffer resb 256
    tree_grid resb GRID_SIZE * GRID_SIZE
    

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
    
    lea r12, [rel tree_grid]
    
    mov r13, 0 ; line index
.read_loop:
    lea rdi, [rel input_buffer]
    mov rsi, 256
    mov rdx, rbx
    call fgets

    test rax, rax
    jz .done_read

    lea rdi, [rel input_buffer]
    mov r8, 0 ; i
    lea r9, [rel tree_grid]

.character_loop:
    mov r10b, byte [rdi + r8]
    lea rax, [r9 + r8]
    mov byte [rax + r13], 0

    cmp r10b, '#'
    jne .tree_pass
    mov byte [rax + r13], 1

.tree_pass:
    inc r8
    cmp r8, GRID_SIZE
    jl .character_loop

    ; lea rdi, [rel format_input]
    ; lea rsi, [rel input_buffer]
    ; xor eax, eax
    ; call printf

    add r13, GRID_SIZE

    jmp .read_loop

.done_read:
    mov r13, 0 ; part 1
    mov r14, 0 ; part 2

    mov r8, 0 ; offset x

.for_x:
    mov r9, 0 ; offset y

.for_y:
; loop x y

    mov rdi, r8
    mov rsi, r9
    call get_tree

    cmp rax, 0
    je .continue_y

    mov r10, r8
    inc r10 ; needs to be x + 1 because otherwise you double count straight squares

    cmp r10, GRID_SIZE
    jge .continue_y

.for_x_square:
    mov r11, r9

.for_y_square:
    mov rdi, r10
    mov rsi, r11
    call get_tree
    
    cmp rax, 0
    je .continue_y_square

    mov rcx, r10
    sub rcx, r8 ; dx

    mov rdx, r11
    sub rdx, r9 ; dy

    sub rdi, rdx
    add rsi, rcx
    call get_tree

    cmp rax, 0
    je .continue_y_square

    sub rdi, rcx
    sub rsi, rdx
    call get_tree

    cmp rax, 0
    je .continue_y_square

    ; square found
    inc r14

    ; perfect square
    cmp rdx, 0
    jne .continue_y_square

    inc r13

    
.continue_y_square:
    inc r11
    cmp r11, GRID_SIZE
    jl .for_y_square

.continue_x_square:
    inc r10
    cmp r10, GRID_SIZE
    jl .for_x_square
    
; loop end x y
.continue_y:
    inc r9
    cmp r9, GRID_SIZE
    jl .for_y

.continue_x:
    inc r8
    cmp r8, GRID_SIZE
    jl .for_x

    lea rdi, [rel format_part_1]
    mov rsi, r13
    xor eax, eax
    call printf

    lea rdi, [rel format_part_2]
    mov rsi, r14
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

; rdi: x
; rsi: y
get_tree:
    cmp rdi, GRID_SIZE
    jge .out_of_bounds

    cmp rdi, 0
    jl .out_of_bounds
    
    cmp rsi, GRID_SIZE
    jge .out_of_bounds
    
    cmp rsi, 0
    jl .out_of_bounds

    xor rax, rax

    imul rax, rsi, GRID_SIZE
    add rax, rdi

    movzx eax, byte [r12 + rax]

    ret

.out_of_bounds:
    xor rax, rax
    
    ret