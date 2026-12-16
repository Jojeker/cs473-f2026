#include "coro/coro.h"
#include <assert.h>
#include <cache.h>
#include <defs.h>
#include <locks.h>
#include <stddef.h>
#include <taskman/taskman.h>

#include <implement_me.h>

/// @brief Maximum number of wait handlers.
#define TASKMAN_NUM_HANDLERS 32

/// @brief Maximum number of scheduled tasks.
#define TASKMAN_NUM_TASKS 128

/// @brief Maximum total stack size.
#define TASKMAN_STACK_SIZE (256 << 10)

#define TASKMAN_LOCK_ID 2

#define TASKMAN_LOCK()             \
    do {                           \
        get_lock(TASKMAN_LOCK_ID); \
    } while (0)

#define TASKMAN_RELEASE()              \
    do {                               \
        release_lock(TASKMAN_LOCK_ID); \
    } while (0)

__global static struct {
    /// @brief Wait handlers.
    struct taskman_handler* handlers[TASKMAN_NUM_HANDLERS];

    /// @brief Number of wait handlers;
    size_t handlers_count;

    /// @brief Stack area. Contains multiple independent stacks.
    uint8_t stack[TASKMAN_STACK_SIZE];

    /// @brief Stack offset (for the next allocation).
    size_t stack_offset;

    /// @brief Scheduled tasks.
    void* tasks[TASKMAN_NUM_TASKS];

    /// @brief Number of tasks scheduled.
    size_t tasks_count;

    /// @brief True if the task manager should stop.
    uint32_t should_stop;
} taskman;

/**
 * @brief Extra information attached to the coroutine used by the task manager.
 *
 */
struct task_data {
    struct {
        /// @brief Handler
        /// @note NULL if waiting on `coro_yield`.
        struct taskman_handler* handler;

        /// @brief Argument to the wait handler
        void* arg;
    } wait;

    /// @brief 1 if running, 0 otherwise.
    int running;
};

void taskman_glinit() {
    taskman.handlers_count = 0;
    taskman.stack_offset = 0;
    taskman.tasks_count = 0;
    taskman.should_stop = 0;
}

void* taskman_spawn(coro_fn_t coro_fn, void* arg, size_t stack_sz) {
    // (0) basic sanity checks 
    // fn must be valid, and task must be spawnable
    die_if_not(coro_fn != NULL);
    die_if_not(taskman.tasks_count < TASKMAN_NUM_TASKS);
    die_if_not(stack_sz <= TASKMAN_STACK_SIZE - taskman.stack_offset);

    // (1) allocate stack space for the new task
    // We assume from the definition of the taskman struct that
    // we use a simple bump allocator without reclaiming. 
    // Actually, we cannot realloc tasks, because we would have to
    // fix dangling pointers. For this task, we consider it out
    // of scope (also because we dont spawn more than 128 tasks).
    void* task_stack = &taskman.stack[taskman.stack_offset];
    taskman.stack_offset += stack_sz;

    // (2) initialize the coroutine and struct task_data
    // Use the coro_init to build it; we put the handler pointer
    // and arg in the coro
    // data at the low address (base of the block). The stack starts
    // as before at high address, so it's fine to use coro data
    // for this aux. info.

    // Per-task block: one contiguous stack_sz allocation.
    //
    //   +-------------------------+ stack + stack_sz  (high)
    //   | 12 words, [0] = LR = fn | entry frame (0ed)
    //   +-------------------------+ <- initial coro_sp
    //   |                         |
    //   |     stack grows down    |
    //   |            v            |
    //   +-------------------------+
    //   | struct task_data        | <- coro_data(stack)
    //   +-------------------------+
    //   | struct coro_data        | <- stack  (low, = handle)
    //   +-------------------------+

    coro_init(task_stack, stack_sz, coro_fn, arg);

    struct task_data* td = coro_data(task_stack);
    // set to NULL to coro_resume unconditionally
    // cf. the definition of task_data
    td->wait.handler = NULL;
    td->wait.arg = NULL;
    td->running = 0;

    // (3) register the coroutine in the tasks array
    // publish to scheduler
    taskman.tasks[taskman.tasks_count] = task_stack;
    taskman.tasks_count++;

    return task_stack;
}

void taskman_loop() {

    while (!taskman.should_stop) {

        // (a) Call the `loop` functions of all the wait handlers.
        for(size_t hi = 0; hi < taskman.handlers_count; hi++){
            taskman.handlers[hi]->loop(taskman.handlers[hi]);
        }

        // (b) Iterate over all the tasks, and resume them if.
        //        * The task is not complete.
        //        * it yielded using `taskman_yield`.
        //        * the waiting handler says it can be resumed.

        // Important: need to re-read count in 
        // loop because it can grow
        for(size_t ti = 0; ti < taskman.tasks_count; ti++){
            void* task_stack = taskman.tasks[ti];
            struct task_data* td = coro_data(task_stack);

            // Scheduler does not care about the result
            // Whoever wants to know and has the task
            // stack handle just asks again.
            if(coro_completed(task_stack, NULL)){ continue; }
            
            // Not blocked: resume right away
            if(td->wait.handler == NULL){
                coro_resume(task_stack);
            } 
            // Blocked: can we resume?
            // If so, then clear the handler before
            else if (td->wait.handler->can_resume(
                td->wait.handler, task_stack, td->wait.arg
            )) {
               coro_resume(task_stack);
            }
            
        }
    }
}

void taskman_stop() {
    TASKMAN_LOCK();
    taskman.should_stop = 1;
    TASKMAN_RELEASE();
}

void taskman_register(struct taskman_handler* handler) {
    die_if_not(handler != NULL);
    die_if_not(taskman.handlers_count < TASKMAN_NUM_HANDLERS);

    taskman.handlers[taskman.handlers_count] = handler;
    taskman.handlers_count++;
}

void taskman_wait(struct taskman_handler* handler, void* arg) {
    void* stack = coro_stack();
    struct task_data* task_data = coro_data(stack);

    // contract: returns 0 if should wait (yield)
    // otherwise - fast path skip..
    // (handler NULL means we unconditionally yield, cf. taskman_yield)
    if(handler && handler->on_wait(handler, stack, arg))
        return;

    // save why we yield
    task_data->wait.handler = handler;
    task_data->wait.arg = arg;

    // park coroutine
    coro_yield();

    // Continuing, so by definition not blocked; clear
    // I think it cleaner than in the loop
    task_data->wait.handler = NULL;
    task_data->wait.arg = NULL;
}

void taskman_yield() {
    taskman_wait(NULL, NULL);
}

void taskman_return(void* result) {
    coro_return(result);
}
