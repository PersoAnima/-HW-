; ============================================================
; SALMAIN.ASM -- module 4: main flow and the TABLE segment.
;
; TABLE is its own segment (as in the assignment), 21 rows of 16
; bytes.  Main sets DS to DGROUP and ES to TABLE, then calls the
; FILL and PRINT procedures from the other modules.
; ============================================================

.MODEL SMALL
.STACK 1024

EXTRN FILL:NEAR, PRINT:NEAR
EXTRN TABSEG:WORD

TABLE_SEG   SEGMENT PARA PUBLIC 'TABLE'
            DB 21 DUP('year summ ne ?? ')
TABLE_SEG   ENDS

.CODE
START:
            MOV AX,@DATA
            MOV DS,AX               ; DS = DGROUP (source data)
            MOV AX,TABLE_SEG
            MOV ES,AX               ; ES = TABLE segment
            MOV TABSEG,ES           ; save it for the other modules

            CALL FILL               ; near call, same _TEXT segment
            CALL PRINT

            MOV AX,4C00H
            INT 21H
END START
