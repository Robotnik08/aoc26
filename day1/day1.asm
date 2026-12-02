extern fopen
extern fgets
extern printf
extern atoll
extern fclose

section .note.GNU-stack noalloc noexec nowrite progbits

section .data
    filename db "./day1/input.txt", 0
    format db "Value: %lld, Amount after increment: %lld", 10, 0
    format_sorted db "Most common value: %lld, amount: %lld", 10, 0
    format_result_1 db "Result 1: %lld", 10, 0
    format_result_2 db "Result 2: %lld", 10, 0
    mode db "r", 0

section .bss
    input_buffer resb 256
    amount_buffer resb 1000*8
    sorted_ids_buffer resb 1000*8
    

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

    ; rbx is FILE*
    push rbx
    mov rbx, rax
    sub rsp, 8

.read_loop:
    ; fgets
    lea rdi, [rel input_buffer]
    mov rsi, 256
    mov rdx, rbx
    call fgets

    ; last line
    test rax, rax
    jz .done_read

    lea rdi, [rel input_buffer]
    call atoll

    ; increment count
    lea r8, [rel amount_buffer]
    add qword [r8 + rax * 8], 1

    ; lea rdi, [rel format]
    ; mov rsi, rax
    ; lea rdx, [rel amount_buffer]
    ; mov rdx, [rdx + rax * 8]
    ; xor eax, eax
    ; call printf

    jmp .read_loop

.done_read:
    lea r12, [rel sorted_ids_buffer]
    lea r13, [rel amount_buffer]

    mov r14, 0 ; amount of zeros
    ; initialise ids
    mov r8, 0 ; i
.init_sorted:
    mov qword [r12 + r8 * 8], r8

    mov rax, [r13 + r8 * 8]
    cmp rax, 0
    jne .end_init_sort
    add r14, 1
.end_init_sort:
    add r8, 1
    cmp r8, 1000
    jne .init_sorted

.unsorted:
    mov r8, 0 ; flag for if swap occured
    mov r9, 0 ; i
.sort:
    mov r10, [r12 + r9 * 8]
    add r9, 1
    mov r11, [r12 + r9 * 8]

    mov rax, [r13 + r10 * 8]
    mov rdx, [r13 + r11 * 8]

    cmp rax, rdx

    jge .end_sort
    mov r8, 1
    mov qword [r12 + (r9 - 1) * 8], r11
    mov qword [r12 + r9 * 8], r10

.end_sort:
    cmp r9, 999
    jne .sort
    
    cmp r8, 0
    jne .unsorted
    
    ; lea rdi, [rel format_sorted]
    ; mov rsi, [r12]
    ; mov rdx, [r13 + rsi * 8]
    ; xor eax, eax
    ; call printf

    mov r8, [r12]
    imul r8, [r12 + 1 * 8]
    imul r8, [r12 + 2 * 8]

    lea rdi, [rel format_result_1]
    mov rsi, r8
    xor eax, eax
    call printf

    mov rax, 999
    sub rax, r14
    mov r8, [r12 + rax * 8]
    sub rax, 1
    imul r8, [r12 + rax * 8]
    sub rax, 1
    imul r8, [r12 + rax * 8]

    lea rdi, [rel format_result_2]
    mov rsi, r8
    xor eax, eax
    call printf

.cleanup:
    ; close file
    mov rdi, rbx
    call fclose

    pop rbx
    xor eax, eax
    jmp .return

.error:
    mov eax, 1

.return:
    mov rsp, rbp
    pop rbp
    ret
