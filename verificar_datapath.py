#!/usr/bin/env python3
import sys, re
from pathlib import Path
mode=sys.argv[1] if len(sys.argv)>1 else 'propio'
assert mode in ('propio','oficial')
root=Path(__file__).resolve().parent
p=root/'simulaciones/vcd'/('monociclo_tb.vcd' if mode=='propio' else 'monociclo_oficial_tb.vcd')
# PC, expected writeback, register write, memory write, branch taken
cases=([(0,5,1,0,0),(4,7,1,0,0),(8,12,1,0,0),(12,None,0,1,0),(16,12,1,0,0),(20,None,0,0,1),(28,0x12345000,1,0,0),(32,36,1,0,1),(40,36,1,0,0),(44,None,0,0,0),(48,35,1,0,0)]+[(52,None,1,0,1)]*3 if mode=='propio' else [(0,10,1,0,0),(4,20,1,0,0),(8,30,1,0,0),(12,None,0,1,0),(16,30,1,0,0),(20,None,0,0,1),(28,32,1,0,1),(36,0x12345000,1,0,0)]+[(40,None,1,0,1)]*6)
with p.open() as f:
    header=''
    for line in f:
        header+=line
        if '$enddefinitions' in line: break
    m=re.search(r'\$timescale\s+(\d+)\s*(fs|ps|ns|us|ms|s)\s+\$end',header)
    unit=int(m[1])*dict(fs=1,ps=1000,ns=1000000,us=1000000000,ms=1000000000000,s=1000000000000000)[m[2]]
    scope=[]; ids={}
    for line in header.splitlines():
        a=line.split()
        if not a: continue
        if a[0]=='$scope': scope.append(a[2])
        elif a[0]=='$upscope': scope.pop()
        elif a[0]=='$var' and scope[-1:] == ['uut']: ids[a[4].split("[", 1)[0]]=a[3]
    names=['pc_actual','wb','ru_enable','dm_wr','branch_taken','alu_result','rs2_data','dm_data']
    missing=set(names)-ids.keys()
    if missing: raise SystemExit(f'Senales ausentes: {missing}')
    vals={}; idx=0; t=0
    def check(i):
        pc,wb,ru,dm,br=cases[i]
        def eq(name,expected):
            actual=vals.get(ids[name],'?')
            if any(c not in '01' for c in actual) or int(actual,2)!=expected:
                raise SystemExit(f'FALLO ciclo {i+1}: {name} esperado {expected:X}, obtenido {actual}')
        for n,v in [('pc_actual',pc),('wb',wb),('ru_enable',ru),('dm_wr',dm),('branch_taken',br)]:
            if v is not None: eq(n,v)
        if dm: eq('alu_result',0); eq('rs2_data',12 if mode=='propio' else 30)
        if pc==16: eq('dm_data',12 if mode=='propio' else 30)
        print(f'OK ciclo {i+1:02d} PC=0x{pc:08X} WB='+('no comprobado' if wb is None else f'0x{wb:08X}'))
    for line in f:
        s=line.strip()
        if not s: continue
        if s.startswith('#'):
            t=int(s[1:])*unit
            while idx<len(cases) and t>(60+50*idx)*1000000:
                check(idx); idx+=1
        elif s[0] in 'bB':
            v,k=s[1:].split(); vals[k]=v.lower()
        elif s[0] in '01xXzZ': vals[s[1:]]=s[0].lower()
    if idx!=len(cases): raise SystemExit('VCD incompleto')
print('DATAPATH: TODAS LAS COMPROBACIONES CORRECTAS')
