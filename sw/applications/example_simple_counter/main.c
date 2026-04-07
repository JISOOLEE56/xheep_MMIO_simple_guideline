#include <stdint.h>
#include <stdio.h>

#define COUNTER_BASE 0x300C0000

#define COUNTER_CTRL   (*(volatile uint32_t*)(COUNTER_BASE + 0x00))
#define COUNTER_STATUS (*(volatile uint32_t*)(COUNTER_BASE + 0x04))
#define COUNTER_TARGET (*(volatile uint32_t*)(COUNTER_BASE + 0x08))
#define COUNTER_VALUE  (*(volatile uint32_t*)(COUNTER_BASE + 0x0C))

int main()
{
    printf("Counter test start\n");

    //--------------------------------
    // config
    //--------------------------------
    uint32_t target = 23;
    COUNTER_TARGET = target;

    //--------------------------------
    // start (pulse)
    //--------------------------------
    COUNTER_CTRL = 1;
    COUNTER_CTRL = 0;

    //--------------------------------
    // wait done
    //--------------------------------
    while (!(COUNTER_STATUS & 0x1));

    //--------------------------------
    // read result
    //--------------------------------
    uint32_t result = COUNTER_VALUE;

    printf("Result = %u\n", result);

    //--------------------------------
    // check
    //--------------------------------
    if (result == target)
        printf("TEST PASSED\n");
    else
        printf("TEST FAILED (expected %u)\n", target);

    return 0;
}