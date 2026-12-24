#!/usr/bin/env python3
"""Saves made with Deep Systems 0.1.0 and with plain Space Age, opened in Refractorio."""
import os, shutil, subprocess, json, re, time, signal, glob
from concurrent.futures import ThreadPoolExecutor
FAC='/tmp/w/fac/opt/factorio'; MOD=os.path.abspath(os.environ.get('MOD',os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','refractorio'))); HERE=os.path.dirname(os.path.abspath(__file__))
OLD='/mnt/project-files/deep-systems/deep-systems_0.1.0.zip'
def ini(d): open(d+'/c.ini','w').write(f'[path]\nread-data={FAC}/data\nwrite-data={d}/wd\n')
def mods(d,phase,refr,old):
    m=d+'/mods-'+phase; os.makedirs(m); names=['base','elevated-rails','quality','recycler','space-age','save-fixture']
    if old: shutil.copy(OLD,m); names.append('deep-systems')
    if refr: os.symlink(MOD,m+'/'+(os.path.basename(MOD) if MOD.endswith('.zip') else 'refractorio')); names.append('refractorio')
    shutil.copytree(HERE+'/saves/save-fixture',m+'/save-fixture')
    json.dump({'mods':[{'name':n,'enabled':True} for n in names]},open(m+'/mod-list.json','w')); return m
def run(kind):
    d=os.environ.get('OUT','/tmp/w/rtest/out')+'/save-'+kind; shutil.rmtree(d,ignore_errors=True); os.makedirs(d+'/wd'); os.makedirs(d+'/wd/saves'); ini(d)
    before=mods(d,'before',False,kind=='old'); after=mods(d,'after',True,False)
    x=[FAC+'/bin/x64/factorio','-c',d+'/c.ini']
    out=subprocess.run(x+['--mod-directory',before,'--create',d+'/t.zip','--map-gen-seed','12345'],capture_output=True,text=True).stdout
    json.dump({'name':'t','description':'','tags':[],'max_players':1,'visibility':{'public':False,'lan':False},'require_user_verification':False,'auto_pause':False,'autosave_interval':0,'autosave_slots':1,'allow_commands':'true'},open(d+'/s.json','w'))
    log=open(d+'/server.log','w'); p=subprocess.Popen(x+['--mod-directory',before,'--start-server',d+'/t.zip','--server-settings',d+'/s.json','--port',str(34300+len(kind))],stdout=log,stderr=log)
    saved=d+'/wd/saves/before.zip'
    for _ in range(60):
        time.sleep(1)
        if 'TEST SAVED' in open(d+'/server.log').read(): time.sleep(3); break
    p.send_signal(signal.SIGINT); p.wait(20); out+=open(d+'/server.log').read()
    r=subprocess.run(x+['--mod-directory',after,'--benchmark',saved,'--benchmark-ticks','1500'],capture_output=True,text=True); out+=r.stdout+r.stderr
    open(d+'/log.txt','w').write(out)
    return kind,[re.sub(r'^.*?: ?(TEST\w*)',r'\1',l) for l in out.splitlines() if 'TEST' in l or (re.search('rror|traceback',l) and 'Checksum' not in l and 'EOF on stdin' not in l)]
if __name__=='__main__':
    good=bad=0
    for k,l in ThreadPoolExecutor(2).map(run,['old','vanilla']):
        print('==',k); [print('  ',i[:260]) for i in l]; good+=sum('TEST PASS' in i for i in l); bad+=sum('TEST FAIL' in i for i in l)+('TEST DONE' not in ' '.join(l))
    print(good,'passed,',bad,'failed')
