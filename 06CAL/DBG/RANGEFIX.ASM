; RANGEFIX.ASM -- the same loop after fixing the out-of-range jump.
; A conditional jump is short (2 bytes, -128..+127).  When the loop
; body grows, invert the condition and use a near JMP (3 bytes,
; 16-bit offset) for the long distance.
; Build: MASM RANGEFIX.ASM;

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
    JZ DONE               ; opposite condition, short jump out of the loop
    JMP AGAIN             ; near jump back over the long body
DONE:
    MOV AX,4C00H
    INT 21H
END START
