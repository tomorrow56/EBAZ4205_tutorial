#pragma once
#include "xtime_l.h"
#include "sleep.h"
static inline unsigned long timer_now(void) {
    XTime t;
    XTime_GetTime(&t);
    return (unsigned long)(t / (COUNTS_PER_SECOND / 1000U));
}
static inline void timer_sleep(unsigned ms) { usleep(ms*1000U); }
