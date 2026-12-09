.L5:
    l.movhi  r21, ha(items)
    l.lwz    r19, -12(r2)
    l.or     r17, r19, r19
    l.ori    r23, r0, 2
    l.sll    r17, r17, r23
    l.add    r17, r17, r19
    l.addi   r19, r21, lo(items)
    l.add    r17, r17, r19
    l.lbz    r19, 0(r17)
    l.ori    r21, r0, 24
    l.sll    r19, r19, r21
    l.lbz    r21, 1(r17)
    l.ori    r25, r0, 16
    l.sll    r21, r21, r25
    l.or     r19, r21, r19
    l.lbz    r21, 2(r17)
    l.ori    r25, r0, 8
    l.sll    r21, r21, r25
    l.or     r19, r21, r19
    l.lbz    r17, 3(r17)
    l.or     r17, r17, r19
    l.or     r19, r17, r17
    l.lwz    r17, -16(r2)
    l.sfne   r17, r19
    l.bf     .L3
