#ifndef HISTOGRAM_H
#define HISTOGRAM_H

// input array size
#define INPUT_SIZE 128

// histogram bins for values 0 to 15
#define NUM_BINS 16

// main histogram function prototype
void histogram(const unsigned char input[INPUT_SIZE], unsigned int hist[NUM_BINS]);

#endif
