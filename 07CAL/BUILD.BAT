@echo off
rem Build the four modules and link them into one DOS program.
rem /l writes a listing with the machine code of every instruction.
..\Masm50\MASM /l CALDATA.ASM;
..\Masm50\MASM /l CALCALC.ASM;
..\Masm50\MASM /l CALIO.ASM;
..\Masm50\MASM /l CALMAIN.ASM;
..\Masm50\LINK CALMAIN+CALIO+CALCALC+CALDATA,CALENDAR.EXE;
