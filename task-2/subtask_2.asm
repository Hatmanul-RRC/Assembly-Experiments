; subtask 2 - bsearch

section .text
    global binary_search
    ;; no extern functions allowed

binary_search:
    ;; create the new stack frame
    enter 0, 0

    ;; save the preserved registers
    push ebx

    ;; recursive bsearch implementation goes here
    ; start
    mov eax, dword [ebp + 8] 
    ; end 
    mov ebx, dword [ebp + 12]    
    ; end < start
    cmp ebx, eax                 
    jge first_condition_search
    ; returnam -1
    mov eax, 0xFFFFFFFF          
    pop ebx         
    leave
    ret

first_condition_search:
    ; (start + end)
    add eax, ebx                
    ; (start + end)/2
    shr eax, 1                  
    ; needle == buff[middle]
    cmp edx, dword [ecx + 4 * eax]  
    jne second_condition_search
    pop ebx
    leave
    ret

second_condition_search:
    ; needle < buff[middle]
    cmp edx, dword [ecx + 4 * eax]   
    jg end 
    ; middle - 1
    dec eax                      
    ; punem noul end in stiva
    push eax                     
    ; start
    mov eax, dword [ebp + 8]     
    ; punem noul start in stiva
    push eax                     
    call binary_search
    ; eliberam stiva
    add esp, 8
    pop ebx
    leave
    ret

end:
    ; middle + 1
    inc eax                      
    ; punem noul end in stiva
    push ebx                     
    ; punem noul start in stiva
    push eax                     
    call binary_search
    ; eliberam stiva (pop de 2 ori)
    add esp, 8

    ;; restore the preserved registers
    pop ebx

    leave
    ret
