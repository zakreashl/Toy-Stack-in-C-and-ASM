## What it is
A mini stack with it's own SP (Stack Pointer) and a push and pop function in asm

## How it works
A stack (an array with a SP) is initialized along with the external push and pop functions in asm. The pop function takes in a void* which is where to put the output. The push function takes in the value it has to push to the stack.
A bunch of test are provided in the main c program that show how the stack changes with these functions.

## How to build it
Using clang it would be
```bash
clang Toystack.c PushAndPop.s -o toyStack
```
or using gcc
```bash
gcc Toystack.c PushAndPop.s -o toyStack
```

## How to run it
Just run `./toyStack`
