# 0 "src/datapoint/datapoint.c"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "src/datapoint/datapoint.c"
# 1 "support/include/defs.h" 1



# 1 "/opt/or1k_toolchain/lib/gcc/or1k-elf/15.2.0/include/stddef.h" 1 3 4
# 160 "/opt/or1k_toolchain/lib/gcc/or1k-elf/15.2.0/include/stddef.h" 3 4

# 160 "/opt/or1k_toolchain/lib/gcc/or1k-elf/15.2.0/include/stddef.h" 3 4
typedef int ptrdiff_t;
# 229 "/opt/or1k_toolchain/lib/gcc/or1k-elf/15.2.0/include/stddef.h" 3 4
typedef unsigned int size_t;
# 344 "/opt/or1k_toolchain/lib/gcc/or1k-elf/15.2.0/include/stddef.h" 3 4
typedef unsigned int wchar_t;
# 440 "/opt/or1k_toolchain/lib/gcc/or1k-elf/15.2.0/include/stddef.h" 3 4
typedef struct {
  long long __max_align_ll __attribute__((__aligned__(__alignof__(long long))));
  long double __max_align_ld __attribute__((__aligned__(__alignof__(long double))));
# 451 "/opt/or1k_toolchain/lib/gcc/or1k-elf/15.2.0/include/stddef.h" 3 4
} max_align_t;
# 465 "/opt/or1k_toolchain/lib/gcc/or1k-elf/15.2.0/include/stddef.h" 3 4
  typedef __typeof__(nullptr) nullptr_t;
# 5 "support/include/defs.h" 2
# 1 "support/include/stdint.h" 1



# 1 "/opt/or1k_toolchain/lib/gcc/or1k-elf/15.2.0/include/stdint-gcc.h" 1 3 4
# 34 "/opt/or1k_toolchain/lib/gcc/or1k-elf/15.2.0/include/stdint-gcc.h" 3 4
typedef signed char int8_t;


typedef short int int16_t;


typedef long int int32_t;


typedef long long int int64_t;


typedef unsigned char uint8_t;


typedef short unsigned int uint16_t;


typedef long unsigned int uint32_t;


typedef long long unsigned int uint64_t;




typedef signed char int_least8_t;
typedef short int int_least16_t;
typedef long int int_least32_t;
typedef long long int int_least64_t;
typedef unsigned char uint_least8_t;
typedef short unsigned int uint_least16_t;
typedef long unsigned int uint_least32_t;
typedef long long unsigned int uint_least64_t;



typedef int int_fast8_t;
typedef int int_fast16_t;
typedef int int_fast32_t;
typedef long long int int_fast64_t;
typedef unsigned int uint_fast8_t;
typedef unsigned int uint_fast16_t;
typedef unsigned int uint_fast32_t;
typedef long long unsigned int uint_fast64_t;




typedef int intptr_t;


typedef unsigned int uintptr_t;




typedef long long int intmax_t;
typedef long long unsigned int uintmax_t;
# 5 "support/include/stdint.h" 2
# 6 "support/include/defs.h" 2
# 2 "src/datapoint/datapoint.c" 2
# 1 "support/include/perf.h" 1




# 1 "support/include/spr.h" 1
# 6 "support/include/perf.h" 2
# 48 "support/include/perf.h"

# 48 "support/include/perf.h"
typedef uint64_t perf_cycles_t;

typedef struct {
    unsigned h, m, s, ms;
} perf_time_t;





void perf_init();

static inline __attribute__((always_inline)) uint32_t perf_get_mask(unsigned counter_id) {
    return ({ uint32_t r; asm volatile("l.mfspr %[out1],%[in1]," "0xF800" : [out1] "=r"(r) : [in1] "r"(counter_id + 1)); r; });
}

static inline __attribute__((always_inline)) uint32_t perf_set_mask(unsigned counter_id, uint32_t mask) {
    asm volatile("l.mtspr %[in1],%[in2]," "0xF800"::[in1] "r"(counter_id + 1), [in2] "r"(mask));
}

