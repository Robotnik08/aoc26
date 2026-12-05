extern fopen
extern fgets
extern printf
extern strlen
extern fclose
extern sprintf
extern atoll

section .note.GNU-stack noalloc noexec nowrite progbits

section .data
    filename db "./day5/input.txt", 0
    format_string db "%s", 10, 0
    format_number db "%d", 10, 0
    format_octal db "%o", 0
    format_decimal db "%d", 0
    format_part_1 db "Part 1: %d", 10, 0
    format_part_2 db "Part 2: %d", 10, 0
    mode db "r", 0

; offsets for button structure
%define button_type 0
%define button_value_a 1
%define button_value_b 2
%define button_size 3

; types of buttons
%define none 0
%define append 1
%define remove 2
%define multiply 3
%define divide 4
%define octal 5
%define convert 6


%define MAX_NUMBER 10000

section .bss
    input_buffer resb 256
    buttons resb button_size * 128
    number_buffer resb 64
    amount_pushed resb MAX_NUMBER
    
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

    lea rdi, [rel input_buffer]
    mov rsi, 256
    mov rdx, rbx
    call fgets

    lea rdi, [rel input_buffer]
    call strlen

    lea r12, [rel input_buffer]
    lea r13, [rel buttons]
    mov r14, rax
    mov r15, 0

