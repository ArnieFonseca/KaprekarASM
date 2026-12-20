
global main                                       ; Mark main as entry point

section .rodata 
initialFormat:              db "Initial value ",NULL 
displayFormat1:             db " - ",NULL
displayFormat2:             db " => ",NULL
counterFormat:              db "Number of steps => ",NULL 
appMessage:                 db "Kaprekar's Constant Application",CRLF,NULL

section .data 
START_VALUE:                equ 8991
KC:                         equ 6174
ZERO:                       equ 0
NULL:                       equ 0
CRLF:                       equ 10
MAX_BUFFER:                 equ 5
STACK_ALLOC:                equ 32
ASCENDING:                  equ 'A'
DESCENDING:                 equ 'D'
ONE:                        equ 1
TEN:                        equ 10
BUFFER_LENGTH:              equ 1024
TRUE:                       equ -1
FALSE:                      equ ZERO  

section .bss
strValue:                   resb MAX_BUFFER 

section .text                                   ; Code Segment
%include "app.macro.asm"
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

 .initStringBuffer: 
  
  writeLine appMessage

  mov rax, START_VALUE                         ; Set the start initial value
  mov dword [rbp-INIT_VALUE], eax              ; Save initial value in local variable
  mov dword [rbp-PROCESSING_VALUE], eax        ; Save processing value in local memory

  itoa strValue, [rel rbp-INIT_VALUE], TRUE    ; Convert Integer to String 
  write initialFormat                          ; Display Initial message
  writeLine strValue                           ; Display Initial value

  xor rcx,rcx                                  ; Set counter register to zeros
  mov dword [rbp-COUNTER_VALUE],ecx            ; Save initial counter in local variable

 .check:
  cmp dword [rbp-PROCESSING_VALUE], KC         ; if Processing Value equals 6174
  je exitApplication                           ; Then exit application

  mov ecx, dword [rbp-COUNTER_VALUE]           ; Restore local counter variable
  inc ecx                                      ; Increment counter value
  mov dword [rbp-COUNTER_VALUE],ecx            ; Save initial counter in local variable
 
  itoa strValue, [rel rbp-PROCESSING_VALUE], TRUE   ; Convert Integer to String   
 
 .sort:
 
  sort strValue, ASCENDING                     ; Sort string in ascending order
  atoi strValue                                ; Convert string to integer for LB
  mov dword [rbp-LOWER_BOUND], eax             ; Save LB
 
  sort strValue, DESCENDING                    ; Sort string in descending order
  atoi strValue                                ; Convert string to integer for UB
  mov dword [rbp-UPPER_BOUND], eax             ; Save UB  

  mov ebx, dword [rbp-LOWER_BOUND]             ; Load LB in RBX

 .calcNextProcessingValue:   
  sub rax, rbx                                 ; Subtract UB - LB
  mov dword [rbp-PROCESSING_VALUE], eax        ; Save the new Processing Value

 .printDetails:

  itoa strValue, [rel rbp-UPPER_BOUND], TRUE   ; Convert Integer to String  
  write strValue                               ; Display Upper Bound
  write displayFormat1                         ; Display separator 1

  itoa strValue, [rel rbp-LOWER_BOUND], TRUE   ; Convert Integer to String
  write strValue                               ; Display Lower Bound
  write displayFormat2                         ; Display separator 2 
  
  itoa strValue, [rel rbp-PROCESSING_VALUE], TRUE   ; Convert Integer to String
  writeLine strValue                           ; Display next processing number

  jmp .check                                   ; Go to check

exitApplication:

  call printEndLine

  itoa strValue, [rel rbp-COUNTER_VALUE], FALSE  
  write counterFormat                         
  writeLine strValue
 
  mov rax,ZERO                                 ; Send return code back to OS
  add rsp, STACK_ALLOC                         ; Deallocate Stack memory 
  mov rsp, rbp                                 ; Restore Stack Point
  pop rbp                                      ; Balance the Stack Frame
  ret                                          ; Go back