static inline __attribute__((always_inline)) perf_cycles_t perf_read_counter(unsigned counter_id) {
    perf_cycles_t lo = ({ uint32_t r; asm volatile("l.mfspr %[out1],%[in1]," "0xF800" : [out1] "=r"(r) : [in1] "r"(counter_id * 2 + 11)); r; });
    perf_cycles_t hi = ({ uint32_t r; asm volatile("l.mfspr %[out1],%[in1]," "0xF800" : [out1] "=r"(r) : [in1] "r"(counter_id * 2 + 12)); r; });
    return lo | (hi << 32);
}

static inline __attribute__((always_inline)) void perf_start() {
    asm volatile("l.mtspr r0,%[in1]," "0xF800"::[in1] "r"(1 << 9));
}

static inline __attribute__((always_inline)) void perf_stop() {
    asm volatile("l.mtspr r0,%[in1]," "0xF800"::[in1] "r"(0));
}

static inline __attribute__((always_inline)) void perf_memdist_set(uint32_t dist) {
    asm volatile("l.mtspr r0,%[in1]," "0xD800"::[in1] "r"(dist));
}

static inline __attribute__((always_inline)) uint32_t perf_memdist_get() {
    return ({ uint32_t r; asm volatile("l.mfspr %[out1],r0," "0xD800" : [out1] "=r"(r) :); r; });
}

uint32_t perf_cpu_freq();
perf_time_t perf_cycles_to_time(perf_cycles_t cycles);
void perf_print_cycles(unsigned counter_id, const char *desc);
void perf_print_time(unsigned counter_id, const char *desc);
# 3 "src/datapoint/datapoint.c" 2
# 1 "support/include/cache.h" 1
# 38 "support/include/cache.h"
static inline __attribute__((always_inline)) void icache_enable(int enable) {
    uint32_t r = ({ uint32_t r; asm volatile("l.mfspr %[out1],r0," "17" : [out1] "=r"(r) :); r; }) & ~(((uint32_t)1) << 4);
    r |= (enable & 1) << 4;
    asm volatile("l.mtspr r0,%[in1]," "17"::[in1] "r"(r));
}

static inline __attribute__((always_inline)) int icache_enabled() {
    return ({ uint32_t r; asm volatile("l.mfspr %[out1],r0," "17" : [out1] "=r"(r) :); r; }) & (((uint32_t)1) << 4);
}

static inline __attribute__((always_inline)) uint32_t icache_read_cfg() {
    return ({ uint32_t r; asm volatile("l.mfspr %[out1],r0," "6" : [out1] "=r"(r) :); r; });
}

static inline __attribute__((always_inline)) void icache_write_cfg(uint32_t cfg) {
    asm volatile("l.mtspr r0,%[in1]," "6"::[in1] "r"(cfg));
}

static inline __attribute__((always_inline)) void icache_flush() {
    asm volatile("l.mtspr r0,%[in1]," "6"::[in1] "r"((((uint32_t)1) << 29)));
}

static inline __attribute__((always_inline)) void dcache_enable(int enable) {
    uint32_t r = ({ uint32_t r; asm volatile("l.mfspr %[out1],r0," "17" : [out1] "=r"(r) :); r; }) & ~(((uint32_t)1) << 3);
    r |= (enable & 1) << 3;
    asm volatile("l.mtspr r0,%[in1]," "17"::[in1] "r"(r));
}

static inline __attribute__((always_inline)) int dcache_enabled() {
    return ({ uint32_t r; asm volatile("l.mfspr %[out1],r0," "17" : [out1] "=r"(r) :); r; }) & (((uint32_t)1) << 3);
}

static inline __attribute__((always_inline)) uint32_t dcache_read_cfg() {
    return ({ uint32_t r; asm volatile("l.mfspr %[out1],r0," "5" : [out1] "=r"(r) :); r; });
}

