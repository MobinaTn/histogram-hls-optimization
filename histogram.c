#include "histogram.h"

// solution 4: loop unrolling x4 + array partition + pipelining
void histogram(const unsigned char input[INPUT_SIZE], unsigned int hist[NUM_BINS]) {
    #pragma HLS ARRAY_PARTITION variable=hist complete dim=1

    init_loop: for (int i = 0; i < NUM_BINS; i++) {
        #pragma HLS UNROLL factor=4
        hist[i] = 0;
    }

    calc_loop: for (int j = 0; j < INPUT_SIZE; j++) {
        #pragma HLS UNROLL factor=4
        #pragma HLS PIPELINE II=1
        unsigned char val = input[j];
        if (val < NUM_BINS) {
            hist[val] = hist[val] + 1;
        }
    }
}
