
global main                                       ; Mark main as entry point
extern printf
extern snprintf
extern atoi

section .rodata 
initialFormat:              db "Initial value %04d",CRLF,NULL 
displayFormat:              db "%04d - %04d => %04d",CRLF,NULL
integerFormat:              db "%04d",NULL
counterFormat:              db "Number of steps => %d",CRLF,NULL 

section .data 
START_VALUE:                equ 8991
KC:                         equ 6174
ZERO:                       equ 0
NULL:                       equ 0
CRLF:                       equ 10
MAX_BUFFER:                 equ 16
STACK_ALLOC:                equ 32
ASCENDING:                  equ 'A'
DESCENDING:                 equ 'D'
ONE:                        equ 1

section .bss
strValue:                   resb MAX_BUFFER

section .text                                   ; Code Segment
%include "app.impl.asm"
main:
   nop                                          ; Dummy instruction 
   push rbp                                     ; Prologue
   mov rbp,rsp                                  ; Set Base Pointer
   sub rsp, STACK_ALLOC                         ; Alloc local variables

   INIT_VALUE              equ 32
   PROCESSING_VALUE        equ 28
   LOWER_BOUND             equ 24
   UPPER_BOUND             equ 20
   COUNTER_VALUE           equ 16

   mov rax, START_VALUE                         ; Set the start initial value
   mov dword [rbp-INIT_VALUE], eax              ; Save initial value in local variable
   mov dword [rbp-PROCESSING_VALUE], eax        ; Save processing value in local memory

   lea rdi, initialFormat                       ; 1) Format
   mov esi, dword [rbp-INIT_VALUE]              ; 2) Integer Argument Init Value
   xor rax, rax                                 ; No Floating points
   call printf   
   
   xor rcx,rcx                                  ; Set counter register to zeros
   mov dword [rbp-COUNTER_VALUE],ecx            ; Save initial counter in local variable

 .check:
   cmp dword [rbp-PROCESSING_VALUE], KC         ; if Processing Value equals 6174
   je exitApplication                           ; Then exit application

   mov ecx, dword [rbp-COUNTER_VALUE]           ; Restore local counter variable
   inc ecx                                      ; Increment counter value
   mov dword [rbp-COUNTER_VALUE],ecx            ; Save initial counter in local variable

   lea rdi, strValue                            ; 1) Destination buffer
   mov rsi, MAX_BUFFER                          ; 2) Max Length
   lea rdx, integerFormat                       ; 3) Format String for integer to convert
   mov ecx, dword [rbp-PROCESSING_VALUE]        ; 4) Integer Argument
   call intToString                             ; Convert Integer to String   
 
 .sort:
   lea rdi, strValue                            ; Load string address
   mov rsi, ASCENDING
   call sort                                    ; Sort string in ascending order

   lea rdi, strValue                            ; Load string address
   call stringToInt                             ; Convert string to integer for LB
   mov dword [rbp-LOWER_BOUND], eax             ; Save LB

   lea rdi, strValue                            ; Load string address
   mov rsi, DESCENDING
   call sort                                    ; Sort string in descending order

   lea rdi, strValue                            ; Load string address
   call stringToInt                             ; Convert string to integer for UB
   mov dword [rbp-UPPER_BOUND], eax             ; Save UB
    
   mov ebx, dword [rbp-LOWER_BOUND]             ; Load LB in RBX

 .calcPV:   
   sub rax, rbx                                 ; Subtract UB - LB
   mov dword [rbp-PROCESSING_VALUE], eax        ; Save the new Processing Value

 .print:
   lea rdi, displayFormat                       ; 1) Format
   mov esi, dword [rbp-UPPER_BOUND]             ; 2) Integer Argument UB
   mov edx, dword [rbp-LOWER_BOUND]             ; 3) Integer Argument LB
   mov rcx, rax                                 ; 4) Integer Argument UB - LB

   xor rax, rax                                 ; No Floating points
   call printf

   jmp .check

exitApplication:

   mov ecx, dword [rbp-COUNTER_VALUE]           ; Restore local counter variable

   lea rdi, counterFormat                       ; 1) Format
   mov esi, ecx                                 ; 2) Integer Argument Counter Value
   xor rax, rax                                 ; No Floating points
   call printf   

   mov rax,ZERO
   add rsp, STACK_ALLOC                         ; Deallocate Stack memory 
   mov rsp, rbp                                 ; Restore Stack Point
   pop rbp                                      ; Balance the Stack Frame
   ret                                          ; Go back