static inline __attribute__((always_inline)) void dcache_write_cfg(uint32_t cfg) {
    asm volatile("l.mtspr r0,%[in1]," "5"::[in1] "r"(cfg));
}

static inline __attribute__((always_inline)) void dcache_flush() {
    asm volatile("l.mtspr r0,%[in1]," "5"::[in1] "r"((((uint32_t)1) << 29)));
}

void cache_printinfo(uint32_t value);
# 4 "src/datapoint/datapoint.c" 2
# 1 "support/include/stdio.h" 1







int putchar(int c);
int puts(const char *s);
int getchar(void);





# 1 "support/include/printf.h" 1
# 35 "support/include/printf.h"
# 1 "/opt/or1k_toolchain/lib/gcc/or1k-elf/15.2.0/include/stdarg.h" 1 3 4
# 40 "/opt/or1k_toolchain/lib/gcc/or1k-elf/15.2.0/include/stdarg.h" 3 4

# 40 "/opt/or1k_toolchain/lib/gcc/or1k-elf/15.2.0/include/stdarg.h" 3 4
typedef __builtin_va_list __gnuc_va_list;
# 103 "/opt/or1k_toolchain/lib/gcc/or1k-elf/15.2.0/include/stdarg.h" 3 4
typedef __gnuc_va_list va_list;
# 36 "support/include/printf.h" 2
# 1 "/opt/or1k_toolchain/lib/gcc/or1k-elf/15.2.0/include/stddef.h" 1 3 4
# 37 "support/include/printf.h" 2
# 49 "support/include/printf.h"

# 49 "support/include/printf.h"
void _putchar(char character);
# 61 "support/include/printf.h"
int printf_(const char* format, ...);
# 72 "support/include/printf.h"
int sprintf_(char* buffer, const char* format, ...);
# 87 "support/include/printf.h"
int snprintf_(char* buffer, size_t count, const char* format, ...);
int vsnprintf_(char* buffer, size_t count, const char* format, va_list va);
# 98 "support/include/printf.h"
int vprintf_(const char* format, va_list va);
# 109 "support/include/printf.h"
int fctprintf(void (*out)(char character, void* arg), void* arg, const char* format, ...);
# 17 "support/include/stdio.h" 2
# 5 "src/datapoint/datapoint.c" 2
# 1 "support/include/string.h" 1
# 10 "support/include/string.h"
void* memcpy(void* dest, const void* src, size_t n);
void* memmove(void* s1, const void* s2, size_t n);
void bcopy(const void* s1, void* s2, size_t n);
void* memset(void* dest, register int val, register size_t len);
# 6 "src/datapoint/datapoint.c" 2

# 1 "src/datapoint/params.h" 1
# 8 "src/datapoint/datapoint.c" 2





typedef struct __attribute__((packed)) {
    uint32_t id;
    char data[14];
} item_t;

static item_t items[256];





static
void items_init() {
    for (size_t i = 0; i < 256; ++i) {
        items[i].id = i;
        memset(items[i].data, 0, 14);
    }


    items[(256 - 1)].id = 0xDEAD;
}







static __attribute__((optimize("O0")))
item_t* items_find(uint32_t id) {
    for (size_t i = 0; i < 256; ++i) {
        if (items[i].id == id)
            return &items[i];
    }

    return 
# 48 "src/datapoint/datapoint.c" 3 4
          ((void *)0)
# 48 "src/datapoint/datapoint.c"
              ;
}





void datapoint_256_14_True_main() {
    dcache_flush();

    perf_start();
    items_find((256 - 1));
    perf_stop();

    printf_(
        "Config: %-32s, sizeof(item_t): %2d, dcache misses: %10lld\n",
        "(count = 256, datalen = 14, packed = True)",
        sizeof(item_t),
        perf_read_counter(0)
    );
}
