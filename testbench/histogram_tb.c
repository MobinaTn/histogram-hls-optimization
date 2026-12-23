#include <stdio.h>
#include <stdlib.h>
#include "histogram.h"

// main testbench function
int main() {
    unsigned char test_input[INPUT_SIZE];
    unsigned int test_hist[NUM_BINS];
    unsigned int expected_hist[NUM_BINS];
    unsigned int exp;
    int errors = 0;
    int i;
    int b;

    printf("   vivado hls histogram testbench starting  \n");

    // test 1: uniform distribution data (0 to 15 repeated)
    printf("[test 1] testing uniform distribution...\n");

    for (i = 0; i < INPUT_SIZE; i++) {
        test_input[i] = (unsigned char)(i % NUM_BINS);
    }

    // run histogram function
    histogram(test_input, test_hist);

    // verify results for test 1
    for (b = 0; b < NUM_BINS; b++) {
        expected_hist[b] = INPUT_SIZE / NUM_BINS;

        if (test_hist[b] != expected_hist[b]) {
            printf("  error at bin %d: expected %d, got %d\n",
                   b, expected_hist[b], test_hist[b]);
            errors++;
        }
    }

    // test 2: identical data (all values equal to 7)
    printf("[test 2] testing identical data (all 7s)...\n");

    for (i = 0; i < INPUT_SIZE; i++) {
        test_input[i] = 7;
    }

    histogram(test_input, test_hist);

    // verify results for test 2
    for (b = 0; b < NUM_BINS; b++) {
        exp = (b == 7) ? 128 : 0;

        if (test_hist[b] != exp) {
            printf("  error at bin %d: expected %d, got %d\n",
                   b, exp, test_hist[b]);
            errors++;
        }
    }

    // test 3: random data in range 0 to 15
    printf("[test 3] testing random data...\n");

    for (b = 0; b < NUM_BINS; b++) {
        expected_hist[b] = 0;
    }

    srand(12345);

    for (i = 0; i < INPUT_SIZE; i++) {
        test_input[i] = (unsigned char)(rand() % NUM_BINS);
        expected_hist[test_input[i]]++;
    }

    histogram(test_input, test_hist);

    // verify results for test 3
    for (b = 0; b < NUM_BINS; b++) {
        if (test_hist[b] != expected_hist[b]) {
            printf("  error at bin %d: expected %d, got %d\n",
                   b, expected_hist[b], test_hist[b]);
            errors++;
        }
    }

    // print final simulation summary
    if (errors == 0) {
        printf("\n>>> SUCCESS: all tests passed successfully! <<<\n");
        return 0;
    } else {
        printf("\n>>> FAIL: simulation finished with %d errors. <<<\n", errors);
        return 1;
    }
}
