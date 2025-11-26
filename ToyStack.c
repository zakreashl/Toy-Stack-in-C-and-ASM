#include <stdlib.h>
#include <stdio.h>
#include <math.h>

/* 
    this will be able to simulate a stack in the heap with functions like pop, push ect

    this is not meant to simulate a stack for use but for replication in asm
*/

const int STACK_SIZE = 1024; /* in bytes */

uint8_t toy_stack[STACK_SIZE]; /* make the stack */
uint8_t* toy_sp; /* in most systems the stack is upside down becuase the stack grows towards the heap */

uint8_t* top;
/* HEAP[........]->           <-[..]STACK */
/* 0x0                             0xFFFF*/


extern int pop(void* output);

extern int push(uint64_t value);

void display_stack() {
    for(uint8_t* ptr = top; ptr >= toy_sp - 2; ptr--) {
        printf("%p : %03X", ptr, *(ptr));
        if(ptr == toy_sp) printf(" < Stack Pointer");
        printf("\n");
    }
    printf("\n");
}

int main() {
    top = toy_stack + STACK_SIZE - 8;
    toy_sp = top;

    // Test 1: Push and pop a single value
    printf("=== Test 1: Single Push/Pop ===\n");
    uint64_t x = 0x1122334455667788;
    printf("Push result: %d\n", push(x));
    display_stack();
    
    uint64_t somedata = 0;
    printf("Pop result: %d\n", pop(&somedata));
    display_stack();
    printf("Popped value: 0x%llx\n\n", somedata);

    // Test 2: Push multiple values
    printf("=== Test 2: Multiple Push ===\n");
    push(0xAAAAAAAAAAAAAAAA);
    push(0xBBBBBBBBBBBBBBBB);
    push(0xCCCCCCCCCCCCCCCC);
    display_stack();

    // Test 3: Pop all values and verify order (LIFO)
    printf("=== Test 3: Pop in LIFO order ===\n");
    uint64_t val1, val2, val3;
    pop(&val1);
    pop(&val2);
    pop(&val3);
    printf("Values (should be CCC, BBB, AAA): 0x%llx, 0x%llx, 0x%llx\n\n", val1, val2, val3);

    // Test 4: Stack overflow test (push until full)
    printf("=== Test 4: Stack Overflow Test ===\n");
    int push_count = 0;
    for(int i = 0; i < STACK_SIZE / 8 + 5; i++) {
        if(push(i) == 0) {
            push_count++;
        } else {
            printf("Stack overflow at push #%d\n", i + 1);
            break;
        }
    }
    printf("Successfully pushed %d values\n\n", push_count);

    return 0;
}