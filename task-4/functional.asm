; Interpret as 64 bits code
[bits 64]

; nu uitati sa scrieti in feedback ca voiati
; assembly pe 64 de biti

section .text
global map
global reduce
map:
    ; look at these fancy registers
    push rbp
    mov rbp, rsp

    ; sa-nceapa turneu'
    ;  destination_array RDI
    ;  source_array      RSI
    ;  array_size        RDX
    ;  *f                RCX
    ; RBX - iterator
    mov rbx, 0
    ; salvam in r8 adresa lui destination_array
    mov r8, rdi          

map_loop:
    ; iter < array_size
    cmp rbx, rdx                    
    je end_map
    ; punem ca prim parametru src[i]
    mov rdi, qword [rsi + 8 * rbx]  
    ; rax = f(src[i])
    call rcx                        
    ; dst[i] = rax
    mov qword [r8 + 8 * rbx], rax   
    ; incrementam iteratorul
    inc rbx                         
    jmp map_loop

end_map:
    mov rdi, r8

    leave
    ret


; int reduce(int *dst, int *src, int n, int acc_init, int(*f)(int, int));
; int f(int acc, int curr_elem);
reduce:
    ; look at these fancy registers
    push rbp
    mov rbp, rsp

    ; sa-nceapa festivalu'
    ;  dst        RDI
    ;  src        RSI
    ;  n          RDX
    ;  acc_int    RCX (sau acc)
    ;  *f         R8
    ; salvam in R9 adresa lui dst
    mov r9, rdi          
    ; salvam in R10 adresa lui src
    mov r10, rsi         
    ; RBX - iterator
    mov r11, 0           
    ; R12 - n
    mov r12, rdx    
    ; salvam vechiul acc_int     
    push rcx

reduce_loop:
    ; iter < n
    cmp r11, r12                    
    je end_reduce
    ; punem ca prim parametru acc
    mov rdi, rcx                    
    ; punem ca al 2-lea parametru src[i]
    mov rsi, qword [r10 + 8 * r11]  
    call r8
    ; punem in R11 noul acc
    mov rcx, rax                    
    ; incrementam iteratorul
    inc r11                         
    jmp reduce_loop

end_reduce:
    ;; Resetam registri principali
    mov rdi, r9
    mov rsi, r10
    mov rdx, r12
    mov rax, rcx
    pop rcx

    leave
    ret

