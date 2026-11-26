; ============================================================
; CALCALC.ASM -- module 2: date arithmetic.
;
; The procedures are FAR and live in their own segment CALCCODE,
; so every call from the main module is an inter-segment call
; (9A offset segment), not the near E8 used inside _TEXT.
; ============================================================

.MODEL SMALL

CALCCODE    SEGMENT PARA PUBLIC 'CODE'
            ASSUME CS:CALCCODE
            PUBLIC DAYS_IN_MONTH, FIRST_WEEKDAY

; ------------------------------------------------------------
; IS_LEAP -- register parameter: AX = year, AX = 1/0.
; Near call, inside the same segment.
; ------------------------------------------------------------
IS_LEAP     PROC NEAR
            PUSH BX
            PUSH CX
            PUSH DX
            MOV BX,AX
            MOV AX,BX
            XOR DX,DX
            MOV CX,4
            DIV CX
            TEST DX,DX
            JNZ IL_NO
            MOV AX,BX
            XOR DX,DX
            MOV CX,100
            DIV CX
            TEST DX,DX
            JNZ IL_YES
            MOV AX,BX
            XOR DX,DX
            MOV CX,400
            DIV CX
            TEST DX,DX
            JZ IL_YES
IL_NO:
            XOR AX,AX
            JMP IL_DONE
IL_YES:
            MOV AX,1
IL_DONE:
            POP DX
            POP CX
            POP BX
            RET
IS_LEAP     ENDP

; ------------------------------------------------------------
; DAYS_IN_MONTH -- stack parameters, far procedure.
; [BP+8] = year, [BP+6] = month; RET 4 removes both.
; ------------------------------------------------------------
DAYS_IN_MONTH PROC FAR
            PUSH BP
            MOV BP,SP
            PUSH BX
            PUSH SI
            MOV SI,[BP+6]
            MOV BX,[BP+8]
            CMP SI,2
            JE DIM_FEB
            MOV AX,31
            CMP SI,4
            JE DIM_30
            CMP SI,6
            JE DIM_30
            CMP SI,9
            JE DIM_30
            CMP SI,11
            JE DIM_30
            JMP DIM_DONE
DIM_30:
            MOV AX,30
            JMP DIM_DONE
DIM_FEB:
            MOV AX,BX
            CALL IS_LEAP            ; near call inside CALCCODE
            MOV DX,AX
            MOV AX,28
            CMP DL,1
            JNE DIM_DONE
            MOV AX,29
DIM_DONE:
            POP SI
            POP BX
            POP BP
            RET 4
DAYS_IN_MONTH ENDP

; ------------------------------------------------------------
; FIRST_WEEKDAY -- stack parameters, far procedure (Zeller).
; [BP+8] = year, [BP+6] = month; returns AX = 0..6 (0 = Sunday).
; ------------------------------------------------------------
FIRST_WEEKDAY PROC FAR
            PUSH BP
            MOV BP,SP
            PUSH BX
            PUSH CX
            PUSH DX
            PUSH SI
            PUSH DI
            MOV AX,[BP+8]
            MOV CX,[BP+6]
            CMP CX,3
            JAE FW_MONTH_OK
            ADD CX,12
            DEC AX
FW_MONTH_OK:
            XOR DX,DX
            MOV BX,100
            DIV BX
            MOV DI,AX
            MOV SI,DX
            MOV AX,CX
            INC AX
            MOV BX,13
            MUL BX
            MOV BX,5
            XOR DX,DX
            DIV BX
            MOV CX,AX
            ADD CX,SI
            MOV AX,SI
            XOR DX,DX
            MOV BX,4
            DIV BX
            ADD CX,AX
            MOV AX,DI
            XOR DX,DX
            DIV BX
            ADD CX,AX
            MOV AX,DI
            MOV BX,5
            MUL BX
            ADD CX,AX
            INC CX
            MOV AX,CX
            XOR DX,DX
            MOV BX,7
            DIV BX
            MOV AX,DX
            ADD AX,6
            XOR DX,DX
            DIV BX
            MOV AX,DX
            POP DI
            POP SI
            POP DX
            POP CX
            POP BX
            POP BP
            RET 4
FIRST_WEEKDAY ENDP

CALCCODE    ENDS
            END
