#include <stdio.h>
#include <math.h>
#include <stdlib.h>
#include "cuda_runtime.h"
#include "device_launch_parameters.h"


__global__ void bitonicSort(int* A, int nmOfStep, int nmOfStage, int typeOfSort)
{
    int i = threadIdx.x + (blockDim.x * blockIdx.x);

    if (typeOfSort == 1) {
        if (i % (int)ceil(pow(2, nmOfStep - nmOfStage + 1)) < (int)ceil(pow(2, nmOfStep - nmOfStage))) {
            if (i / (int)ceil(pow(2, nmOfStep)) % 2 == 0) {
                if (A[i] > A[i + (int)ceil(pow(2, nmOfStep - nmOfStage))]) {
                    int temp = A[i];
                    A[i] = A[i + (int)ceil(pow(2, nmOfStep - nmOfStage))];
                    A[i + (int)ceil(pow(2, nmOfStep - nmOfStage))] = temp;
                }
            }
            else {
                if (A[i] < A[i + (int)ceil(pow(2, nmOfStep - nmOfStage))]) {
                    int temp = A[i];
                    A[i] = A[i + (int)ceil(pow(2, nmOfStep - nmOfStage))];
                    A[i + (int)ceil(pow(2, nmOfStep - nmOfStage))] = temp;
                }
            }
        }
    }

    else if(typeOfSort == 0) {
        if (i % (int)ceil(pow(2, nmOfStep - nmOfStage + 1)) < (int)ceil(pow(2, nmOfStep - nmOfStage))) {
            if (i / (int)ceil(pow(2, nmOfStep)) % 2 == 0) {
                if (A[i] < A[i + (int)ceil(pow(2, nmOfStep - nmOfStage))]) {
                    int temp = A[i];
                    A[i] = A[i + (int)ceil(pow(2, nmOfStep - nmOfStage))];
                    A[i + (int)ceil(pow(2, nmOfStep - nmOfStage))] = temp;
                }
            }
            else {
                if (A[i] > A[i + (int)ceil(pow(2, nmOfStep - nmOfStage))]) {
                    int temp = A[i];
                    A[i] = A[i + (int)ceil(pow(2, nmOfStep - nmOfStage))];
                    A[i + (int)ceil(pow(2, nmOfStep - nmOfStage))] = temp;
                }
            }
        }
    }
    

}

#define ThreadsPerBlock 256

int main() {
    int* array;
    int* d_array;
    int N;
    int choice;
    do {
        printf("Enter array size: ");
        scanf("%d", &N);
        if (N == 1)
            printf("it's only one number no need to sort\n ");
        else if (N < 1)
            printf("invalid size please enter a number greater than 1\n");
    } while (N < 2);

    do {
        printf("Enter 1 for ascending or 0 for decending sort: ");
        scanf("%d", &choice);
        if (choice != 1 && choice != 0)
            printf("Invalid input please enter 0 or 1\n");
        
    }

     while (choice != 1 && choice != 0);
    
    int nb = N;
    int size = nb * sizeof(int);
    array = (int*)malloc(size);

    if (!array) {
        printf("malloc failed\n");
        return 1;
    }

    int choice2;
    do {
        printf("Enter 1 for random numbers or 2 to manually enter the array: ");
        scanf("%d", &choice2);
        if (choice2 != 1 && choice2 != 2)
            printf("Invalid input please enter 1 or 2\n");

    } while (choice2 != 1 && choice2 != 2);

    if (choice2 == 1) {
        for (int i = 0; i < N; i++) {
            array[i] = rand()%100;
        }
    }
    else {
        printf("Enter %d numbers: \n", N);
        for (int i = 0; i < N; i++) {
            printf("Element %d: ", i);
            scanf("%d", &array[i]);
        }
    }

    if (log2(nb) != floor(log2(nb))) {
        int temp = nb;
        int i = (int)ceil(log2(nb));
        nb = (int)pow(2, i);
        int j = nb - temp;

        int* temp2 = (int*)realloc(array, nb * sizeof(int));
        if (temp2 == NULL) {
            printf("Realloc failed");
            exit(1);
        }
        array = temp2;

        for (int k = 0; k < j; k++) {
            if (choice == 1)      
                array[temp + k] = INT_MAX;
            else if (choice == 0) 
                array[temp + k] = INT_MIN;
        }
        size = nb * sizeof(int);
    }

    printf("Array Data: ");
    for (int i = 0; i < N; i++) {
        printf("%d ", array[i]);
    }
    printf("\n");

    cudaMalloc((void**)&d_array, size);
    cudaMemcpy(d_array, array, size, cudaMemcpyHostToDevice);

    int blocks = (nb + ThreadsPerBlock - 1) / ThreadsPerBlock;
    int steps = (int)log2(nb);

    for (int i = 1; i <= steps; i++) {
        for (int j = 1; j <= i; j++) {

            bitonicSort <<<blocks, ThreadsPerBlock >>> (d_array, i, j, choice);
            cudaDeviceSynchronize();
        }
    }

    cudaMemcpy(array, d_array, size, cudaMemcpyDeviceToHost);

    printf("Sorted Array: ");
    for (int i = 0; i < N; i++) {
        printf("%d ", array[i]);
    }
    printf("\n");

    free(array);
    cudaFree(d_array);

    return 0;
}
