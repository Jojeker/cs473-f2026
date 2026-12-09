.L5:
    l.movhi  r17, ha(items)
    l.lwz    r19, -12(r2)
    l.ori    r21, r0, 3
    l.sll    r19, r19, r21
    l.addi   r17, r17, lo(items)
    l.add    r17, r19, r17
    l.lwz    r17, 0(r17)
    l.lwz    r19, -16(r2)
    l.sfne   r19, r17
    l.bf     .L3
