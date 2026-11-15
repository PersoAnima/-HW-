; JUMPCODE.ASM -- machine-code forms of short, near and far transfers.
; Build: MASM /l JUMPCODE.ASM;   LINK JUMPCODE.OBJ;
; Read JUMPCODE.LST for the encoded bytes.

STACK_SEG   SEGMENT PARA STACK 'STACK'
            DW 64 DUP(0)
STACK_SEG   ENDS

CODE1       SEGMENT PARA PUBLIC 'CODE'
            ASSUME CS:CODE1
START:
            JMP SHORT S1            ; EB dd      short jump, 8-bit displacement
S1:
            JMP N1                  ; E9 oooo    near jump (N1 is over 127 away)
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
            MOV AX,1
N1:
            CALL FAR PTR F1         ; 9A oooo ssss  far call, offset + segment
            JMP FAR PTR F2          ; EA oooo ssss  far jump, offset + segment
CODE1       ENDS

CODE2       SEGMENT PARA PUBLIC 'CODE'
            ASSUME CS:CODE2
F1          PROC FAR
            RET
F1          ENDP
F2          PROC FAR
            MOV AX,4C00H
            INT 21H
F2          ENDP
CODE2       ENDS

            END START
