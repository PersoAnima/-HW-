@echo off
rem Assemble the four modules and link them into one DOS program.
..\Masm50\MASM /l SALDATA.ASM;
..\Masm50\MASM /l SALFILL.ASM;
..\Masm50\MASM /l SALPRINT.ASM;
..\Masm50\MASM /l SALMAIN.ASM;
..\Masm50\LINK SALMAIN+SALFILL+SALPRINT+SALDATA,SALARY.EXE;
