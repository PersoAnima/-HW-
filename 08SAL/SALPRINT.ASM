; ============================================================
; SALPRINT.ASM -- module 3: print TABLE in the required layout.
;
; Column layout (0-based):
;   0  year (4 chars)
;  16  income
;  31  employees
;  45  per-capita
; so after the year there are 12 spaces, the income field is 15
; characters wide, and the employees field is 14 characters wide.
;
; The table is read through ES (its own segment); digits are
; printed with INT 21H AH=02H, which does not need DS.
; ============================================================

.MODEL SMALL

EXTRN TABSEG:WORD

.DATA
DIGCNT  DW 0                    ; digits produced by the last number

.CODE
PUBLIC PRINT

PRINT   PROC NEAR
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        PUSH SI
        PUSH DI
        PUSH BP

        MOV DI,0                ; offset inside TABLE
        MOV BP,21               ; row counter

PRINT_ROW:
        MOV AX,TABSEG
        MOV ES,AX               ; refresh ES (INT 21H may change it)

        ; ---- year: 4 characters ----
        MOV SI,DI
        MOV BX,4
PRINT_YEAR:
        MOV AL,ES:[SI]
        MOV DL,AL
        CALL PUT_CHAR
        INC SI
        DEC BX
        JNZ PRINT_YEAR

        ; ---- 12 spaces: income starts at column 16 ----
        MOV CX,12
        CALL PRINT_SPACES

        ; ---- income: dword, field width 15 ----
        MOV AX,ES:[DI+5]
        MOV DX,ES:[DI+7]
        CALL PRINT_DWORD        ; also sets DIGCNT
        MOV CX,15
        SUB CX,DIGCNT
        CALL PRINT_SPACES

        ; ---- employees: word, field width 14 ----
        MOV AX,ES:[DI+0Ah]
        CALL PRINT_WORD
        MOV CX,14
        SUB CX,DIGCNT
        CALL PRINT_SPACES

        ; ---- per-capita: word ----
        MOV AX,ES:[DI+0Dh]
        CALL PRINT_WORD

        ; ---- CR LF ----
        MOV DL,13
        CALL PUT_CHAR
        MOV DL,10
        CALL PUT_CHAR

        ADD DI,16
        DEC BP
        JNZ PRINT_ROW

        POP BP
        POP DI
        POP SI
        POP DX
        POP CX
        POP BX
        POP AX
        RET
PRINT   ENDP

; ------------------------------------------------------------
; PRINT_DWORD -- print DX:AX in decimal, set DIGCNT.
; The dividend can be larger than 65535, so dividing DX:AX by 10
; in one DIV would overflow (quotient 5937000/10 > 65535).
; Divide the high word first, then DX:AX of the remainder:
;   AX = high / 10,  DX = high % 10
;   DX:AX = (DX:AX) / 10 -> 32-bit quotient
; ============================================================
PRINT_DWORD PROC NEAR
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        PUSH SI
        PUSH DI
        MOV BX,0                ; digit count
PD_LOOP:
        MOV CX,10
        MOV SI,AX               ; save low word
        MOV AX,DX               ; high word
        XOR DX,DX
        DIV CX                  ; AX = high quotient, DX = high remainder
        MOV DI,AX
        MOV AX,SI               ; low word
        DIV CX                  ; DX:AX / 10 -> AX = low quotient
        MOV SI,AX
        PUSH DX                 ; digit
        INC BX
        MOV DX,DI               ; new high word
        MOV AX,SI               ; new low word
        MOV CX,AX
        OR CX,DX
        JNZ PD_LOOP
        MOV DIGCNT,BX
PD_PRINT:
        POP DX
        ADD DL,'0'
        CALL PUT_CHAR
        DEC BX
        JNZ PD_PRINT
        POP DI
        POP SI
        POP DX
        POP CX
        POP BX
        POP AX
        RET
PRINT_DWORD ENDP

; ------------------------------------------------------------
; PRINT_WORD -- print AX in decimal, set DIGCNT.
; ------------------------------------------------------------
PRINT_WORD PROC NEAR
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        MOV BX,0
PW_LOOP:
        XOR DX,DX
        MOV CX,10
        DIV CX
        PUSH DX
        INC BX
        OR AX,AX
        JNZ PW_LOOP
        MOV DIGCNT,BX
PW_PRINT:
        POP DX
        ADD DL,'0'
        CALL PUT_CHAR
        DEC BX
        JNZ PW_PRINT
        POP DX
        POP CX
        POP BX
        POP AX
        RET
PRINT_WORD ENDP

; ------------------------------------------------------------
; PRINT_SPACES -- print CX spaces.
; ------------------------------------------------------------
PRINT_SPACES PROC NEAR
        PUSH AX
        PUSH CX
        PUSH DX
        JCXZ PS_DONE
PS_LOOP:
        MOV DL,' '
        CALL PUT_CHAR
        LOOP PS_LOOP
PS_DONE:
        POP DX
        POP CX
        POP AX
        RET
PRINT_SPACES ENDP

; ------------------------------------------------------------
; PUT_CHAR -- print DL.
; ------------------------------------------------------------
PUT_CHAR PROC NEAR
        PUSH AX
        PUSH DX
        MOV AH,02H
        INT 21H
        POP DX
        POP AX
        RET
PUT_CHAR ENDP

END
