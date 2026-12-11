; ============================================================
; SALDATA.ASM -- module 1: the source data of 21 years.
;
; YEARS  : 21 strings of 4 characters (year)
; INCOME : 21 dwords (income in thousand dollars)
; EMP    : 21 words (number of employees)
; TABSEG : the TABLE segment value, filled in by SALMAIN
;
; All symbols are PUBLIC so the other modules can use EXTRN.
; ============================================================

.MODEL SMALL

.DATA
PUBLIC YEARS, INCOME, EMP, TABSEG

YEARS   DB '1975','1976','1977','1978','1979','1980','1981','1982','1983'
        DB '1984','1985','1986','1987','1988','1989','1990','1991','1992'
        DB '1993','1994','1995'

INCOME  DD 16,22,382,1356,2390,8000,16000,24486,50065,97479,140417,197514
        DD 345980,590827,803530,1183000,1843000,2759000,3753000,4649000,5937000

EMP     DW 3,7,9,13,28,38,130,220,476,778,1001,1442,2258,2793,4037,5635,8226
        DW 11542,14430,15257,17800

TABSEG  DW 0

END
