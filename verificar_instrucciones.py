#!/usr/bin/env python3
import re,json
from pathlib import Path
root=Path(__file__).resolve().parent
cases=json.loads((root/'integracion/validacion_completa/esperados.json').read_text())
p=root/'simulaciones/vcd/monociclo_completo_tb.vcd'
covered=set()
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
    names=['pc_actual','wb','ru_enable','dm_wr','branch_taken','alu_result','rs2_data','dm_data','instr','dm_ctrl']
    missing=set(names)-ids.keys()
    if missing: raise SystemExit(f'Senales ausentes: {missing}')
    vals={}; idx=0; t=0
    def check(i):
        c=cases[i]
        pc,wb,ru,dm,br=c['pc'],c['wb'],c['ru'],int(c['store'] is not None),c['taken']
        def eq(name,expected):
            actual=vals.get(ids[name],'?')
            if any(c not in '01' for c in actual) or int(actual,2)!=expected:
                raise SystemExit(f'FALLO ciclo {i+1}: {name} esperado {expected:X}, obtenido {actual}')
        for n,v in [('pc_actual',pc),('wb',wb),('ru_enable',ru),('dm_wr',dm),('branch_taken',br)]:
            if v is not None: eq(n,v)
        eq('instr',c['ir'])
        if dm:
            addr,data,ctrl=c['store']; eq('alu_result',addr); eq('rs2_data',data); eq('dm_ctrl',ctrl)
        covered.add(c['name'])
        print(f"OK ciclo {i+1:02d} {c['name']} PC=0x{pc:08X}")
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
required=set('ADD SUB AND OR XOR SLL SRL SRA SLT SLTU ADDI ANDI ORI XORI SLLI SRLI SRAI SLTI SLTIU LB LH LW LBU LHU SB SH SW BEQ BNE BLT BGE BLTU BGEU LUI JAL'.split())
if covered != required: raise SystemExit(f'Cobertura incompleta: {required-covered}')
print(f'COBERTURA: {len(covered)}/35 instrucciones; {len(cases)} ciclos correctos')
