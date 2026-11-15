; ============================================================
; CALENDAR.ASM
; Print the calendar of a given month for years 1900-2099.
;
; Segment layout
;   STACK_SEG : program stack
;   DATA_SEG  : prompts, month names, input buffer, globals
;   CALC_SEG  : date arithmetic (far procedures, stack parameters)
;   MAIN_SEG  : keyboard input and screen output
;
; Parameter passing styles used in this program
;   registers    : IS_LEAP          year in AX, result in AX
;   stack        : FIRST_WEEKDAY    year/month pushed, RET 4
;                  DAYS_IN_MONTH    year/month pushed, RET 4
;   data segment : PRINT_CALENDAR   reads YEAR/MONTH/FIRST_DOW/DAYS
;
; Build: MASM CALENDAR.ASM;   LINK CALENDAR.OBJ;
; ============================================================

STACK_SEG   SEGMENT PARA STACK 'STACK'
            DW 128 DUP(0)
STACK_SEG   ENDS

DATA_SEG    SEGMENT PARA PUBLIC 'DATA'
YEAR        DW 0                    ; year entered by the user
MONTH       DW 0                    ; month entered by the user
FIRST_DOW   DW 0                    ; weekday of day 1, 0 = Sunday
DAYS        DW 0                    ; number of days in the month
INBUF       DB 6,0,6 DUP(0)         ; INT 21H AH=0AH input buffer

MSG_YEAR    DB 'Please input year (1900-2099): $'
MSG_MONTH   DB 'Please input month (1-12): $'
MSG_BADYEAR DB 'Year must be 1900-2099. Try again.',13,10,'$'
MSG_BADMON  DB 'Month must be 1-12. Try again.',13,10,'$'
WEEK_HEAD   DB 'Su Mo Tu We Th Fr Sa$'
BLANK3      DB '   $'
CRLF        DB 13,10,'$'

MONTH_TAB   DW M01,M02,M03,M04,M05,M06,M07,M08,M09,M10,M11,M12
M01         DB 'January$'
M02         DB 'February$'
M03         DB 'March$'
M04         DB 'April$'
M05         DB 'May$'
M06         DB 'June$'
M07         DB 'July$'
M08         DB 'August$'
M09         DB 'September$'
M10         DB 'October$'
M11         DB 'November$'
M12         DB 'December$'
DATA_SEG    ENDS

; ============================================================
; CALC_SEG -- calculations.  These procedures are FAR, so the
; calls from MAIN_SEG are inter-segment calls (9A offset seg).
; ============================================================
CALC_SEG    SEGMENT PARA PUBLIC 'CODE'
            ASSUME CS:CALC_SEG
            PUBLIC FIRST_WEEKDAY, DAYS_IN_MONTH

