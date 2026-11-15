/* FIB.C -- recursive Fibonacci for n = 1..100, C version used for
 * the disassembly comparison required by assignment 5.
 *
 * F(100) = 354224848179261915075 does not fit in 64 bits, so a
 * result is an array of 5 unsigned shorts (80 bits, little-endian),
 * exactly like MEMO in FIB.ASM.  fib() recurses and uses a memo
 * table so every F(k) is computed once; the recursion depth is n.
 *
 * Build with BUILDC.CMD:
 *   cl /Od /FAcs ...  -> FIBC.COD (source + assembly)
 *   dumpbin /DISASM   -> FIBC.DIS (annotated in this folder)
 */

#include <stdio.h>

#define WORDS 5
#define MAXN  100

static unsigned short memo[MAXN + 1][WORDS];
static unsigned char  done[MAXN + 1];

/* out = a + b, 5 words, with the carry propagated to the next word. */
static void add_big(const unsigned short *a, const unsigned short *b,
                    unsigned short *out)
{
    unsigned carry = 0;
    int i;

    for (i = 0; i < WORDS; ++i) {
        unsigned sum = (unsigned)a[i] + (unsigned)b[i] + carry;
        out[i] = (unsigned short)(sum & 0xFFFFu);
        carry = sum >> 16;
    }
}

/* Recursive Fibonacci with memoization.  Returns memo[n]. */
static unsigned short *fib(int n)
{
    unsigned short *a;
    unsigned short *b;

    if (done[n])
        return memo[n];
    if (n <= 1) {
        memo[n][0] = (unsigned short)n;
        done[n] = 1;
        return memo[n];
    }
    a = fib(n - 1);
    b = fib(n - 2);
    add_big(a, b, memo[n]);
    done[n] = 1;
    return memo[n];
}

/* Print the 5-word number in decimal: divide by 10 repeatedly and
 * collect the remainders, then print them in reverse order. */
static void print_big(const unsigned short *v)
{
    unsigned short t[WORDS];
    unsigned char  digits[32];
    int i;
    int count = 0;

    for (i = 0; i < WORDS; ++i)
        t[i] = v[i];

    for (;;) {
        unsigned rem = 0;
        int zero = 1;

        for (i = WORDS - 1; i >= 0; --i) {
            unsigned cur = (rem << 16) | t[i];
            t[i] = (unsigned short)(cur / 10);
            rem = cur % 10;
        }
        digits[count++] = (unsigned char)rem;

        for (i = 0; i < WORDS; ++i)
            if (t[i] != 0) {
                zero = 0;
                break;
            }
        if (zero)
            break;
    }
    while (count > 0)
        putchar('0' + digits[--count]);
}

int main(void)
{
    int n;

    printf("Please input n (1-100): ");
    if (scanf("%d", &n) != 1)
        return 1;
    while (n < 1 || n > 100) {
        printf("n must be 1-100. Try again.\n");
        printf("Please input n (1-100): ");
        if (scanf("%d", &n) != 1)
            return 1;
    }

    printf("F(%d) = ", n);
    print_big(fib(n));
    printf("\n");
    return 0;
}
