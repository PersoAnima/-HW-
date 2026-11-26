; ============================================================
; CALDATA.ASM -- module 1: data only.
;
; All strings, tables and shared variables live here.  The other
; modules declare them with EXTRN and LINK puts them in DGROUP.
; ============================================================

.MODEL SMALL

.DATA
PUBLIC YEAR, MONTH, FIRST_DOW, DAYS, INBUF
PUBLIC MSG_YEAR, MSG_MONTH, MSG_BADYEAR, MSG_BADMON
PUBLIC WEEK_HEAD, BLANK3, CRLF
PUBLIC MONTH_TAB

YEAR        DW 0                    ; year entered by the user
MONTH       DW 0                    ; month entered by the user
FIRST_DOW   DW 0                    ; weekday of day 1, 0 = Sunday
DAYS        DW 0                    ; days in the month
INBUF       DB 6,0,6 DUP(0)         ; input buffer for READ_LINE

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

END
