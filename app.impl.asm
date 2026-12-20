
intToString:

  push rbp                                      ; Prologue
  mov rbp,rsp                                   ; Set Base Pointer
  sub rsp, .STACK_ALLOC                         ; Memory for local variable
   
  .STR_LEN:                 equ MAX_BUFFER - ONE
  .STR_END:                 equ .STR_LEN - ONE 
  .STACK_ALLOC:             equ 16
  .PADDING_FLAG:            equ 8
  .DESTINATION_ADDR:        equ 16
  .CHAR_ZERO:               equ 0x30
   
  mov [rbp-.PADDING_FLAG], rdx                  ; Save padding flag 
  mov [rbp-.DESTINATION_ADDR], rdi              ; Save RDI Register
  
  cmp byte [rbp-.PADDING_FLAG], TRUE
  jne .prepareForConversion

 .Initialize:
  mov al, .CHAR_ZERO                            ; Character zeros
  mov rcx, .STR_LEN                             ; Set length of the buffer
  cld                                           ; Forward direction
  rep stosb                                     ; Store byte '0'
  
 .prepareForConversion:
  mov rax, rsi                                  ; Load RAX with the number to convert
  mov rdi, [rbp-.DESTINATION_ADDR]              ; Restore RDI Register

 .loop:

  xor rdx,rdx                                   ; Prepare for division
  mov ecx,TEN                                   ; Move divisor to ECX
  div ecx                                       ; Divide by 10
  add dl, 0x30                                  ; Convert remainder to character
  mov byte [rdi], dl                            ; Load to buffer
  inc rdi                                       ; Point to the next character
  cmp rax, ZERO                                 ; Check zero numerator
  jne .loop

  cmp byte [rbp-.PADDING_FLAG], TRUE            ; When padding zeros
  je .adjustDestinationPointer                  ; Adjust RDI to the End
  mov byte [rdi], NULL                          ; Ensure NULL Terminator if no padding zeros
  jmp .resetPointers                            ; Go to reset pointers

 .adjustDestinationPointer:
  mov rdi, [rbp-.DESTINATION_ADDR]              ; Pointer to the End
  add rdi, .STR_LEN

 .resetPointers:
  lea rsi, [rdi -1]                             ; Point to the last character  
  mov rdi, [rbp-.DESTINATION_ADDR]              ; Restore RDI Register

 .reverseString:
  cmp rdi, rsi                                  ; When RDI .GT. RSI
  jge .exit                                     ; Go to exit
  mov al, byte [rdi]                            ; Get character from the left
  mov dl, byte [rsi]                            ; Get character from the right
  mov byte [rdi], dl                            ; Swap character
  mov byte [rsi], al                            ;
  inc rdi                                       ; Increment left pointer
  dec rsi                                       ; Decrement right pointer
  jmp .reverseString

 .exit:
  add rsp, .STACK_ALLOC                         ; Deallocation for local variable
  mov rsp, rbp                                  ; Restore Stack Point
  pop rbp                                       ; Balance the Stack Frame
  ret                                           ; Go back

stringToInt:

  push rbp                                      ; Prologue
  mov rbp,rsp                                   ; Set Base Pointer
 
  xor rax, rax                                  ; Move zeros to the Accumulator

 .loop:
  xor rcx,rcx                                   ; Zeros to the receiving register
  mov cl, byte [rdi]                            ; Move a character to CL
  cmp cl, NULL                                  ; When CL is null
  je .exit                                      ; Then go to exit
  mov edx, TEN                                  ; Move TEN to the factor
  mul edx                                       ; Multiply Accumulator by TEN
  sub cl, 0x30                                  ; Convert character to integer
  add eax,ecx                                   ; Add to the accumulator
  inc rdi                                       ; Increment pointer
  jmp .loop                                     ; Go to loop

 .exit:
  mov rsp, rbp                                 ; Restore Stack Point
  pop rbp                                      ; Balance the Stack Frame
  ret  

strlen:
  push rbp                                     ; Prologue
  mov rbp, rsp                                 ; Save Base Pointer
  
  xor eax, eax                                 ; Clear Accumulator Register
  xor ecx, ecx
 
 .loop:
  mov cl, byte [rdi]                           ; Get character from string address
  cmp cl, NULL                                 ; When NULL character 
  je .exit                                     ; Go to exit 
  inc eax                                      ; Increment accumulator 
  inc rdi                                      ; Increment Address Pointer
  jmp .loop                                    ; Go to loop
  
 .exit:  
  mov rsp, rbp                                 ; Restore Stack Point
  pop rbp                                      ; Balance the Stack Frame
  ret 

printStringLine:
  push rbp                                     ; Prologue
  mov rbp, rsp                                 ; Save Base Pointer

  call printString
  call printEndLine

  mov rsp, rbp                                 ; Restore Stack Point
  pop rbp                                      ; Balance the Stack Frame
  ret 
printString:
  push rbp                                     ; Prologue
  mov rbp, rsp                                 ; Save Base Pointer
  sub rsp, .STACK_ALLOCATION                   ; Allocate space for local variable

  .STACK_ALLOCATION equ 16
  .SYSCALL_WRITE    equ 1
  .FD_STDOUT        equ 1
  .STR_ADDRESS      equ 16
  .STR_LENGTH       equ 8


  mov [rbp-.STR_ADDRESS], rdi                  ; Save Register pointing to the string 
  call strlen                                  ; Get the string length 
  mov [rbp-.STR_LENGTH], rax                   ; Save calculated string length 

  mov rax, .SYSCALL_WRITE                      ; syscall: write
  mov rdi, .FD_STDOUT                          ; fd: stdout
  mov rsi, [rbp-.STR_ADDRESS]                  ; pointer to string
  mov rdx, [rbp-.STR_LENGTH]                   ; string length
  syscall

 .exit:  
  add rsp, .STACK_ALLOCATION                   ; Deallocate local variable space
  mov rsp, rbp                                 ; Restore Stack Point
  pop rbp                                      ; Balance the Stack Frame
  ret 

strConcat:
  push rbp
  mov rbp,rsp
  
  mov rax, rdi                                 ; Original Destination
  
 .findStringEnd:
    cmp byte [rdi], 0                          ; When byte is null terminator
    je .copySource                             ; Go to copy from source
    inc rdi
    jmp .findStringEnd
    
 .copySource:
    xor rdx,rdx
    mov dl, byte [rsi]                         ; Load character from src
    mov [rdi], dl                              ; Write character to dest
    inc rsi                                    ; Increment Source pointer
    inc rdi                                    ; Increment Destination pointer
    test dl, dl                                ; When null terminator byte is copied
    jnz .copySource                            ; If not, continue copying
 
    mov rsp, rbp
    pop rbp
    ret

printEndLine:
  push rbp                                     ; Prologue
  mov rbp, rsp                                 ; Save Base Pointer
  jmp .code
  .SYSCALL_WRITE    equ 1
  .FD_STDOUT        equ 1
  .STR_LENGTH       equ 1
  .END_OF_LINE      db CRLF

 .code:
  lea rbx, .END_OF_LINE
  mov rax, .SYSCALL_WRITE                      ; syscall: write
  mov rdi, .FD_STDOUT                          ; fd: stdout
  mov rsi, rbx                                 ; pointer to string
  mov rdx, .STR_LENGTH                         ; string length
  syscall

 .exit:  
  mov rsp, rbp                                 ; Restore Stack Point
  pop rbp                                      ; Balance the Stack Frame
  ret 

_sort:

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
