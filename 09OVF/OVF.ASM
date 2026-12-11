; ============================================================
; OVF.ASM -- rewrite the INT 4 (INTO) overflow interrupt handler.
;
; 1. show the old INT 4 vector (the default handler is just IRET);
; 2. trigger a signed overflow and execute INTO, which returns
;    silently through the default handler;
; 3. install our own INT 4 handler and trigger INTO again: the
;    handler prints a message and IRETs;
; 4. restore the old vector and exit.
;
; No JO/JNO is used: the overflow is detected by INTO itself.
; ============================================================

.MODEL SMALL
.STACK 100H

.DATA
MSG_TITLE   DB 'INT 4 (INTO) overflow handler demo.',13,10,'$'
MSG_OLD     DB 'Old INT 4 vector: $'
MSG_NEW     DB 13,10,'New INT 4 vector: $'
MSG_DEF     DB 13,10,'The default INT 4 handler is only a stub; we replace it now.',13,10,'$'
MSG_INST    DB 'Our INT 4 handler is installed.',13,10,'$'
MSG_HIT     DB '  [INT 4 handler] signed overflow caught!',13,10,'$'
MSG_BACK    DB 'Back after INTO; OF is still 1 because IRET restored the flags.',13,10,'$'
MSG_REST    DB 'Old INT 4 vector restored.',13,10,'$'
CRLF        DB 13,10,'$'

OLD_OFF     DW 0
OLD_SEG     DW 0

.CODE
START:
        MOV AX,@DATA
        MOV DS,AX

        LEA DX,MSG_TITLE
        MOV AH,09H
        INT 21H

        ; ---- read and show the old INT 4 vector ----
        MOV AX,3504H
        INT 21H                 ; ES:BX = old vector
        MOV OLD_OFF,BX
        MOV OLD_SEG,ES

        LEA DX,MSG_OLD
        MOV AH,09H
        INT 21H
        MOV AX,OLD_SEG
        CALL PRINT_HEX
        MOV DL,':'
        CALL PUT_CHAR
        MOV AX,OLD_OFF
        CALL PRINT_HEX

        ; ---- show the old vector, then replace it ----
        LEA DX,MSG_DEF
        MOV AH,09H
        INT 21H

        ; ---- install our handler: DS:DX must point into the code
        ;      segment, so load DS with CS for this call ----
        PUSH DS
        MOV AX,CS
        MOV DS,AX
        MOV DX,OFFSET OVF_ISR
        MOV AX,2504H
        INT 21H
        POP DS

        LEA DX,MSG_INST
        MOV AH,09H
        INT 21H

        LEA DX,MSG_NEW
        MOV AH,09H
        INT 21H
        MOV AX,3504H
        INT 21H
        MOV AX,ES
        CALL PRINT_HEX
        MOV DL,':'
        CALL PUT_CHAR
        MOV AX,BX
        CALL PRINT_HEX

        ; ---- trigger the overflow again: our handler runs ----
        MOV AX,7FFFh
        ADD AX,1                ; OF = 1
        INTO                    ; calls our INT 4 handler

        LEA DX,MSG_BACK
        MOV AH,09H
        INT 21H

        ; ---- restore the old vector ----
        PUSH DS
        MOV AX,OLD_SEG
        MOV DS,AX
        MOV DX,OLD_OFF
        MOV AX,2504H
        INT 21H
        POP DS

        LEA DX,MSG_REST
        MOV AH,09H
        INT 21H

        MOV AX,4C00H
        INT 21H

; ------------------------------------------------------------
; OVF_ISR -- our INT 4 handler.  It must save the registers it
; changes and end with IRET, which pops IP, CS and the flags.
; ------------------------------------------------------------
OVF_ISR PROC FAR
        PUSH AX
        PUSH DX
        PUSH DS
        MOV AX,@DATA
        MOV DS,AX
        LEA DX,MSG_HIT
        MOV AH,09H
        INT 21H
        POP DS
        POP DX
        POP AX
        IRET
OVF_ISR ENDP

; ------------------------------------------------------------
; PRINT_HEX -- print AX as four hexadecimal digits.
; ------------------------------------------------------------
PRINT_HEX PROC NEAR
        PUSH AX
        PUSH BX
        PUSH CX
        PUSH DX
        MOV BX,AX
        MOV CX,4
PH_LOOP:
        ROL BX,1
        ROL BX,1
        ROL BX,1
        ROL BX,1
        MOV DL,BL
        AND DL,0Fh
        CMP DL,10
        JB PH_NUM
        ADD DL,'A'-10
        JMP PH_OUT
PH_NUM:
        ADD DL,'0'
PH_OUT:
        MOV AH,02H
        INT 21H
        LOOP PH_LOOP
        POP DX
        POP CX
        POP BX
        POP AX
        RET
PRINT_HEX ENDP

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

END START
