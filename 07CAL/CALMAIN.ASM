; ============================================================
; CALMAIN.ASM -- module 4: main flow.
;
; Calls procedures in CALIO.ASM (same _TEXT segment, near E8) and
; in CALCALC.ASM (CALCCODE segment, far 9A).  Prompts and blank
; lines are produced with the macros from CALMAC.INC.
; ============================================================

.MODEL SMALL
.STACK 2048

EXTRN YEAR:WORD, MONTH:WORD, FIRST_DOW:WORD, DAYS:WORD
EXTRN MSG_YEAR:BYTE, MSG_MONTH:BYTE, MSG_BADYEAR:BYTE, MSG_BADMON:BYTE
EXTRN WEEK_HEAD:BYTE

EXTRN READ_NUMBER:NEAR, PRINT_YEAR:NEAR, PRINT_MONTH_NAME:NEAR
EXTRN PRINT_CALENDAR:NEAR
EXTRN DAYS_IN_MONTH:FAR, FIRST_WEEKDAY:FAR

INCLUDE CALMAC.INC

.CODE
START:
            MOV AX,@DATA
            MOV DS,AX

; Build with "MASM /DSELFTEST CALMAIN.ASM;" to skip the keyboard
; input and jump straight to SHOW (used for the DEBUG session).
IFDEF SELFTEST
            MOV YEAR,2026
            MOV MONTH,11
            JMP SHOW
ENDIF

ASK_YEAR:
            PRINT_MSG MSG_YEAR
            CALL READ_NUMBER        ; near call, other file, same _TEXT
            CMP AX,1900
            JB BAD_YEAR
            CMP AX,2099
            JA BAD_YEAR
            MOV YEAR,AX
            JMP ASK_MONTH
BAD_YEAR:
            PRINT_MSG MSG_BADYEAR
            JMP ASK_YEAR

ASK_MONTH:
            PRINT_MSG MSG_MONTH
            CALL READ_NUMBER
            CMP AX,1
            JB BAD_MONTH
            CMP AX,12
            JA BAD_MONTH
            MOV MONTH,AX
            JMP SHOW
BAD_MONTH:
            PRINT_MSG MSG_BADMON
            JMP ASK_MONTH

SHOW:
            PUSH YEAR
            PUSH MONTH
            CALL DAYS_IN_MONTH      ; far call, other file, other segment
            MOV DAYS,AX
            PUSH YEAR
            PUSH MONTH
            CALL FIRST_WEEKDAY      ; far call
            MOV FIRST_DOW,AX

            CALL PRINT_YEAR         ; near call
            MOV DL,' '
            MOV AH,02H
            INT 21H
            CALL PRINT_MONTH_NAME   ; near call
            NEWLINE
            PRINT_MSG WEEK_HEAD
            NEWLINE
            CALL PRINT_CALENDAR     ; near call
            MOV AX,4C00H
            INT 21H
END START
