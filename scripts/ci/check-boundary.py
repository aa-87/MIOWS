#!/usr/bin/env python3
from pathlib import Path
import re, sys, json
root=Path(__file__).resolve().parents[2]
removed=re.compile(r'^(MIOOS.*|MIOMOS.*|MIOPLGD.*|MIOREGADM|MIOREGAPI|MIODEMO|SOUT)$',re.I)
refs=re.compile(r'\^((?:MIO|SOUT)[A-Z0-9]*)\b',re.I)
issues=[]
if (root/'config'/'mws.conf.json').exists(): issues.append('Obsolete JSON configuration present')
startup=(root/'routines'/'MIO.m').read_text()
if re.search(r'GETCONF\^MIOCONF|LOAD\^MIOCONF|MWS_CONF|mws\.conf\.json',startup,re.I): issues.append('Startup depends on JSON configuration')
for p in (root/'routines').glob('*.m'):
    if removed.fullmatch(p.stem): issues.append(str(p))
    for i,line in enumerate(p.read_text().splitlines(),1):
        if line.lstrip().startswith(';'): continue
        for ref in refs.findall(line):
            if removed.fullmatch(ref): issues.append(f'{p.name}:{i}: {ref}')
expected={'comments':12,'delimiters':14,'interpolation':42,'inverted':22,'partials':12,'sections':34,'_inheritance':27,'_dynamic-names':21}
actual={p.stem:len(json.loads(p.read_text())['tests']) for p in (root/'tests'/'data').glob('*.json')}
if actual!=expected: issues.append(f'Fixture inventory mismatch: {actual}')
if issues: sys.exit('\n'.join(issues))
print('Standalone application boundary and 184 fixture inventory checks passed.')
