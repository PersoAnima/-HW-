; ============================================================
; CALIO.ASM -- module 3: keyboard input and screen output.
;
; This module is a separate FILE but its code goes into the same
; _TEXT segment as CALMAIN.ASM, so LINK merges them and the calls
; between the two files are near calls (E8), exactly like calls
; inside one file.
; ============================================================

.MODEL SMALL

EXTRN YEAR:WORD, MONTH:WORD, FIRST_DOW:WORD, DAYS:WORD
EXTRN INBUF:BYTE, BLANK3:BYTE, MONTH_TAB:WORD

INCLUDE CALMAC.INC

.CODE
PUBLIC READ_NUMBER, PRINT_STR, PUT_CHAR, PRINT_CRLF
PUBLIC PRINT_NUM, PRINT_YEAR, PRINT_MONTH_NAME, PRINT_CALENDAR

; ------------------------------------------------------------
; READ_NUMBER -- read one line and convert it to a number.
; Output: AX = value.  Uses READ_LINE and PARSE_DEC (near calls).
; ------------------------------------------------------------
READ_NUMBER PROC NEAR
            CALL READ_LINE          ; CX = characters, text at INBUF+2
            MOV SI,OFFSET INBUF+2
            CALL PARSE_DEC
            RET
READ_NUMBER ENDP

; ------------------------------------------------------------
; READ_LINE -- INT 21H AH=08H, echo the characters ourselves.
; Works from the keyboard and from redirected input.
; Output: CX = number of characters.
; ------------------------------------------------------------
READ_LINE   PROC NEAR
            PUSH AX
            PUSH BX
            PUSH DX
            XOR BX,BX
RL_LOOP:
            MOV AH,08H
            INT 21H
            CMP AL,10
            JE RL_LOOP              ; skip the LF of CR/LF
            CMP AL,13
            JE RL_DONE
            CMP AL,8
            JE RL_BACK
            CMP BX,5
            JAE RL_ECHO
            MOV [INBUF+BX+2],AL
            INC BX
RL_ECHO:
            MOV DL,AL
            MOV AH,02H
            INT 21H
            JMP RL_LOOP
RL_BACK:
            CMP BX,0
            JE RL_LOOP
            DEC BX
            MOV DL,8
            MOV AH,02H
            INT 21H
            MOV DL,' '
            MOV AH,02H
            INT 21H
            MOV DL,8
            MOV AH,02H
            INT 21H
            JMP RL_LOOP
RL_DONE:
            MOV [INBUF+1],BL
            MOV CL,BL
            XOR CH,CH
            MOV DL,13
            MOV AH,02H
            INT 21H
            MOV DL,10
            MOV AH,02H
            INT 21H
            POP DX
            POP BX
            POP AX
            RET
READ_LINE   ENDP

; ------------------------------------------------------------
; PARSE_DEC -- SI = text, CX = length; output AX = value.
; ------------------------------------------------------------
PARSE_DEC   PROC NEAR
            PUSH BX
            PUSH DX
            XOR AX,AX
            XOR BX,BX
PD_LOOP:
            CMP BX,CX
            JAE PD_DONE
            MOV DL,[SI+BX]
            CMP DL,'0'
            JB PD_BAD
            CMP DL,'9'
            JA PD_BAD
            SUB DL,'0'
            MOV DH,10
            MUL DH
            XOR DH,DH
            ADD AX,DX
            INC BX
            JMP PD_LOOP
PD_BAD:
            XOR AX,AX
PD_DONE:
            POP DX
            POP BX
            RET
PARSE_DEC   ENDP

; ------------------------------------------------------------
; PRINT_STR -- print the $-terminated string at DS:DX.
; ------------------------------------------------------------
PRINT_STR   PROC NEAR
            PUSH AX
            PUSH DX
            MOV AH,09H
            INT 21H
            POP DX
            POP AX
            RET
PRINT_STR   ENDP

; ------------------------------------------------------------
; PUT_CHAR -- print DL.
; ------------------------------------------------------------
PUT_CHAR    PROC NEAR
            PUSH AX
            PUSH DX
            MOV AH,02H
            INT 21H
            POP DX
            POP AX
            RET
