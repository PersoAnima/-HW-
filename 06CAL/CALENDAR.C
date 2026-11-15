/* CALENDAR.C -- C version of the calendar program, used for the
 * disassembly comparison required by assignment 6.
 *
 * The output format is identical to CALENDAR.ASM:
 *   - the two prompts and the typed values,
 *   - "<year> <month name>",
 *   - the weekday header and the day grid, each day followed by a
 *     space and a newline after Saturday.
 *
 * Build with BUILDC.CMD (Visual Studio 2022 x86):
 *   cl /Od /FAcs ...  -> CALENDARC.COD (source + assembly)
 *   dumpbin /DISASM   -> CALENDARC.DIS (annotated in this folder)
 */

#include <stdio.h>

static const char *MONTH_NAMES[12] = {
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December"
};

/* A year is leap when divisible by 4, except centuries that are not
 * divisible by 400: 1900 is not leap, 2000 is leap. */
static int is_leap(int year)
{
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
}

static int days_in_month(int year, int month)
{
    static const int days[12] = {31, 28, 31, 30, 31, 30,
                                 31, 31, 30, 31, 30, 31};
    if (month == 2 && is_leap(year))
        return 29;
    return days[month - 1];
}

/* Zeller's congruence for day 1 of the month; 0 = Sunday.
 * January and February are treated as months 13 and 14 of the
 * previous year, exactly as in CALENDAR.ASM. */
static int first_weekday(int year, int month)
{
    int k, j, h;

    if (month < 3) {
        month += 12;
        year -= 1;
    }
    k = year % 100;
    j = year / 100;
    h = (1 + (13 * (month + 1)) / 5 + k + k / 4 + j / 4 + 5 * j) % 7;
    return (h + 6) % 7;
}

static void print_calendar(int year, int month)
{
    int dow = first_weekday(year, month);
    int days = days_in_month(year, month);
    int day;

    printf("%d %s\n", year, MONTH_NAMES[month - 1]);
    printf("Su Mo Tu We Th Fr Sa\n");

    for (day = 0; day < dow; ++day)
        printf("   ");

    for (day = 1; day <= days; ++day) {
        printf("%2d ", day);        /* 3-character cell: 2 digits + space */
        if ((dow + day) % 7 == 0)
            printf("\n");
    }
    if ((dow + days) % 7 != 0)
        printf("\n");
}

int main(void)
{
    int year, month;

    printf("Please input year (1900-2099): ");
    if (scanf("%d", &year) != 1)
        return 1;
    while (year < 1900 || year > 2099) {
        printf("Year must be 1900-2099. Try again.\n");
        printf("Please input year (1900-2099): ");
        if (scanf("%d", &year) != 1)
            return 1;
    }

    printf("Please input month (1-12): ");
    if (scanf("%d", &month) != 1)
        return 1;
    while (month < 1 || month > 12) {
        printf("Month must be 1-12. Try again.\n");
        printf("Please input month (1-12): ");
        if (scanf("%d", &month) != 1)
            return 1;
    }

    print_calendar(year, month);
    return 0;
}
