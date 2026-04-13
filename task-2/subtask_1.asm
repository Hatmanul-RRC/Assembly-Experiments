; subtask 1 - qsort

section .text
    global quick_sort
    ;; no extern functions allowed

quick_sort:
    ;; create the new stack frame
    enter 0, 0

    ;; save the preserved registers
    push ebx
    push esi
    push edi

    ;; recursive qsort implementation goes here
    ; eax = start
    mov eax, dword [ebp + 12]
    ; ecx = end
    mov ecx, dword [ebp + 16]         
    ; Daca start < end -> Incepe algoritmul  
    cmp eax, ecx                    
    ; Daca start >= end -> endProcedure  
    jge end                         

    ;; Initializam pivotul si valorile importante
    ; edi = 1;
    mov edi, 1                   
    ; eax = start  
    mov eax, dword [ebp + 12]    
    ; ebx = start
    mov ebx, eax                   
    ; ebx = start + end
    add ebx, dword [ebp + 16]    
    ; ebx = (start + end) / 2 - ebx este indexul pivotului  
    shr ebx, 1                     
    ; ecx = adresa vectorului
    mov ecx, dword [ebp + 8]       

    ;; Executam interschimbarea
    ; esi = v[pivot]
    mov esi, dword [ecx + 4 * ebx]   
    ; v[start] <-> esi
    xchg dword [ecx + 4 * eax], esi  
    ; v[pivot] = esi
    mov dword [ecx + 4 * ebx], esi   

    ;; Pregatim parametrii pentru loop
    ; ebx = end
    mov ebx, dword [ebp + 16]      
    ; d = 0
    mov edx, 0                     
    ;; i = eax = start, j = ebx = end, ecx = v; edx = 0, edi = 1

quick_sort_loop:
    ;; Comparam valorile din vector
    ; esi = v[j]
    mov esi, dword [ecx + 4 * ebx]        
    ; Daca v[i] > v[j]
    cmp dword [ecx + 4 * eax], esi        
    ; In caz contrar -> end_condition
    jle end_condition            

    ;; Interschimbam valorile din vector
    ; esi = v[j]
    mov esi, dword [ecx + 4 * ebx]   
    ; v[i] <-> esi
    xchg dword [ecx + 4 * eax], esi  
    ; v[j] = esi
    mov dword [ecx + 4 * ebx], esi 

    ;; Modificam d-ul  (d <- 1 - d)
    ; edi = 1 - d
    sub edi, edx 
    ; edx = 1 - d sau d = 1 - d
    mov edx, edi 
    ; resetam edi
    mov edi, 1   

end_condition:
    ;; Modificam valorile lui i si j
    ; i += d
    add eax, edx
    ; j -= 1 - d sau j <- j - (1 - d) = j + d - 1 
    ; j <- j + d
    add ebx, edx            
    ; j <- j + d - 1
    dec ebx                 

    ;; Conditia de loop
    ; Daca i < j
    cmp eax, ebx            
    ; In caz pozitiv, executam loop-ul
    jl quick_sort_loop      

    ; quick_sort(v, st, i - 1)
    ; Salvam variabilele
    pusha                       
    ; Cazul in care i = 0; Daca scadem pur si simplu, va face overflow
    cmp eax, 0                  
    je verify_eax
    ; i <- i - 1
    dec eax                     
verify_eax:     
    ; punem pe stiva al 3-lea parametru (end-ul nou)
    push eax                    
    ; punem pe stiva al 2-lea parametru (start)
    push dword [ebp + 12]       
    ; punem pe stiva primul parametru (vectorul)
    push ecx                    
    call quick_sort
    ; Resetam stiva
    add esp, 12                 
    ; Recuperam variabilele
    popa                        

    ; quick_sort(v, i + 1, dr)
    ; Salvam variabile
    pusha                       
    ; punem pe stiva al 3-lea parametru (end)
    push dword [ebp + 16]       
    ; resetam i-ul si il incrementam cu 1 (adica il adunam cu 2)
    inc eax                     
    ; punem pe stiva al 2-lea parametru (start-ul nou) 
    push eax                    
    ; punem pe stiva primul parametru (vectorul)
    push ecx                    
    call quick_sort 
    ; Resetam stiva
    add esp, 12                 
    ; Recuperam variabilele
    popa                        

end:

    ;; restore the preserved registers
    pop edi
    pop esi
    pop ebx

    leave
    ret