PUT_CHAR    ENDP

; ------------------------------------------------------------
; PRINT_CRLF -- print CR and LF.
; ------------------------------------------------------------
PRINT_CRLF  PROC NEAR
            PUSH DX
            MOV DL,13
            CALL PUT_CHAR
            MOV DL,10
            CALL PUT_CHAR
            POP DX
            RET
PRINT_CRLF  ENDP

; ------------------------------------------------------------
; PUT_DIGIT -- print AL (0..9) as a character.
; ------------------------------------------------------------
PUT_DIGIT   PROC NEAR
            PUSH AX
            PUSH DX
            ADD AL,'0'
            MOV DL,AL
            CALL PUT_CHAR
            POP DX
            POP AX
            RET
PUT_DIGIT   ENDP

; ------------------------------------------------------------
; PRINT_NUM -- print AL (0..99) in decimal.
; ------------------------------------------------------------
PRINT_NUM   PROC NEAR
            PUSH AX
            PUSH DX
            AAM
            PUSH AX
            CMP AH,0
            JE PN_ONES
            MOV DL,AH
            ADD DL,'0'
            CALL PUT_CHAR
PN_ONES:
            POP AX
            MOV DL,AL
            ADD DL,'0'
            CALL PUT_CHAR
            POP DX
            POP AX
            RET
PRINT_NUM   ENDP

; ------------------------------------------------------------
; PRINT_YEAR -- print YEAR (1900..2099) as four digits.
; ------------------------------------------------------------
PRINT_YEAR  PROC NEAR
            PUSH AX
            PUSH BX
            PUSH CX
            PUSH DX
            MOV AX,YEAR
            MOV CX,1000
            XOR DX,DX
            DIV CX
            MOV BX,DX
            CALL PUT_DIGIT
            MOV AX,BX
            MOV CX,100
            XOR DX,DX
            DIV CX
            MOV BX,DX
            CALL PUT_DIGIT
            MOV AX,BX
            MOV CX,10
            XOR DX,DX
            DIV CX
            MOV BX,DX
            CALL PUT_DIGIT
            MOV AX,BX
            CALL PUT_DIGIT
            POP DX
            POP CX
            POP BX
            POP AX
            RET
PRINT_YEAR  ENDP

; ------------------------------------------------------------
; PRINT_MONTH_NAME -- print the name of MONTH via MONTH_TAB.
; ------------------------------------------------------------
PRINT_MONTH_NAME PROC NEAR
            PUSH AX
            PUSH BX
            PUSH DX
            MOV BX,MONTH
            DEC BX
            SHL BX,1
            MOV DX,MONTH_TAB[BX]
            CALL PRINT_STR
            POP DX
            POP BX
            POP AX
            RET
PRINT_MONTH_NAME ENDP

; ------------------------------------------------------------
; PRINT_CALENDAR -- print the aligned day grid.
; Parameters come from the data segment: FIRST_DOW and DAYS.
; Uses the SAVE_REGS / RESTORE_REGS / PRINT_CELL / NEWLINE macros.
; ------------------------------------------------------------
PRINT_CALENDAR PROC NEAR
            SAVE_REGS
            MOV CX,FIRST_DOW
            JCXZ PC_FIRST_DAY
PC_BLANK:
            LEA DX,BLANK3
            CALL PRINT_STR
            LOOP PC_BLANK
PC_FIRST_DAY:
            MOV SI,1
PC_DAY:
            PRINT_CELL SI
            MOV AX,SI
            CALL PRINT_NUM
            MOV DL,' '
            CALL PUT_CHAR
            MOV AX,FIRST_DOW
            ADD AX,SI
            XOR DX,DX
            MOV CX,7
            DIV CX
            TEST DX,DX
            JNZ PC_NEXT
            NEWLINE
PC_NEXT:
            INC SI
            CMP SI,DAYS
            JBE PC_DAY
            MOV AX,FIRST_DOW
            ADD AX,DAYS
            XOR DX,DX
            MOV CX,7
            DIV CX
            TEST DX,DX
            JZ PC_DONE
            NEWLINE
PC_DONE:
            RESTORE_REGS
            RET
PRINT_CALENDAR ENDP

END
