
%macro itoa 3 
    lea rdi, %1                ; Buffer Address 
    mov rsi, %2                ; Integer to be converted
    mov rdx, %3                ; Padding zero flag
    call intToString
%endmacro

%macro atoi 1 
    lea rdi, %1                ; Buffer Address 
    call stringToInt
%endmacro

%macro writeLine 1 
    lea rdi, %1                ; Buffer Address 
    call printStringLine
%endmacro

%macro write 1 
    lea rdi, %1                ; Buffer Address 
    call printString
%endmacro


%macro sort 2 
    lea rdi, %1                ; Buffer Address 
    mov rsi, %2
    call _sort
%endmacro