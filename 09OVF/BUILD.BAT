@echo off
rem Build the 16-bit DOS overflow-handler demo.
..\Masm50\MASM /l OVF.ASM;
..\Masm50\LINK OVF.OBJ;
