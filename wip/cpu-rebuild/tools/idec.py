# idec.py: integer-side decode of a PowerPC word for the pipeline census / model.
# -> dict: cls, asrc (GPRs read for the address or as rA/rB operands needed at AG), dsrc (GPRs read as data: store data),
#    osrc (GPRs read as ALU / compare / other operands), gdst (GPRs written by the op's result), udst (rA written by an
#    update form), mem ('L' load, 'S' store, ''), fp (uses FP), crw (writes a CR field: set of fields), crr (reads CR), br
LOADX = {23, 55, 87, 119, 279, 311, 343, 375, 534, 790, 20}
STOREX = {151, 183, 215, 247, 407, 439, 662, 918, 150}
FLOADX = {535, 567, 599, 631}
FSTOREX = {663, 695, 727, 759, 983}
UPDX = {55, 119, 311, 375, 183, 247, 439, 567, 631, 695, 759}
ADDX = {266, 10, 138, 202, 234, 40, 8, 136, 200, 232, 104}
LOGX = {28, 60, 444, 412, 316, 124, 476, 284}
def idec(w):
    op = w >> 26; d = (w >> 21) & 31; a = (w >> 16) & 31; b = (w >> 11) & 31; rc = w & 1
    r = dict(cls='other', asrc=[], dsrc=[], osrc=[], gdst=-1, udst=-1, mem='', fp=False, crw=False, crr=False, br=False, word=w)
    A0 = [a] if a else []
    if op in (14, 15):
        r.update(cls='add', osrc=A0, gdst=d)
    elif op in (12, 13, 8):
        r.update(cls='add', osrc=[a], gdst=d, crw=(op == 13))
    elif op == 7: r.update(cls='mul', osrc=[a], gdst=d)
    elif op in (10, 11): r.update(cls='cmp', osrc=[a], crw=True)
    elif op in (24, 25, 26, 27, 28, 29): r.update(cls='log', osrc=[d], gdst=a, crw=(op >= 28))
    elif op == 21: r.update(cls='rot', osrc=[d], gdst=a, crw=bool(rc))
    elif op == 20: r.update(cls='rot', osrc=[d, a], gdst=a, crw=bool(rc))
    elif op == 23: r.update(cls='rot', osrc=[d, b], gdst=a, crw=bool(rc))
    elif 32 <= op <= 47:
        ld = op in (32, 33, 34, 35, 40, 41, 42, 43, 46); upd = op in (33, 35, 37, 39, 41, 43, 45)
        r.update(cls='load' if ld else 'store', asrc=A0, mem='L' if ld else 'S')
        if ld: r['gdst'] = d
        else: r['dsrc'] = [d]
        if upd: r['udst'] = a
        if op in (46, 47): r['cls'] = 'multi'
    elif 48 <= op <= 55:
        ld = op < 52; r.update(cls='fload' if ld else 'fstore', asrc=A0, mem='L' if ld else 'S', fp=True)
        if op & 1: r['udst'] = a
    elif op == 16: r.update(cls='bc', br=True, crr=True)
    elif op == 18: r.update(cls='b', br=True)
    elif op == 19:
        xo = (w >> 1) & 0x3FF
        if xo in (16, 528): r.update(cls='bclr' if xo == 16 else 'bcctr', br=True, crr=True)
        elif xo == 50: r.update(cls='rfi', br=True)
        else: r.update(cls='crlog', crr=True, crw=True)
    elif op == 17: r.update(cls='sc', br=True)
    elif op == 31:
        xo = (w >> 1) & 0x3FF; x9 = xo & 0x1FF
        if xo in (0, 32): r.update(cls='cmp', osrc=[a, b], crw=True)
        elif x9 in ADDX and xo < 512 + 512:
            r.update(cls='add', osrc=[a] + ([b] if x9 in (266, 10, 138, 40, 8, 136) else []), gdst=d, crw=bool(rc))
        elif x9 in (235, 75, 11): r.update(cls='mul', osrc=[a, b], gdst=d, crw=bool(rc))
        elif x9 in (491, 459): r.update(cls='div', osrc=[a, b], gdst=d, crw=bool(rc))
        elif xo in LOGX: r.update(cls='log', osrc=[d, b], gdst=a, crw=bool(rc))
        elif xo in (954, 922): r.update(cls='log', osrc=[d], gdst=a, crw=bool(rc))
        elif xo == 26: r.update(cls='clz', osrc=[d], gdst=a, crw=bool(rc))
        elif xo in (24, 536, 792): r.update(cls='shift', osrc=[d, b], gdst=a, crw=bool(rc))
        elif xo == 824: r.update(cls='shift', osrc=[d], gdst=a, crw=bool(rc))
        elif xo in LOADX: r.update(cls='load', asrc=A0 + [b], mem='L', gdst=d)
        elif xo in STOREX: r.update(cls='store', asrc=A0 + [b], mem='S', dsrc=[d], crw=(xo == 150))
        elif xo in FLOADX: r.update(cls='fload', asrc=A0 + [b], mem='L', fp=True)
        elif xo in FSTOREX: r.update(cls='fstore', asrc=A0 + [b], mem='S', fp=True)
        elif xo in (1014, 86, 54, 246, 278, 470, 982): r.update(cls='cop', asrc=A0 + [b], mem='S' if xo == 1014 else '')
        elif xo == 339: r.update(cls='mfspr', gdst=d)
        elif xo == 467: r.update(cls='mtspr', osrc=[d])
        elif xo == 19: r.update(cls='mfcr', gdst=d, crr=True)
        elif xo == 144: r.update(cls='mtcrf', osrc=[d], crw=True)
        elif xo in (83, 595, 659, 371): r.update(cls='mfsys', gdst=d, osrc=([b] if xo == 659 else []))
        elif xo in (146, 210, 242, 306, 978, 1010): r.update(cls='mtsys', osrc=[d] + ([b] if xo in (242, 306, 978, 1010) else []))
        else: r.update(cls='other')
        if xo in UPDX and r['mem']: r['udst'] = a
    elif op in (59, 63):
        r.update(cls='fp', fp=True)
        if op == 63 and ((w >> 1) & 0x3FF) in (0, 32): r['crw'] = True
        if rc: r['crw'] = True
    return r
