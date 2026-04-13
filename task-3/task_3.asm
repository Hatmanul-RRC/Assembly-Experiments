%include "../include/io.mac"

; The `expand` function returns an address to the following type of data
; structure.
struc neighbours_t
    .num_neighs resd 1  ; The number of neighbours returned.
    .neighs resd 1      ; Address of the vector containing the `num_neighs` neighbours.
                        ; A neighbour is represented by an unsigned int (dword).
endstruc

section .bss
; Vector for keeping track of visited nodes.
visited resd 10000
global visited

section .data
; Format string for printf.
fmt_str db "%u", 10, 0

section .text
global dfs
extern printf

; C function signiture:
;   void dfs(uint32_t node, neighbours_t *(*expand)(uint32_t node))
; where:
; - node -> the id of the source node for dfs.
; - expand -> pointer to a function that takes a node id and returns a structure
; populated with the neighbours of the node (see struc neighbours_t above).
; 
; note: uint32_t is an unsigned int, stored on 4 bytes (dword).
dfs:
    push ebp
    mov ebp, esp

    pusha
    ; TODO: Implement the depth first search algorith, using the `expand`
    ; function to get the neighbours. When a node is visited, print it by
    ; calling `printf` with the format string in section .data

    ; nodul curent
    mov eax, dword [ebp + 8]          
    ; marcam nodul ca vizitat
    mov dword [visited + 4 * eax], 1  

    ;; printam nodul curent
    ; punem indexul nodului
    push eax                          
    ; format string-ul
    push fmt_str                      
    ; printam
    call printf                       
    ; eliberam stiva
    add esp, 8                        
    ;; Luam pointerul de la structura
    ; pointer catre functie
    mov ebx, dword [ebp + 12]   
    ; nodul curent
    mov eax, dword [ebp + 8]   
    ; punem parametrul 
    push eax                   
    ; apelam functia
    call ebx   
    ; eliberam stiva (pop)                
    add esp, 4

    ;; Acum avem in eax pointerul la structura
    ; luam numarul de vecini
    mov ecx, dword [eax]        
    ; luam adresa vectorului de vecini
    mov edx, dword [eax + 4]    
    ; iteram prin vector folosing eax
    mov eax, 0                  

dfs_loop:
    ; iter < nr_vecini
    cmp eax, ecx                        
    jge end                      
    ; nodul vecinului
    mov ebx, dword [edx + 4 * eax]      
    ; verificam daca e vizitat
    cmp dword [visited + 4 * ebx], 1    
    je increment
    ; pasam pointerul functiei
    push dword [ebp + 12]               
    ; pasam nodul vecinului
    push ebx                            
    call dfs
    ; eliberam stiva (de 2 ori pop)
    add esp, 8

increment:
    inc eax
    jmp dfs_loop

end:
    popa

    leave
    ret