; ------------------------------------------------------------
; IS_LEAP -- parameter in a register (AX), result in AX.
; AX = 1 when the year is a leap year, 0 otherwise.
; A year is leap when divisible by 4, except centuries that are
; not divisible by 400 (1900 is not leap, 2000 is leap).
; ------------------------------------------------------------
IS_LEAP     PROC NEAR
            PUSH BX
            PUSH CX
            PUSH DX
            MOV BX,AX               ; BX = year
            MOV AX,BX
            XOR DX,DX
            MOV CX,4
            DIV CX                  ; DX = year mod 4
            TEST DX,DX
            JNZ IL_NO               ; not divisible by 4 -> common year
            MOV AX,BX
            XOR DX,DX
            MOV CX,100
            DIV CX                  ; DX = year mod 100
            TEST DX,DX
            JNZ IL_YES              ; 4 divides but 100 does not -> leap
            MOV AX,BX
            XOR DX,DX
            MOV CX,400
            DIV CX                  ; DX = year mod 400
            TEST DX,DX
            JZ IL_YES               ; 400 divides -> leap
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
; DAYS_IN_MONTH -- parameters on the stack.
; A FAR call pushes the return offset AND the return segment, so
; the first argument is at [BP+6], the second at [BP+8].
; Stack: [BP+8] = year, [BP+6] = month (month pushed last).
; Output: AX = 28/29/30/31.  RET 4 removes both arguments.
; ------------------------------------------------------------
DAYS_IN_MONTH PROC FAR
            PUSH BP
            MOV BP,SP
            PUSH BX
            PUSH SI
            MOV SI,[BP+6]           ; SI = month
            MOV BX,[BP+8]           ; BX = year
            CMP SI,2
            JE DIM_FEB
            MOV AX,31               ; assume a 31-day month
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
            CALL IS_LEAP            ; register parameter: year in AX
            MOV DX,AX               ; keep the leap flag in DL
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
; FIRST_WEEKDAY -- parameters on the stack (Zeller's congruence).
; FAR call: [BP+8] = year, [BP+6] = month.
; Output: AX = 0..6 for Sunday..Saturday (weekday of day 1).
;
;   h = (q + 13(m+1)/5 + K + K/4 + J/4 + 5J) mod 7
;   q = 1 (the first day), K = year mod 100, J = year / 100,
;   January and February are treated as months 13 and 14 of the
;   previous year.  h = 0 means Saturday, so 6 is added to make
;   0 mean Sunday.
; ------------------------------------------------------------
FIRST_WEEKDAY PROC FAR
            PUSH BP
            MOV BP,SP
            PUSH BX
            PUSH CX
            PUSH DX
            PUSH SI
            PUSH DI
            MOV AX,[BP+8]           ; AX = year
            MOV CX,[BP+6]           ; CX = month
            CMP CX,3
            JAE FW_MONTH_OK
            ADD CX,12               ; January -> 13, February -> 14
            DEC AX                  ; of the previous year
FW_MONTH_OK:
            XOR DX,DX
            MOV BX,100
            DIV BX                  ; AX = J = year/100, DX = K = year%100
            MOV DI,AX               ; DI = J
            MOV SI,DX               ; SI = K
            MOV AX,CX
            INC AX
            MOV BX,13
            MUL BX                  ; AX = 13*(month+1)
            MOV BX,5
            XOR DX,DX
            DIV BX                  ; AX = 13*(month+1)/5
            MOV CX,AX               ; CX = that term
            ADD CX,SI               ; + K
            MOV AX,SI
            XOR DX,DX
            MOV BX,4
            DIV BX                  ; AX = K/4
            ADD CX,AX
            MOV AX,DI
            XOR DX,DX
            DIV BX                  ; AX = J/4  (BX is still 4)
            ADD CX,AX
            MOV AX,DI
            MOV BX,5
            MUL BX                  ; AX = 5*J
            ADD CX,AX
            INC CX                  ; + q, the day of the month (1)
            MOV AX,CX
            XOR DX,DX
            MOV BX,7
            DIV BX                  ; DX = h, 0 = Saturday
            MOV AX,DX
            ADD AX,6                ; shift so that 0 = Sunday
            XOR DX,DX
            DIV BX
            MOV AX,DX               ; AX = 0..6, Sunday..Saturday
            POP DI
            POP SI
            POP DX
            POP CX
            POP BX
            POP BP
            RET 4
FIRST_WEEKDAY ENDP
CALC_SEG    ENDS

; ============================================================
; MAIN_SEG -- input, output and the top-level flow.
; ============================================================
MAIN_SEG    SEGMENT PARA PUBLIC 'CODE'
            ASSUME CS:MAIN_SEG, DS:DATA_SEG, SS:STACK_SEG
; FIRST_WEEKDAY and DAYS_IN_MONTH are defined in CALC_SEG of this
; same module, so no EXTRN is needed; they are declared FAR there,
; which makes the calls below inter-segment calls.

START:
            MOV AX,DATA_SEG
            MOV DS,AX

; Build with "MASM /DSELFTEST CALENDAR.ASM;" to skip the keyboard
; input and check the printing path with a fixed year and month.
IFDEF SELFTEST
            MOV YEAR,2026
            MOV MONTH,11
            JMP SHOW
ENDIF

; ---- read the year, repeat until it is in 1900..2099 ----
ASK_YEAR:
            LEA DX,MSG_YEAR
            CALL READ_NUMBER        ; register parameter: prompt in DX
            CMP AX,1900
            JB BAD_YEAR
            CMP AX,2099
            JA BAD_YEAR
            MOV YEAR,AX
            JMP ASK_MONTH
BAD_YEAR:
            LEA DX,MSG_BADYEAR
            CALL PRINT_STR
            JMP ASK_YEAR

; ---- read the month, repeat until it is in 1..12 ----
ASK_MONTH:
            LEA DX,MSG_MONTH
            CALL READ_NUMBER
            CMP AX,1
            JB BAD_MONTH
            CMP AX,12
            JA BAD_MONTH
            MOV MONTH,AX
            JMP SHOW
BAD_MONTH:
            LEA DX,MSG_BADMON
            CALL PRINT_STR
            JMP ASK_MONTH

; ---- calculate and print ----
SHOW:
            PUSH YEAR
            PUSH MONTH
            CALL DAYS_IN_MONTH      ; far call, arguments on the stack
            MOV DAYS,AX             ; RET 4 removed the arguments
            PUSH YEAR
            PUSH MONTH
            CALL FIRST_WEEKDAY      ; far call, arguments on the stack
            MOV FIRST_DOW,AX

            MOV AX,YEAR
            CALL PRINT_YEAR
            MOV DL,' '
            CALL PUT_CHAR
            CALL PRINT_MONTH_NAME   ; month comes from the data segment
            CALL PRINT_CRLF
            LEA DX,WEEK_HEAD
            CALL PRINT_STR
            CALL PRINT_CRLF
            CALL PRINT_CALENDAR     ; parameters in the data segment
            MOV AX,4C00H
            INT 21H

; ------------------------------------------------------------
; READ_NUMBER -- print the prompt whose offset is in DX, read one
; line, and convert it to a number.  Register parameters: DX in,
; AX out.  DS:SI and CX are used to pass the text to PARSE_DEC.
; ------------------------------------------------------------
READ_NUMBER PROC NEAR
            PUSH DX
            PUSH SI
            CALL PRINT_STR          ; show the prompt
            CALL READ_LINE          ; CX = number of characters
            MOV SI,OFFSET INBUF+2
            CALL PARSE_DEC          ; register parameters: SI and CX
            POP SI
            POP DX
            RET
READ_NUMBER ENDP

; ------------------------------------------------------------
; READ_LINE -- read one line into INBUF with INT 21H AH=08H and
; echo the characters ourselves.  AH=0AH echoes through the console,
; which breaks when stdin is redirected; AH=08H plus our own echo
; works both from the keyboard and from a redirected file.
; Output: CX = number of characters (without CR/LF).
; A LF right after CR (redirected input) is skipped, and backspace
; erases the previous character.
; ------------------------------------------------------------
READ_LINE   PROC NEAR
            PUSH AX
            PUSH BX
            PUSH DX
            XOR BX,BX               ; BX = characters stored
RL_LOOP:
            MOV AH,08H
            INT 21H
            CMP AL,10
            JE RL_LOOP              ; skip the LF of a CR/LF pair
            CMP AL,13
            JE RL_DONE
            CMP AL,8
            JE RL_BACK
            CMP BX,5                ; INBUF holds at most 5 characters
            JAE RL_ECHO
            MOV [INBUF+BX+2],AL
            INC BX
RL_ECHO:
            MOV DL,AL
            MOV AH,02H
            INT 21H
            JMP RL_LOOP
RL_BACK:
            CMP BX,0
            JE RL_LOOP
            DEC BX
            MOV DL,8
            MOV AH,02H
            INT 21H
            MOV DL,' '
            MOV AH,02H
            INT 21H
            MOV DL,8
            MOV AH,02H
            INT 21H
            JMP RL_LOOP
RL_DONE:
            MOV [INBUF+1],BL
            MOV CL,BL
            XOR CH,CH
            MOV DL,13               ; CR + LF: AH=08H echoes nothing, so
            MOV AH,02H              ; finish the line ourselves
            INT 21H
            MOV DL,10
            MOV AH,02H
            INT 21H
            POP DX
            POP BX
            POP AX
            RET
READ_LINE   ENDP

; ------------------------------------------------------------
; PARSE_DEC -- convert a decimal string to a number.
; Input : SI = address of the text, CX = number of characters.
; Output: AX = value, or 0 when a character is not a digit.
; AX = AX*10 + digit is done with MUL and ADD.
; ------------------------------------------------------------
PARSE_DEC   PROC NEAR
            PUSH BX
            PUSH DX
            XOR AX,AX
            XOR BX,BX               ; BX = index into the text
PD_LOOP:
            CMP BX,CX
            JAE PD_DONE             ; all characters consumed
            MOV DL,[SI+BX]
            CMP DL,'0'
            JB PD_BAD
            CMP DL,'9'
            JA PD_BAD
            SUB DL,'0'              ; ASCII digit -> value 0..9
            MOV DH,10
            MUL DH                  ; AX = AX * 10
            XOR DH,DH
            ADD AX,DX               ; + digit
            INC BX
            JMP PD_LOOP
PD_BAD:
            XOR AX,AX               ; an empty or invalid line gives 0
PD_DONE:
            POP DX
            POP BX
            RET
PARSE_DEC   ENDP

; ------------------------------------------------------------
; PRINT_STR -- print the $-terminated string at DS:DX.
; ------------------------------------------------------------
PRINT_STR   PROC NEAR
            PUSH AX
            PUSH DX
            MOV AH,09H
            INT 21H
            POP DX
            POP AX
            RET
PRINT_STR   ENDP

; ------------------------------------------------------------
; PUT_CHAR -- print the character in DL (INT 21H AH=02H).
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
; PRINT_CRLF -- print CR and LF.
; ------------------------------------------------------------
PRINT_CRLF  PROC NEAR
            PUSH DX
            MOV DL,13
            CALL PUT_CHAR
            MOV DL,10
            CALL PUT_CHAR
            POP DX
            RET
PRINT_CRLF  ENDP

; ------------------------------------------------------------
; PUT_DIGIT -- print the digit in AL (0..9) as a character.
; ------------------------------------------------------------
PUT_DIGIT   PROC NEAR
            PUSH AX
            PUSH DX
            ADD AL,'0'
            MOV DL,AL
            CALL PUT_CHAR
            POP DX
            POP AX
            RET
PUT_DIGIT   ENDP

; ------------------------------------------------------------
; PRINT_NUM -- print AL (0..99) in decimal.
; AAM splits AL into AH = tens and AL = ones; the leading zero
; is suppressed when AH is 0.
; ------------------------------------------------------------
PRINT_NUM   PROC NEAR
            PUSH AX
            PUSH DX
            AAM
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
            POP DX
            POP AX
            RET
PRINT_NUM   ENDP

; ------------------------------------------------------------
; PRINT_YEAR -- print YEAR (1900..2099) as four digits.
; DIV by 1000, 100 and 10 leaves each digit in AX; the remainder
; is kept in DX for the next division.
; ------------------------------------------------------------
PRINT_YEAR  PROC NEAR
            PUSH AX
            PUSH BX
            PUSH CX
            PUSH DX
            MOV AX,YEAR
            MOV CX,1000
            XOR DX,DX
            DIV CX                  ; AX = thousands, DX = remainder
            MOV BX,DX
            CALL PUT_DIGIT
            MOV AX,BX
            MOV CX,100
            XOR DX,DX
            DIV CX                  ; AX = hundreds
            MOV BX,DX
            CALL PUT_DIGIT
            MOV AX,BX
            MOV CX,10
            XOR DX,DX
            DIV CX                  ; AX = tens
            MOV BX,DX
            CALL PUT_DIGIT
            MOV AX,BX
            CALL PUT_DIGIT          ; ones
            POP DX
            POP CX
            POP BX
            POP AX
            RET
PRINT_YEAR  ENDP

; ------------------------------------------------------------
; PRINT_MONTH_NAME -- print the name of MONTH.  The offset is
; taken from MONTH_TAB, so the parameter travels through the
; data segment.
; ------------------------------------------------------------
PRINT_MONTH_NAME PROC NEAR
            PUSH AX
            PUSH BX
            PUSH DX
            MOV BX,MONTH
            DEC BX
            SHL BX,1                ; word offsets: index * 2
            MOV DX,MONTH_TAB[BX]
            CALL PRINT_STR
            POP DX
            POP BX
            POP AX
            RET
PRINT_MONTH_NAME ENDP

; ------------------------------------------------------------
; PRINT_CALENDAR -- print the day grid.
; Parameters come from the data segment: FIRST_DOW (0 = Sunday)
; and DAYS.  Every cell is three characters wide: a two-digit field
; right-aligned plus one space, so the columns line up under the
; "Su Mo Tu We Th Fr Sa" header.  A CR/LF is printed after Saturday,
; which is when (FIRST_DOW + day) mod 7 is 0.
; ------------------------------------------------------------
PRINT_CALENDAR PROC NEAR
            PUSH AX
            PUSH BX
            PUSH CX
            PUSH DX
            PUSH SI
            MOV CX,FIRST_DOW
            JCXZ PC_FIRST_DAY       ; LOOP with CX=0 would run 65536 times
PC_BLANK:
            LEA DX,BLANK3
            CALL PRINT_STR
            LOOP PC_BLANK
PC_FIRST_DAY:
            MOV SI,1
PC_DAY:
            CMP SI,10               ; pad one-digit days to a 2-char field
            JAE PC_TWO_DIGIT
            MOV DL,' '
            CALL PUT_CHAR
PC_TWO_DIGIT:
            MOV AX,SI
            CALL PRINT_NUM
            MOV DL,' '
            CALL PUT_CHAR
            MOV AX,FIRST_DOW
            ADD AX,SI
            XOR DX,DX
            MOV CX,7
            DIV CX                  ; DX = 0 -> this day is Saturday
            TEST DX,DX
            JNZ PC_NEXT
            CALL PRINT_CRLF
PC_NEXT:
            INC SI
            CMP SI,DAYS
            JBE PC_DAY
            MOV AX,FIRST_DOW
            ADD AX,DAYS
            XOR DX,DX
            MOV CX,7
            DIV CX                  ; end the last line unless it is complete
            TEST DX,DX
            JZ PC_DONE
            CALL PRINT_CRLF
PC_DONE:
            POP SI
            POP DX
            POP CX
            POP BX
            POP AX
            RET
PRINT_CALENDAR ENDP

MAIN_SEG    ENDS
            END START
