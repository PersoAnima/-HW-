; ============================================================
; FIB.ASM -- Fibonacci with recursion, n = 1..100.
;
; F(0) = 0, F(1) = 1, F(n) = F(n-1) + F(n-2).
;
; F(100) = 354224848179261915075 needs 69 bits, so a result is
; kept in 5 words (80 bits, little-endian) and added with ADC.
;
; The textbook recursion F(n)=F(n-1)+F(n-2) would make about
; 2^100 calls for n=100.  A memo table is used: every F(k) is
; computed once, so the program makes about 2*n calls and the
; recursion depth is still n (100), which is what the stack
; calculation below is based on.
;
; Stack: each recursive level pushes the return address (2),
; BP (2), BX (2), SI (2), DI (2), the local n (2) and one saved
; pointer (2) = 14 bytes.  100 levels need about 1400 bytes; the
; 4 KB stack defined below leaves a wide margin.
;
; Build: MASM /l FIB.ASM;   LINK FIB.OBJ;
; ============================================================

STACK_SEG   SEGMENT PARA STACK 'STACK'
            DW 2048 DUP(0)          ; 4 KB, see the stack note above
STACK_SEG   ENDS

DATA_SEG    SEGMENT PARA PUBLIC 'DATA'
MSG_N       DB 'Please input n (1-100): $'
MSG_BAD     DB 'n must be 1-100. Try again.',13,10,'$'
MSG_F1      DB 'F($'
MSG_F2      DB ') = $'
TEN         DW 10

INBUF       DB 4,0,4 DUP(0)         ; INT 21H AH=0AH buffer
N_VAL       DW 0                    ; n entered by the user

; MEMO[k] holds F(k) as 5 words; DONE[k] = 1 when it is valid.
MEMO        DW 505 DUP(0)           ; 101 entries * 5 words
DONE        DB 101 DUP(0)

TEMP        DW 5 DUP(0)             ; working copy for decimal output
DATA_SEG    ENDS

CODE_SEG    SEGMENT PARA PUBLIC 'CODE'
            ASSUME CS:CODE_SEG, DS:DATA_SEG, SS:STACK_SEG

START:
            MOV AX,DATA_SEG
            MOV DS,AX

; Build with "MASM /DSELFTEST FIB.ASM;" to skip the keyboard input
; and run F(100) directly (used for the DEBUG session).
IFDEF SELFTEST
            MOV N_VAL,100
            JMP SHOW
ENDIF

; ---- read n and check 1..100 ----
ASK:
            LEA DX,MSG_N
            MOV AH,09H
            INT 21H
            LEA DX,INBUF
            MOV AH,0AH
            INT 21H
            MOV DL,10               ; DOS echoed the CR, add the LF
            MOV AH,02H
            INT 21H
            MOV CL,[INBUF+1]
            XOR CH,CH
            MOV SI,OFFSET INBUF+2
            CALL PARSE              ; AX = value
            CMP AX,1
            JB BAD
            CMP AX,100
            JA BAD
            MOV N_VAL,AX
            JMP SHOW
BAD:
            LEA DX,MSG_BAD
            MOV AH,09H
            INT 21H
            JMP ASK

SHOW:
            MOV AX,N_VAL
            CALL FIB                ; DX = address of MEMO[n]
            MOV SI,DX               ; keep the pointer for printing
            LEA DX,MSG_F1
            MOV AH,09H
            INT 21H
            MOV AX,N_VAL
            CALL PRINT_N
            LEA DX,MSG_F2
            MOV AH,09H
            INT 21H
            CALL PRINT_BIG          ; SI = address of the number
            MOV AX,4C00H
            INT 21H

; ------------------------------------------------------------
; FIB -- recursive Fibonacci with a memo table.
; Input : AX = n (0..100)
; Output: DX = address of MEMO[n] (5-word result)
; Uses BX = n, SI/DI = pointers, CX = word counter, AX = data.
; ------------------------------------------------------------
FIB         PROC NEAR
            PUSH BP
            MOV BP,SP
            PUSH BX
            PUSH SI
            PUSH DI
            PUSH AX                 ; local [BP-8] = n
            MOV BX,AX               ; BX = n

            CMP BYTE PTR DONE[BX],0
            JE FIB_COMPUTE
            MOV AX,BX               ; already computed: return its address
            MOV CL,10
            MUL CL
            ADD AX,OFFSET MEMO
            MOV DX,AX
            JMP FIB_RET

FIB_COMPUTE:
            CMP BX,1
            JA FIB_REC              ; n >= 2, recurse

            ; ---- base case: F(0)=0, F(1)=1 ----
            MOV AX,BX
            MOV CL,10
            MUL CL                  ; AX = n*10, one entry is 10 bytes
            ADD AX,OFFSET MEMO
            MOV DI,AX
            MOV [DI],BX             ; low word = n
            MOV BYTE PTR DONE[BX],1
            MOV DX,DI
            JMP FIB_RET

