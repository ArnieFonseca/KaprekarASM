
intToString:

   push rbp                                     ; Prologue
   mov rbp,rsp                                  ; Set Base Pointer

   xor rax,rax
   call snprintf

   mov rsp, rbp                                 ; Restore Stack Point
   pop rbp                                      ; Balance the Stack Frame
   ret                                          ; Go back

stringToInt:

   push rbp                                     ; Prologue
   mov rbp,rsp                                  ; Set Base Pointer
 
   call atoi

   mov rsp, rbp                                 ; Restore Stack Point
   pop rbp                                      ; Balance the Stack Frame
   ret  

sort:

   push rbp                                     ; Prologue
   mov rbp,rsp                                  ; Set Base Pointer
   sub rsp, ONE                                 ; Allocate One byte for local variable

   SORT_ORDER   equ ONE
   mov byte [rsp-SORT_ORDER], sil               ; Save the Sort Order

   mov rsi, rdi                                 ; RSI points to the beginning of the string
   inc rdi                                      ; RDI points to the next character
   xor rax,rax                                  ; Clear Register
   xor rcx,rcx                                  ; Clear Register

 .compare:
   mov al, byte [rsi]                           ; Load first character
   mov cl, byte [rdi]                           ; Load next character
   cmp cl, NULL                                 ; Check for end of the string
   je .exit                                     ; Go to exit
   cmp al,cl                                    ; Compare the two characters
   je .nextchar                                 ; When is Equal
   jl .islesser                                 ; When is Lesser
   jg .isgreater                                ; When is Greater

 .islesser:
   cmp byte [rsp-SORT_ORDER], ASCENDING         ; When lesser and ascending
   je .nextchar                                 ; Then no sort is required
   jmp .exchange                                ; Swap the characters

 .isgreater:
   cmp byte [rsp-SORT_ORDER], DESCENDING        ; When greater and Descending
   je .nextchar                                 ; Then no sort is required
   jmp .exchange                                ; Swap the characters

 .nextchar:
   inc rdi                                      ; Increment destination pointer
   mov cl, byte [rdi]                           ; Load next character
   cmp cl, NULL                                 ; When end of string
   je .resetPointers                            ; Go to reset pointers
   jmp .compare                                 ; Go to compare logic

 .exchange:

   mov byte [rsi], cl                           ; Interchange characters
   mov byte [rdi], al                           ;
   inc rdi                                      ; Increment destination pointer
   mov cl, byte [rdi]                           ; Point the next character
   cmp cl, NULL                                 ; Check next character for null
   je .resetPointers                            ; Go to reset pointers
   jmp .compare                                 ; Go to compare logic

 .resetPointers:
   inc rsi                                      ; Increment Source Pointer
   mov rdi, rsi                                 ; Set Destination pointer 
   inc rdi                                      ; Increment destination pointer
   jmp .compare                                 ; Go to compare logic

 .exit:
   add rsp, ONE                                 ; Deallocate local variable 
   mov rsp, rbp                                 ; Restore Stack Point
   pop rbp                                      ; Balance the Stack Frame
   ret                                          ; Go back
