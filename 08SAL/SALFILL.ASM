; ============================================================
; SALFILL.ASM -- module 2: copy the data into TABLE and compute
; the per-capita income.
;
; TABLE row layout (16 bytes):
;   0..3  year string
;   4     space
;   5..8  income (dword)
;   9     space
;   A..B  employees (word)
;   C     space
;   D..E  per-capita income (word)
;   F     space
;
; The source arrays are in DS (DGROUP); the table is in its own
; segment, addressed through ES.  SALMAIN sets DS and ES before
; calling this procedure.
; ============================================================

.MODEL SMALL

EXTRN YEARS:BYTE, INCOME:DWORD, EMP:WORD, TABSEG:WORD

.CODE
PUBLIC FILL

FILL    PROC NEAR
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        PUSH SI
        PUSH DI
        PUSH BP

        MOV AX,TABSEG
        MOV ES,AX               ; ES = TABLE segment
        MOV SI,OFFSET YEARS
        MOV BX,OFFSET INCOME
        LEA BP,EMP              ; BP = employees array
        MOV DI,0                ; offset inside TABLE
        MOV CX,21

FILL_ROW:
        ; ---- year: copy 4 bytes ----
        MOV AX,[SI]
        MOV ES:[DI],AX
        MOV AX,[SI+2]
        MOV ES:[DI+2],AX
        MOV BYTE PTR ES:[DI+4],' '

        ; ---- income: copy the dword ----
        MOV AX,[BX]
        MOV ES:[DI+5],AX
        MOV AX,[BX+2]
        MOV ES:[DI+7],AX
        MOV BYTE PTR ES:[DI+9],' '

        ; ---- employees: copy the word ----
        MOV AX,DS:[BP]
        MOV ES:[DI+0Ah],AX
        MOV BYTE PTR ES:[DI+0Ch],' '

        ; ---- per-capita = income / employees ----
        ; DX:AX = 32-bit income, CX = 16-bit employees.
        ; The quotient must fit in AX; for this data it is at most
        ; 5937000 / 17800 = 333, so a 16-bit quotient is enough.
        PUSH CX                 ; CX is also the row counter
        MOV DX,[BX+2]
        MOV AX,[BX]
        MOV CX,DS:[BP]
        DIV CX                  ; AX = quotient, DX = remainder
        MOV ES:[DI+0Dh],AX
        POP CX
        MOV BYTE PTR ES:[DI+0Fh],' '

        ADD SI,4
        ADD BX,4
        ADD BP,2
        ADD DI,16
        LOOP FILL_ROW

        POP BP
        POP DI
        POP SI
        POP DX
        POP CX
        POP BX
        POP AX
        RET
FILL    ENDP

END