FIB_REC:
            MOV AX,[BP-8]
            DEC AX
            CALL FIB                ; F(n-1)
            PUSH DX                 ; save address of F(n-1)
            MOV AX,[BP-8]
            SUB AX,2
            CALL FIB                ; F(n-2), DX = its address
            MOV BX,DX               ; BX = address of F(n-2)
            POP SI                  ; SI = address of F(n-1)
            MOV AX,[BP-8]
            MOV CL,10
            MUL CL
            ADD AX,OFFSET MEMO
            MOV DI,AX               ; DI = address of MEMO[n]

            ; ---- MEMO[n] = MEMO[n-1] + MEMO[n-2], 5 words ----
            MOV CX,5
            CLC
FIB_ADD:
            MOV AX,[SI]
            ADC AX,[BX]             ; add with the carry of the last word
            MOV [DI],AX
            LEA SI,[SI+2]           ; next word; LEA does not touch CF
            LEA BX,[BX+2]
            LEA DI,[DI+2]
            LOOP FIB_ADD

            MOV BX,[BP-8]           ; restore n
            MOV BYTE PTR DONE[BX],1
            MOV AX,BX
            MOV CL,10
            MUL CL
            ADD AX,OFFSET MEMO
            MOV DX,AX               ; return address of MEMO[n]

FIB_RET:
            POP AX
            POP DI
            POP SI
            POP BX
            POP BP
            RET
FIB         ENDP

; ------------------------------------------------------------
; PARSE -- convert the decimal text at DS:SI (CX chars) to a number.
; Input : SI = text, CX = length
; Output: AX = value, 0 when a character is not a digit
; ------------------------------------------------------------
PARSE       PROC NEAR
            PUSH BX
            PUSH DX
            XOR AX,AX
            XOR BX,BX
PARSE_LOOP:
            CMP BX,CX
            JAE PARSE_DONE
            MOV DL,[SI+BX]
            CMP DL,'0'
            JB PARSE_BAD
            CMP DL,'9'
            JA PARSE_BAD
            SUB DL,'0'
            MOV DH,10
            MUL DH                  ; AX = AX * 10
            XOR DH,DH
            ADD AX,DX
            INC BX
            JMP PARSE_LOOP
PARSE_BAD:
            XOR AX,AX
PARSE_DONE:
            POP DX
            POP BX
            RET
PARSE       ENDP

; ------------------------------------------------------------
; PRINT_N -- print n (1..100) in decimal.
; ------------------------------------------------------------
PRINT_N     PROC NEAR
            PUSH AX
            PUSH DX
            CMP AX,100
            JNE PN_TWO
            MOV DL,'1'
            CALL PUT_CHAR
            MOV DL,'0'
            CALL PUT_CHAR
            MOV DL,'0'
            CALL PUT_CHAR
            JMP PN_END
PN_TWO:
            AAM                     ; AH = tens, AL = ones
            PUSH AX
            CMP AH,0
            JE PN_ONES
            MOV DL,AH
            ADD DL,'0'
            CALL PUT_CHAR
PN_ONES:
            POP AX
            MOV DL,AL
            ADD DL,'0'
            CALL PUT_CHAR
PN_END:
            POP DX
            POP AX
            RET
PRINT_N     ENDP

; ------------------------------------------------------------
; PUT_CHAR -- print DL.
; ------------------------------------------------------------
PUT_CHAR    PROC NEAR
            PUSH AX
            PUSH DX
            MOV AH,02H
            INT 21H
            POP DX
            POP AX
            RET
PUT_CHAR    ENDP

; ------------------------------------------------------------
; PRINT_BIG -- print the 5-word number at DS:SI in decimal.
; The number is copied to TEMP, then divided by 10 repeatedly;
; each remainder is one decimal digit.  Digits come out least
; significant first, so they are pushed and popped in reverse.
; ------------------------------------------------------------
PRINT_BIG   PROC NEAR
            PUSH AX
            PUSH BX
            PUSH CX
            PUSH DX
            PUSH DI
            PUSH SI

            MOV DI,OFFSET TEMP
            MOV CX,5
PB_COPY:
            MOV AX,[SI]
            MOV [DI],AX
            ADD SI,2                ; words are two bytes apart
            ADD DI,2
            LOOP PB_COPY

            MOV BX,0                ; BX = number of digits
PB_LOOP:
            ; ---- is TEMP zero? ----
            MOV DI,OFFSET TEMP
            MOV CX,5
            MOV AX,0
PB_CHECK:
            OR AX,[DI]
            ADD DI,2
            LOOP PB_CHECK
            OR AX,AX
            JZ PB_DONE

            ; ---- TEMP = TEMP / 10, DX = remainder ----
            MOV DX,0
            MOV DI,OFFSET TEMP+8    ; most significant word
            MOV CX,5
PB_DIV:
            MOV AX,[DI]
            DIV TEN                 ; DX:AX / 10
            MOV [DI],AX
            DEC DI
            DEC DI
            LOOP PB_DIV

            PUSH DX                 ; save this digit
            INC BX
            JMP PB_LOOP

PB_DONE:
            CMP BX,0
            JNE PB_PRINT
            MOV DL,'0'              ; the number itself is zero
            CALL PUT_CHAR
            JMP PB_EXIT
PB_PRINT:
            POP DX
            ADD DL,'0'
            CALL PUT_CHAR
            DEC BX
            JNZ PB_PRINT

PB_EXIT:
            POP SI
            POP DI
            POP DX
            POP CX
            POP BX
            POP AX
            RET
PRINT_BIG   ENDP

CODE_SEG    ENDS
            END START
