; RANGETEST.ASM -- a conditional jump that is farther than 127 bytes.
; MASM 5.0 rejects it with A2075 "Jump destination too far", which
; is the jump-distance limit mentioned in the assignment.
; Build: MASM RANGETEST.ASM;

.MODEL SMALL
.STACK 100H
.CODE
START:
    MOV CX,200
AGAIN:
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
    JNZ AGAIN
    MOV AX,4C00H
    INT 21H
END START
