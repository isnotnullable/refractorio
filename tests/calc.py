#!/usr/bin/env python3
"""Recipe calculations on the game's own data dump: reachability, loops, recycling and ore cost per science pack."""
import json, os, shutil, subprocess, sys
import numpy as np
from scipy.optimize import linprog
FAC='/tmp/w/fac/opt/factorio'; MOD=os.environ.get('MOD','/tmp/w/src/mods/refractorio')
d='/tmp/w/rtest/out/calc'; shutil.rmtree(d,ignore_errors=True); os.makedirs(d+'/mods'); os.symlink(MOD,d+'/mods/'+(os.path.basename(MOD) if MOD.endswith('.zip') else 'refractorio'))
json.dump({'mods':[{'name':n,'enabled':True} for n in ('base','elevated-rails','quality','recycler','space-age','refractorio')]},open(d+'/mods/mod-list.json','w'))
open(d+'/c.ini','w').write(f'[path]\nread-data={FAC}/data\nwrite-data={d}\n')
subprocess.run([FAC+'/bin/x64/factorio','-c',d+'/c.ini','--mod-directory',d+'/mods','--dump-data'],capture_output=True)
M=json.load(open(d+'/script-output/data-raw-dump.json')); V=json.load(open('/tmp/w/vanilla.json')); json.dump(M,open(d+'/mod.json','w'))
good=bad=0
def out(n,ok,i=''):
    global good,bad; good+=ok; bad+=not ok; print('  TEST','PASS' if ok else 'FAIL',n,'|',i)
def amt(r):
    a=r.get('amount'); a=(r['amount_min']+r['amount_max'])/2 if a is None else a
    return (a+r.get('extra_count_fraction',0))*r.get('independent_probability',1)*((r['shared_probability']['max']-r['shared_probability']['min']) if 'shared_probability' in r else 1)
def matrix(D,names,bonus=0):
    items={};rows=[];A=[]
    for j,n in enumerate(names):
        r=D['recipe'][n]
        for i in r.get('ingredients') or []: A.append((items.setdefault(i['name'],len(items)),j,-i['amount']))
        for p in r.get('results') or []:
            f=1+bonus if (r.get('allow_productivity') and not n.endswith('recycling')) else 1
            A.append((items.setdefault(p['name'],len(items)),j,amt(p)*f))
    m=np.zeros((len(items),len(names)))
    for a,b,c in A: m[a,b]+=c
    return items,m
def ok(D,n): r=D['recipe'][n]; return not r.get('parameter') and (r.get('ingredients') or r.get('results'))
# 1 nothing from nothing
metals=['iron-plate','copper-plate','steel-plate','ds-lead-plate','ds-aluminium-plate','ds-silver','ds-gold','ds-gallium','iron-ore','copper-ore','ds-lead-concentrate','ds-alumina','ds-platinum-group-metals','ds-magnesium','ds-silicon']
def gain(D,bonus):
    # Things that grow or fall from the sky feed no loop here, because they have no recipe.
    names=[n for n in D['recipe'] if ok(D,n)]; items,m=matrix(D,names,bonus); res={}
    for x in metals:
        if x not in items: continue
        s=linprog(-m[items[x]],A_ub=-m,b_ub=np.zeros(len(items)),A_eq=np.ones((1,len(names))),b_eq=[1],bounds=(0,None),method='highs')
        if s.status==0 and -s.fun>1e-7: res[x]=(round(-s.fun,5),[names[i] for i in np.argsort(-s.x)[:6] if s.x[i]>1e-6])
    return res
g=gain(M,0); out('no loop makes metal from nothing',not g,g)
g1,gv=gain(M,.5),gain(V,.5); out('nor with +50% productivity, beyond what vanilla allows',set(g1)<=set(gv),{k:v for k,v in g1.items() if k not in gv} or f'vanilla has {len(gv)}')
# 2 recycling never returns an ingredient that another recipe for the same item leaves out
wrong=[]
for n,r in M['recipe'].items():
    if not n.endswith('-recycling') or not r.get('ingredients') or n=='scrap-recycling': continue
    it=r['ingredients'][0]['name']; back={p['name']:amt(p) for p in r['results']}
    if it in back: continue
    for k,q in M['recipe'].items():
        if k.endswith('-recycling'): continue
        c=[p for p in q.get('results') or [] if p['name']==it]
        if len(c)==1 and len(q['results'])==1:
            use={i['name']:i['amount']/amt(c[0]) for i in q.get('ingredients') or []}
            for b,a in back.items():
                if b.startswith('ds-') and use.get(b,0)<a-1e-9: wrong.append((k,b))
out('recycling returns no metal a recipe did not use',not wrong,wrong)
b={p['name'] for p in M['recipe']['battery-recycling']['results']}; out('batteries give lead back, not iron','ds-lead-plate' in b and 'iron-plate' not in b,b)
# 3 every byproduct has a dump, every ds item a use
dump={M['recipe'][n]['ingredients'][0]['name'] for n in M['recipe'] if n.startswith('ds-dump-')}
by={p['name'] for n in M['recipe'] if n.startswith(('ds-crush-','ds-wash-','ds-centrifuge-','ds-leach','ds-olivine-red','ds-refine')) for p in (M['recipe'][n]['results'][1:])}-{'iron-ore'}
out('every byproduct can be dumped',by<=dump,by-dump)
# 4 ore per science pack
ores={'iron-ore':1,'copper-ore':1}; mins={'ds-magnetite':1,'ds-hematite':1,'ds-chalcopyrite':1,'ds-galena':1,'ds-bauxite':1}
free=['water','stone','coal','crude-oil','wood','steam','calcite','uranium-ore','raw-fish']
def cost(D,pack,src,foundry,hematite=True):
    skip=('recycling','bacteria','asteroid','lava')
    def use(n):
        r=D['recipe'][n]; c=r.get('categories') or ['crafting']
        if not ok(D,n) or any(s in n for s in skip) or n.startswith('ds-improvised') : return False
        if not foundry and set(c)<={'metallurgy','electromagnetics','organic','cryogenics'}: return False
        if not hematite and 'hematite' in n: return False
        return True
    names=[n for n in D['recipe'] if use(n)]; items,m=matrix(D,names)
    ex=[i for i in list(src)+free if i in items]; k=len(names)
    A=np.hstack([m,np.zeros((len(items),len(ex)))]); 
    for j,i in enumerate(ex): A[items[i],k+j]=1
    want=np.zeros(len(items)); want[items[pack]]=1
    c=np.array([1e-6]*k+[1 if i in src else 1e-6 for i in ex])
    s=linprog(c,A_ub=-A,b_ub=-want,bounds=(0,None),method='highs'); return s.fun if s.status==0 else None
rows=[]
for p in ['automation','logistic','military','chemical','production','utility']:
    n=p+'-science-pack'; v=cost(V,n,ores,False); a=cost(M,n,mins,False); mag=cost(M,n,mins,False,False); vf=cost(V,n,ores,True); af=cost(M,n,mins,True,False)
    rows.append((p,v,a,mag,vf,af)); print(f'  TESTINFO ore per {p} pack: vanilla {v:.1f}, mod {a:.1f} (magnetite only {mag:.1f}); melting in foundries vanilla {vf:.1f}, mod {af:.1f}')
out('ore per pack stays above vanilla at each stage',all(r[2]>r[1] and r[5]>r[4] for r in rows)); out('and below four times vanilla',all(r[3]<4*r[1] for r in rows))
print(good,'passed,',bad,'failed')
