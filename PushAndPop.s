.text

/* we use extern when we need to import other symbols
global says that these symbols are defined here */
.extern _toy_sp
.extern _toy_stack
.extern _STACK_SIZE
.extern _top

/* this tells the assembler and linker that these are symbols used in both files */
.global _push
.global _pop

/*
| Name    | Width  | Notes                                           |
| ------- | ------ | ----------------------------------------------- |
| x0–x7   | 64-bit | Function arguments and return values            |
| x8      | 64-bit | Indirect result location (used by syscalls too) |
| x9–x15  | 64-bit | Temporary (caller-saved)                        |
| x19–x28 | 64-bit | Callee-saved (must restore before return)       |
| x29     | 64-bit | Frame pointer (fp)                              |
| x30     | 64-bit | Link register (lr) — holds return address       |
| sp      | 64-bit | Stack pointer                                   |
*/

/* 
    x0 - value to store

    x1 - address of sp
    x2 - value at sp

    x3 - address of stack

    x4 - first it is the address of sp but we move it by 8 bytes


*/

/* push method will take a void* */

_push:
    /* register 0 is the value to put into the stack */
    adrp x1, _toy_sp@PAGE /* load sp address in registers for quick access */
    ADD x1, x1, _toy_sp@PAGEOFF
    ldr x2, [x1] /* load the actual value of sp into register 2 */

    adrp x3, _toy_stack@PAGE /* load stack address into register 3 */
    ADD x3, x3, _toy_stack@PAGEOFF

    /* [CHECK FOR STACK OVERFLOW] */

    mov x4, x2 /* load sp VALUE into register 4 */
    SUB x4, x4, #8 /* move sp down 8 bytes */

    CMP x4, x3 /* compare the new sp with stack */
    BLT push_exit /* if new sp is less than (LT) stack we exit */
    /* else we continue */

    /* [STORE VALUE IN STACK] */

    STR x0, [x2, #-8]! /* store value at stack and move x2 down 8 bytes */
    STR x2, [x1] /* update _toy_sp with new value */

    mov x0, #0 /* return 0 */
    ret

push_exit:
    mov x0, #-1 /* return -1 */
    ret



/* 
    x0 - the void* to store the value

    x1 - address of toy sp

    x2 - toy sp

    x3 - stack base pointer

    x4 - sp + 8

    x5 - value on top of stack

    x6 - 8 bytes of nothing
*/


_pop:
    /* register 0 is the address to put the top data in the stack into */

    /* [SETUP EXTERN VALUES] */

    adrp x1, _toy_sp@PAGE /* load sp address in registers for quick access */
    ADD x1, x1, _toy_sp@PAGEOFF
    ldr x2, [x1] /* load the actual value of sp into register 2 */

    adrp x3, _top@PAGE /* load address of top (**) */
    ADD x3, x3, _top@PAGEOFF
    ldr x3, [x3] /* get the actual stack size (*)  */

    mov x4, x2 /* get the value of sp + 8 bytes */
    ADD x4, x4, #8

    /* [CHECK FOR STACK UNDERFLOW] */

    CMP x4, x3 /* check for stack underflow */
    BGT _pop_exit

    /* [GET THE VALUE AND SHIFT SP] */

    ldr x5, [x2] /* get the value at the top of the stack */

    STR x5, [x0] /* store that value in the void* adress */

    mov x6, #0 /* make sure register 6 is 0 */
    STR x6, [x2] /* remove the popped data */

    STR x4, [x1] /* update sp to point to new top of stack */

    mov x0, #0 /* return 0 */
    ret

_pop_exit:
    mov x0, #-1 /* return -1 */
    ret