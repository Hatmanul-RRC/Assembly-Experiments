; Interpret as 32 bits code
[bits 32]

%include "../include/io.mac"

section .text
; int check_parantheses(char *str)
global check_parantheses
check_parantheses:
    push ebp
    mov ebp, esp

    ; sa-nceapa concursul
    mov eax, [ebp + 8]
    ; initializam ecx cu 0 - iterator
    mov ecx, 0
    ; initializam valoarea de return (presupunem ca nu avem nici o problema cu parantezele)
    mov edi, 0

loop_paranthesis:
    movzx edx, byte [eax + ecx]
    inc ecx
    ;
    cmp dl, 0
    je end
    ;
    cmp dl, '('
    je add_paranthesis
    ;
    cmp dl, '['
    je add_paranthesis
    ;
    cmp dl, '{'
    je add_paranthesis
    ;
    cmp dl, ')'
    je verify_first
    ;
    cmp dl, ']'
    je verify_second
    ; 
    pop edx
    cmp dl, '{'
    je loop_paranthesis
    ; schimbam valoarea de return (am gasit o problema cu parantezele)
    mov edi, 1
    jmp end

add_paranthesis:
    push edx
    jmp loop_paranthesis

verify_first:
    pop edx
    cmp dl, '('
    je loop_paranthesis
    ; schimbam valoarea de return (am gasit o problema cu parantezele)
    mov edi, 1
    jmp end

verify_second:
    pop edx
    cmp dl, '['
    je loop_paranthesis
    ; schimbam valoarea de return (am gasit o problema cu parantezele)
    mov edi, 1
    jmp end

end:
    mov eax, edi
    leave
    ret
