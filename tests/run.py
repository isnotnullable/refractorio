#!/usr/bin/env python3
"""Run Refractorio's engine tests. usage: run.py [suite[:seed] ...]   Each suite runs in its own folder, so they run side by side."""
import subprocess, sys, os, shutil, re, json
from concurrent.futures import ThreadPoolExecutor
FAC = os.environ.get('FACTORIO', '/tmp/w/fac/opt/factorio')
MOD = os.environ.get('MOD', os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'refractorio'))
MOD = os.path.abspath(MOD)
OUT = os.environ.get('OUT', '/tmp/w/rtest/out')
BEYOND = bool(os.environ.get('BEYOND'))
HERE = os.path.dirname(os.path.abspath(__file__))
# Each suite says in its first line how many ticks it needs: -- ticks: 6100
SUITES = HERE + '/refractorio-test/suites/'
TICKS = {f[:-4]: int(re.match(r'-- ticks: (\d+)', open(SUITES + f).readline()).group(1)) for f in sorted(os.listdir(SUITES))}
def run(spec):
    suite, _, seed = spec.partition(':')
    seed = seed or '12345'
    d = f'{OUT}/{suite}-{seed}'
    shutil.rmtree(d, ignore_errors=True); os.makedirs(d + '/mods'); os.makedirs(d + '/wd')
    os.symlink(MOD, d + '/mods/' + (os.path.basename(MOD) if MOD.endswith('.zip') else 'refractorio'))
    shutil.copytree(HERE + '/refractorio-test', d + '/mods/refractorio-test')
    open(d + '/mods/refractorio-test/suite.lua', 'w').write(f'return "{suite}"\n')
    # Suites with `-- beyond` in their second line test what waits for 0.3 behind the gate. BEYOND=1 turns it on for any suite.
    if BEYOND or open(SUITES + suite + '.lua').read().split('\n')[1].startswith('-- beyond'):
        open(d + '/mods/refractorio-test/settings-updates.lua', 'w').write('local s = data.raw["bool-setting"]["ds-beyond-gate"] s.default_value, s.forced_value = true, true\n')
    json.dump({'mods': [{'name': n, 'enabled': True} for n in ('base', 'elevated-rails', 'quality', 'recycler', 'space-age', 'refractorio', 'refractorio-test')]}, open(d + '/mods/mod-list.json', 'w'))
    open(d + '/c.ini', 'w').write(f'[path]\nread-data={FAC}/data\nwrite-data={d}/wd\n')
    base = [FAC + '/bin/x64/factorio', '-c', d + '/c.ini', '--mod-directory', d + '/mods']
    out = ''
    for args in (['--create', d + '/t.zip', '--map-gen-seed', seed], ['--benchmark', d + '/t.zip', '--benchmark-ticks', str(TICKS[suite])]):
        r = subprocess.run(base + args, capture_output=True, text=True, timeout=590)
        out += r.stdout + r.stderr
        if r.returncode: break
    open(d + '/log.txt', 'w').write(out)
    lines = [re.sub(r'^.*?: ?(TEST\w*)', r'\1', l) for l in out.splitlines() if re.search(r'\bTEST', l)]
    lines += [l for l in out.splitlines() if re.search(r'rror|traceback|__refractorio', l) and 'TEST' not in l and 'Checksum' not in l]
    done = any('TEST DONE' in l for l in lines)
    return spec, lines, done
if __name__ == '__main__':
    specs = sys.argv[1:] or list(TICKS)
    good = bad = 0
    with ThreadPoolExecutor(3) as pool:
        for spec, lines, done in pool.map(run, specs):
            print(f'== {spec}' + ('' if done else '  DID NOT FINISH'))
            for l in lines: print('  ', l[:260])
            good += sum(l.startswith('TEST PASS') for l in lines); bad += sum(l.startswith('TEST FAIL') for l in lines) + (not done)
    print(f'{good} passed, {bad} failed')
