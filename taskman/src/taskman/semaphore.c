#include "taskman/taskman.h"
#include <defs.h>
#include <taskman/semaphore.h>

#include <implement_me.h>

__global static struct taskman_handler semaphore_handler;


struct wait_data {
    struct taskman_semaphore* semaphore;
    int is_up; /* semaphore has upper limit, so its not only about down */
};

/**
 *  Semaphore implementation for up and down 
 *
 * @returns 1 -> action performed, count changed ;
 * @returns 0 -> blocked, nothing changed ;
 *
 * These semantics match the return vals of 
 * on_wait and can_resume:
 * - 1: on_wait    ==> dont_yield, because task can run on
 *      can_resume ==> we can actually resume task
 * - 0: on_wait    ==> park task
 *       can_resume ==> keep task parked
 *
 * NOTE: in single-core: this test-and-set is fine, and 
 *       cant be interrupted, because no interrupt can fire
 *       that stops the task and/or touches the semaphore.
 */
static int impl(struct wait_data* wait_data) {
    struct taskman_semaphore* s = wait_data->semaphore;

    if(wait_data->is_up){
        if(s->count >= s->max) { return 0; }
        s->count++;
    } else {
        if(s->count == 0){ return 0;}
        s->count--;
    }

    return 1;
}

static int on_wait(struct taskman_handler* handler, void* stack, void* arg) {
    UNUSED(handler);
    UNUSED(stack);

    return impl((struct wait_data*)arg);
}

static int can_resume(struct taskman_handler* handler, void* stack, void* arg) {
    UNUSED(handler);
    UNUSED(stack);

    return impl((struct wait_data*)arg);
}

static void loop(struct taskman_handler* handler) {
    UNUSED(handler);
}

void taskman_semaphore_glinit() {
    semaphore_handler.name = "semaphore";
    semaphore_handler.on_wait = &on_wait;
    semaphore_handler.can_resume = &can_resume;
    semaphore_handler.loop = &loop;

    taskman_register(&semaphore_handler);
}

void taskman_semaphore_init(
    struct taskman_semaphore* semaphore,
    uint32_t initial,
    uint32_t max
) {
    semaphore->count = initial;
    semaphore->max = max;
}

void __no_optimize taskman_semaphore_down(struct taskman_semaphore* semaphore) {
    // stack is saved, no UAF
    struct wait_data wd = { .semaphore = semaphore, .is_up = 0 };
    taskman_wait(&semaphore_handler, &wd);
}

void __no_optimize taskman_semaphore_up(struct taskman_semaphore* semaphore) {
    struct wait_data wd = { .semaphore = semaphore, .is_up = 1 };
    taskman_wait(&semaphore_handler, &wd);
}
