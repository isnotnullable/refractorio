#!/usr/bin/env python3
"""Ships at the shattered planet in a save made with Refractorio 0.1.1, opened in this version. usage: shattered-save.py <folder of the 0.1.1 mod>"""
import json, os, re, shutil, signal, subprocess, sys, time
FAC = os.environ.get('FACTORIO', '/tmp/w/fac/opt/factorio')
HERE = os.path.dirname(os.path.abspath(__file__))
OLD = os.path.abspath(sys.argv[1])
NEW = os.path.abspath(os.environ.get('MOD', os.path.join(HERE, '..', 'refractorio')))
d = os.environ.get('OUT', '/tmp/w/rtest/out') + '/shattered-save'
shutil.rmtree(d, ignore_errors=True); os.makedirs(d + '/wd/saves')
open(d + '/c.ini', 'w').write(f'[path]\nread-data={FAC}/data\nwrite-data={d}/wd\n')
# While the version number has not been raised yet, the new mod is tested as a copy with a higher one, so that the game sees an update.
version = lambda folder: json.load(open(folder + '/info.json'))['version']
if version(NEW) == version(OLD):
    shutil.copytree(NEW, d + '/newer'); NEW = d + '/newer'
    info = json.load(open(NEW + '/info.json')); info['version'] = '0.2.0'; json.dump(info, open(NEW + '/info.json', 'w'))
def mods(phase, source):
    m = f'{d}/mods-{phase}'; os.makedirs(m)
    os.symlink(source, m + '/refractorio'); shutil.copytree(HERE + '/saves/shattered-fixture', m + '/shattered-fixture')
    json.dump({'mods': [{'name': n, 'enabled': True} for n in ('base', 'elevated-rails', 'quality', 'recycler', 'space-age', 'refractorio', 'shattered-fixture')]}, open(m + '/mod-list.json', 'w'))
    return m
before, after = mods('before', OLD), mods('after', NEW)
x = [FAC + '/bin/x64/factorio', '-c', d + '/c.ini']
out = subprocess.run(x + ['--mod-directory', before, '--create', d + '/t.zip', '--map-gen-seed', '12345'], capture_output=True, text=True).stdout
json.dump({'name': 't', 'description': '', 'tags': [], 'max_players': 1, 'visibility': {'public': False, 'lan': False}, 'require_user_verification': False, 'auto_pause': False,
           'autosave_interval': 0, 'autosave_slots': 1, 'allow_commands': 'true'}, open(d + '/s.json', 'w'))
log = open(d + '/server.log', 'w')
p = subprocess.Popen(x + ['--mod-directory', before, '--start-server', d + '/t.zip', '--server-settings', d + '/s.json', '--port', '34377'], stdout=log, stderr=log)
for _ in range(60):
    time.sleep(1)
    if 'TEST SAVED' in open(d + '/server.log').read(): time.sleep(3); break
p.send_signal(signal.SIGINT); p.wait(20); out += open(d + '/server.log').read()
r = subprocess.run(x + ['--mod-directory', after, '--benchmark', d + '/wd/saves/before.zip', '--benchmark-ticks', '1800'], capture_output=True, text=True); out += r.stdout + r.stderr
open(d + '/log.txt', 'w').write(out)
lines = [re.sub(r'^.*?: ?(TEST\w*)', r'\1', l) for l in out.splitlines() if 'TEST' in l or (re.search('rror|traceback', l) and 'Checksum' not in l and 'EOF on stdin' not in l)]
for l in lines: print('  ', l[:260])
bad = sum(l.startswith('TEST FAIL') for l in lines) + (not any('TEST DONE' in l for l in lines))
print(sum(l.startswith('TEST PASS') for l in lines), 'passed,', bad, 'failed'); sys.exit(bad > 0)
