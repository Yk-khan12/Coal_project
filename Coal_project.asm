.MODEL SMALL
.STACK 100H

.DATA
    title_msg   DB 0DH,0AH,' TEMPERATURE CONVERTER ',0DH,0AH,'$'
    dash_line   DB '',0DH,0AH,'$'

    opt1        DB '1. Celsius to Fahrenheit',0DH,0AH,'$'
    opt2        DB '2. Fahrenheit to Celsius',0DH,0AH,'$'
    opt3        DB '3. Celsius to Kelvin',0DH,0AH,'$'

    choice_msg  DB 0DH,0AH,'Enter your choice (1-3): $'
    amount_msg  DB 0DH,0AH,'Enter temperature (whole number): $'
    result_msg  DB 0DH,0AH,'Converted temperature: $'
    error_msg   DB 0DH,0AH,'Invalid choice! Please enter 1-3.',0DH,0AH,'$'

    choice      DB ?
    temp        DW ?
    result      DW ?

    f_str       DB ' F$'
    c_str       DB ' C$'
    k_str       DB ' K$'

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    CALL CLEAR_SCREEN
    CALL DISPLAY_MENU
    CALL GET_CHOICE

    CMP AL, '1'
    JL INVALID
    CMP AL, '3'
    JG INVALID

    MOV choice, AL
    CALL GET_NUMBER          

    MOV AL, choice
    CMP AL, '1'
    JE C_TO_F
    CMP AL, '2'
    JE F_TO_C
    JMP C_TO_K

C_TO_F:                      
    MOV AX, temp
    MOV BX, 9
    IMUL BX
    MOV BX, 5
    IDIV BX
    ADD AX, 32
    MOV result, AX
    LEA SI, f_str
    JMP SHOW_RESULT

F_TO_C:                      
    MOV AX, temp
    SUB AX, 32
    MOV BX, 5
    IMUL BX
    MOV BX, 9
    IDIV BX
    MOV result, AX
    LEA SI, c_str
    JMP SHOW_RESULT

C_TO_K:                     
    MOV AX, temp
    ADD AX, 273
    MOV result, AX
    LEA SI, k_str
    JMP SHOW_RESULT

SHOW_RESULT:
    LEA DX, result_msg
    MOV AH, 9
    INT 21H

    MOV AX, result
    CALL SHOW_NUM

    MOV DX, SI               
    MOV AH, 9
    INT 21H
    JMP EXIT

INVALID:
    LEA DX, error_msg
    MOV AH, 9
    INT 21H

EXIT:
    MOV AH, 4CH
    INT 21H
MAIN ENDP

CLEAR_SCREEN PROC
    MOV AX, 0600H
    MOV BH, 07H
    MOV CX, 0000H
    MOV DX, 184FH
    INT 10H

    MOV AH, 02H
    MOV BH, 00H
    MOV DX, 0000H
    INT 10H
    RET
CLEAR_SCREEN ENDP


DISPLAY_MENU PROC
    LEA DX, title_msg
    MOV AH, 9
    INT 21H
    LEA DX, dash_line
    INT 21H
    LEA DX, opt1
    INT 21H
    LEA DX, opt2
    INT 21H
    LEA DX, opt3
    INT 21H
    LEA DX, dash_line
    INT 21H
    RET
DISPLAY_MENU ENDP


GET_CHOICE PROC
    LEA DX, choice_msg
    MOV AH, 9
    INT 21H

    MOV AH, 1
    INT 21H
    RET
GET_CHOICE ENDP


GET_NUMBER PROC
    LEA DX, amount_msg
    MOV AH, 9
    INT 21H

    XOR BX, BX               

INPUT_LOOP:
    MOV AH, 1
    INT 21H

    CMP AL, 0DH              
    JE END_INPUT

    SUB AL, '0'              
    XOR AH, AH
    MOV CX, AX            

    MOV AX, BX
    MOV DX, 10
    MUL DX                   
    ADD AX, CX               
    MOV BX, AX
    JMP INPUT_LOOP

END_INPUT:
    MOV temp, BX
    RET
GET_NUMBER ENDP


SHOW_NUM PROC
    CMP AX, 0
    JNE NOT_ZERO

    MOV DL, '0'
    MOV AH, 2
    INT 21H
    RET

NOT_ZERO:
    JGE POSITIVE             
    PUSH AX
    MOV DL, '-'              
    MOV AH, 2
    INT 21H
    POP AX
    NEG AX                   

POSITIVE:
    MOV CX, 0
    MOV BX, 10

PUSH_DIGITS:
    XOR DX, DX
    DIV BX
    ADD DL, '0'
    PUSH DX
    INC CX
    CMP AX, 0
    JNE PUSH_DIGITS

POP_DIGITS:
    POP DX
    MOV AH, 2
    INT 21H
    LOOP POP_DIGITS
    RET
SHOW_NUM ENDP

END MAIN
