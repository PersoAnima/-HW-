; ============================================================
; CALMAC.INC -- macros shared by the modules of 07CAL.
;
; PRINT_MSG   : print a $-terminated string (INT 21H AH=09H)
; NEWLINE     : print CR and LF
; PRINT_CELL  : pad a one-digit day to a 2-character field
; SAVE_REGS   : push AX BX CX DX SI
; RESTORE_REGS: pop them in the opposite order
;
; A macro is expanded inline by MASM, so it costs no CALL/RET,
; but every use adds code bytes.  Procedures are called instead
; when the code is long or used in many places.
; ============================================================

PRINT_MSG   MACRO msg
            LEA DX,msg
            MOV AH,09H
            INT 21H
            ENDM

NEWLINE     MACRO
            MOV DL,13
            MOV AH,02H
            INT 21H
            MOV DL,10
            MOV AH,02H
            INT 21H
            ENDM

; Pad a one-digit value to two characters so the columns line up.
; LOCAL gives every expansion its own label.
PRINT_CELL  MACRO day
            LOCAL one_digit
            CMP day,10
            JAE one_digit
            MOV DL,' '
            MOV AH,02H
            INT 21H
one_digit:
            ENDM

SAVE_REGS   MACRO
            PUSH AX
            PUSH BX
            PUSH CX
            PUSH DX
            PUSH SI
            ENDM

RESTORE_REGS MACRO
            POP SI
            POP DX
            POP CX
            POP BX
            POP AX
            ENDM
