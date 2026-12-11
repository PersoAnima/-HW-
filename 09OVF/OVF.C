/* OVF.C -- Turbo C 2.0 / Turbo C++ 1.0, 16-bit DOS.
 *
 * Rewrite the INT 4 (INTO) handler and use inline assembly to detect
 * signed overflow without JO/JNO.
 *
 * Why inline assembly: signed overflow is undefined behavior (UB) in C.
 * The compiler is allowed to assume it never happens and to optimize
 * the check away, so the addition is done in assembly, where the CPU
 * sets OF, and INTO transfers control to our handler when OF=1.
 *
 * Build with Turbo C:
 *     TCC OVF.C          (small model)
 * or  BCC OVF.C          (Turbo C++)
 * Run OVF.EXE in DOSBox.
 *
 * Note: this needs a 16-bit DOS C compiler.  MSVC / VS2022 produces
 * 32-bit Windows programs, where a user program cannot replace the
 * IDT entry for vector 4, so INTO cannot be redirected there.
 */

#include <dos.h>
#include <stdio.h>

/* Our INT 4 handler.  Turbo C's "interrupt" keyword saves/restores the
 * registers and ends the function with IRET.  It prints "OVF!" through
 * the BIOS teletype (INT 10H), so it does not call DOS from inside the
 * interrupt.
 */
static void interrupt ovf_isr(void)
{
    asm mov ah,0Eh
    asm mov al,'O'
    asm mov bx,0007h
    asm int 10h

    asm mov ah,0Eh
    asm mov al,'V'
    asm mov bx,0007h
    asm int 10h

    asm mov ah,0Eh
    asm mov al,'F'
    asm mov bx,0007h
    asm int 10h

    asm mov ah,0Eh
    asm mov al,'!'
    asm mov bx,0007h
    asm int 10h
}

int main(void)
{
    void interrupt (*old)(void);

    old = getvect(4);
    printf("old INT 4 vector = %04X:%04X\n", FP_SEG(old), FP_OFF(old));

    setvect(4, ovf_isr);
    printf("new INT 4 vector = %04X:%04X\n",
           FP_SEG(ovf_isr), FP_OFF(ovf_isr));

    printf("about to overflow: 7FFFh + 1, then INTO\n");

    /* 7FFFh + 1 = 8000h: OF = 1, CF = 0.
     * INTO checks OF and calls vector 4; no JO/JNO is used.
     */
    asm mov ax,7FFFh
    asm add ax,1
    asm into

    printf("\nback after INTO; OF is still 1 (IRET restored the flags)\n");

    setvect(4, old);
    printf("old INT 4 vector restored\n");
    return 0;
}
