	.file	"datapoint.c"
	.section	.text
	.align 4
	.type	items_find, @function
items_find:
	l.addi	r1, r1, -16
	l.sw	8(r1), r2
	l.addi	r2, r1, 16
	l.sw	12(r1), r9
	l.sw	-16(r2), r3
	l.sw	-12(r2), r0
	l.j	.L2
	 l.nop

.L5:
	l.movhi	r21, ha(items)
	l.lwz	r19, -12(r2)
	l.or	r17, r19, r19
	l.ori	r23, r0, 3
	l.sll	r17, r17, r23
	l.add	r17, r17, r19
	l.add	r17, r17, r17
	l.add	r19, r17, r19
	l.addi	r17, r21, lo(items)
	l.add	r17, r19, r17
	l.lbz	r19, 0(r17)
	l.ori	r21, r0, 24
	l.sll	r19, r19, r21
	l.lbz	r21, 1(r17)
	l.ori	r25, r0, 16
	l.sll	r21, r21, r25
	l.or	r19, r21, r19
	l.lbz	r21, 2(r17)
	l.ori	r25, r0, 8
	l.sll	r21, r21, r25
	l.or	r19, r21, r19
	l.lbz	r17, 3(r17)
	l.or	r17, r17, r19
	l.or	r19, r17, r17
	l.lwz	r17, -16(r2)
	l.sfne	r17, r19
	l.bf	.L3
	 l.nop

	l.lwz	r19, -12(r2)
	l.or	r17, r19, r19
	l.sll	r17, r17, r23
	l.add	r17, r17, r19
	l.add	r17, r17, r17
	l.add	r19, r17, r19
	l.movhi	r17, ha(items)
	l.addi	r17, r17, lo(items)
	l.add	r17, r19, r17
	l.j	.L4
	 l.nop

.L3:
	l.lwz	r17, -12(r2)
	l.addi	r17, r17, 1
	l.sw	-12(r2), r17
.L2:
	l.lwz	r19, -12(r2)
	l.ori	r17, r0, 255
	l.sfleu	r19, r17
	l.bf	.L5
	 l.nop

	l.movhi	r17, hi(0)
.L4:
	l.or	r11, r17, r17
	l.lwz	r2, 8(r1)
	l.lwz	r9, 12(r1)
	l.addi	r1, r1, 16
	l.jr	r9
	 l.nop

	.size	items_find, .-items_find
	.align 4
	.global	datapoint_256_15_True_main
	.type	datapoint_256_15_True_main, @function
datapoint_256_15_True_main:
	l.addi	r1, r1, -20
	l.sw	16(r1), r9
	l.movhi	r17, hi(536870912)
#  79 "support/include/cache.h" 1
	l.mtspr r0,r17,5
#  0 "" 2
	l.ori	r17, r0, 512
#  75 "support/include/perf.h" 1
	l.mtspr r0,r17,0xF800
#  0 "" 2
	l.jal	items_find
	l.ori	r3, r0, 255
	l.movhi	r17, hi(0)
#  79 "support/include/perf.h" 1
	l.mtspr r0,r17,0xF800
#  0 "" 2
	l.ori	r17, r0, 11
#  69 "support/include/perf.h" 1
	l.mfspr r17,r17,0xF800
#  0 "" 2
	l.ori	r19, r0, 12
#  70 "support/include/perf.h" 1
	l.mfspr r19,r19,0xF800
#  0 "" 2
	l.movhi	r3, ha(.LANCHOR0)
	l.sw	12(r1), r17
	l.addi	r3, r3, lo(.LANCHOR0)
	l.ori	r17, r0, 19
	l.sw	4(r1), r17
	l.addi	r17, r3, 59
	l.sw	8(r1), r19
	l.jal	printf_
	l.sw	0(r1), r17
	l.lwz	r9, 16(r1)
	l.jr	r9
	l.addi	r1, r1, 20
	.size	datapoint_256_15_True_main, .-datapoint_256_15_True_main
	.local	items
	.comm	items,4864,1
	.section	.rodata
	.set	.LANCHOR0,. + 0
.LC0:
	.string	"Config: %-32s, sizeof(item_t): %2d, dcache misses: %10lld\n"
.LC1:
	.string	"(count = 256, datalen = 15, packed = True)"
	.ident	"GCC: (GNU) 15.2.0"