.done_read:
    mov r9, r13
    mov byte [r9 + button_type], none
    add r9, button_size

    inc r15

    ; parse buttons
    mov r8, 1 ; skip first [
    ; * multiply
    ; / divide
    ; o octal
    ; b remove
    ; .- convert
    ; else append

.parse_instruction_loop:
    movzx rcx, byte [r12 + r8]
    
    cmp rcx, '*'
    je .case_multiply
    cmp rcx, '/'
    je .case_divide
    cmp rcx, 'o'
    je .case_octal
    cmp rcx, 'b'
    je .case_remove
    cmp byte [r12 + r8 + 1], '-'
    je .case_convert
    jmp .case_append

.case_multiply:
    movzx rcx, byte [r12 + r8 + 1]
    sub rcx, '0'

    mov byte [r9 + button_type], multiply
    mov byte [r9 + button_value_a], cl

    add r8, 5
    inc r15

    jmp .switch_end

.case_divide:
    movzx rcx, byte [r12 + r8 + 1]
    sub rcx, '0'

    mov byte [r9 + button_type], divide
    mov byte [r9 + button_value_a], cl
    
    add r8, 5
    inc r15

    jmp .switch_end

.case_octal:
    mov byte [r9 + button_type], octal
    
    add r8, 6
    inc r15

    jmp .switch_end

.case_remove:
    mov byte [r9 + button_type], remove
    
    add r8, 7
    inc r15

    jmp .switch_end

.case_convert:
    movzx rcx, byte [r12 + r8]
    sub rcx, '0'

    mov byte [r9 + button_type], convert
    mov byte [r9 + button_value_a], cl

    movzx rcx, byte [r12 + r8 + 3]
    sub rcx, '0' ; from character to number
    
    mov byte [r9 + button_value_b], cl
    
    add r8, 7
    inc r15

    jmp .switch_end

.case_append:
    sub rcx, '0'
    
    mov byte [r9 + button_type], append
    mov byte [r9 + button_value_a], cl

    add r8, 4
    inc r15

    jmp .switch_end

.switch_end:
    add r9, button_size

    cmp r8, r14
    jl .parse_instruction_loop

    ; lea rdi, [rel format_number]
    ; movzx rsi, r15
    ; xor eax, eax
    ; call printf

    ; mov rdi, 0
    ; mov rsi, r13
    ; add rsi, button_size * 3
    ; call push_button

    ; lea rdi, [rel format_number]
    ; mov rsi, rax
    ; xor eax, eax
    ; call printf

; part 1
    lea rdi, [rel amount_pushed]
    mov rcx, MAX_NUMBER
    xor al, al
    rep stosb

    mov rdi, 0
    mov rsi, 3
    call push_all_buttons

    mov r8, 0 ; i
    mov r9, 0 ; p1
    lea r10, [rel amount_pushed]
.for_each_amount_1:
    cmp byte [r10 + r8], 0
    je .no_hit_1

    add r9, r8

.no_hit_1:
    inc r8
    cmp r8, MAX_NUMBER
    jl .for_each_amount_1

    lea rdi, [rel format_part_1]
    mov rsi, r9
    xor eax, eax
    call printf

; part 2
    lea rdi, [rel amount_pushed]
    mov rcx, MAX_NUMBER
    xor al, al
    rep stosb

    mov rdi, 0
    mov rsi, 128 ; 128 seems enough
    call push_all_buttons

    mov r8, 0 ; i
    mov r9, 0 ; p1
    lea r10, [rel amount_pushed]
.for_each_amount_2:
    cmp byte [r10 + r8], 0
    je .no_hit_2

    add r9, r8

.no_hit_2:
    inc r8
    cmp r8, MAX_NUMBER
    jl .for_each_amount_2

    
    lea rdi, [rel format_part_2]
    mov rsi, r9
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

; rdi: number
; rsi: button*
push_button:
    sub rsp, 8
    
    xor rax, rax

    movzx rcx, byte [rsi + button_type]
    
    cmp rcx, multiply
    je .case_multiply
    cmp rcx, divide
    je .case_divide
    cmp rcx, octal
    je .case_octal
    cmp rcx, remove
    je .case_remove
    cmp rcx, convert
    je .case_convert
    cmp rcx, append
    je .case_append
    cmp rcx, none
    je .case_none

.case_multiply:
    mov rax, rdi
    movzx rcx, byte [rsi + button_value_a]
    imul rax, rcx

    jmp .switch_end

.case_divide:
    mov rax, rdi
    xor rdx, rdx
    movzx rcx, byte [rsi + button_value_a]
    div rcx

    jmp .switch_end

.case_octal:
    mov rdx, rdi
    lea rdi, [rel number_buffer]
    lea rsi, [rel format_octal]
    xor rax, rax
    call sprintf

    lea rdi, [rel number_buffer]
    call atoll

    jmp .switch_end

.case_remove:
    mov rax, rdi
    xor rdx, rdx
    mov rcx, 10
    div rcx

    jmp .switch_end

.case_convert:
    movzx rcx, byte [rsi + button_value_a]
    push rcx
    movzx rcx, byte [rsi + button_value_b]
    push rcx

    mov rdx, rdi
    lea rdi, [rel number_buffer]
    lea rsi, [rel format_decimal]
    xor rax, rax
    call sprintf
    
    pop rdi ; b
    pop rsi ; a

    add rsi, '0'
    add rdi, '0'

    mov rcx, 0

.for_character:
    lea rdx, [rel number_buffer]
    movzx rdx, byte [rdx + rcx]

    cmp rsi, rdx
    jne .dont_replace

    lea rdx, [rel number_buffer]
    mov byte [rdx + rcx], dil

.dont_replace:
    inc rcx
    cmp rcx, rax
    jl .for_character

    lea rdi, [rel number_buffer]
    call atoll

    jmp .switch_end

.case_append:
    mov rax, rdi
    mov rcx, 10
    imul rax, rcx

    movzx rcx, byte [rsi + button_value_a]
    add rax, rcx
    
    jmp .switch_end
    
.case_none:
    mov rax, rdi

    jmp .switch_end

.switch_end:
    ; lea rdi, [rel format_number]
    ; mov rsi, rax
    ; xor eax, eax
    ; call printf

    add rsp, 8
    ret

; rdi: number
; rsi: depth
; r15: amount of buttons
push_all_buttons:
    inc rsi ; fix depth missalligment

    cmp rdi, MAX_NUMBER
    jge .cancel_search

    lea rcx, [rel amount_pushed]
    cmp byte [rcx + rdi], sil
    jae .cancel_search
    mov byte [rcx + rdi], sil

    mov r8, 0

.for_each_button:
    push r8
    push rdi
    push rsi

    lea rsi, [rel buttons]
    imul r8, button_size
    add rsi, r8
    call push_button

    pop rsi ; restore depth
    cmp rsi, 1
    push rsi
    jle .continue

    mov rdi, rax
    sub rsi, 2

    call push_all_buttons

.continue:
    pop rsi
    pop rdi
    pop r8

    inc r8
    cmp r8, r15
    jl .for_each_button

.cancel_search:
    ret