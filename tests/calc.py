#!/usr/bin/env python3
"""Recipe calculations on the game's own data dump: reachability, loops, recycling and ore cost per science pack."""
import json, os, shutil, subprocess, sys
import numpy as np
from scipy.optimize import linprog
FAC='/tmp/w/fac/opt/factorio'; MOD=os.path.abspath(os.environ.get('MOD',os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','refractorio')))
d=os.environ.get('OUT','/tmp/w/rtest/out')+'/calc'; shutil.rmtree(d,ignore_errors=True); os.makedirs(d+'/mods'); os.symlink(MOD,d+'/mods/'+(os.path.basename(MOD) if MOD.endswith('.zip') else 'refractorio'))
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
def matrix(D,names,bonus=0,every=0):
    items={};rows=[];A=[]
    for j,n in enumerate(names):
        r=D['recipe'][n]
        for i in r.get('ingredients') or []: A.append((items.setdefault(i['name'],len(items)),j,-i['amount']))
        for p in r.get('results') or []:
            f=every+(bonus if (r.get('allow_productivity') and not n.endswith('recycling')) else 0)
            A.append((items.setdefault(p['name'],len(items)),j,amt(p)+max(0,amt(p)-p.get('ignored_by_productivity',0))*f))
    m=np.zeros((len(items),len(names)))
    for a,b,c in A: m[a,b]+=c
    return items,m
def ok(D,n): r=D['recipe'][n]; return not r.get('parameter') and (r.get('ingredients') or r.get('results'))
# 1 nothing from nothing
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','tools'))
from elements import ELEMENTS
from materials import DECAY, MATERIALS
metals=['steel-plate','iron-ore','copper-ore','ds-alumina','ds-lead-concentrate','ds-platinum-group-metals','uranium-235','uranium-238','ds-uranium-233','ds-plutonium-238','ds-bronze-bearing','ds-fertiliser']
metals+=[e['proto'] for e in ELEMENTS if e['proto'] and e['proto'] not in ('carbon','sulfur')]+['ds-'+m['name'] for m in MATERIALS]
metals=list(dict.fromkeys(metals))
for a,(m,b_) in DECAY.items(): M['recipe']['decay '+a]={'name':'decay '+a,'ingredients':[{'name':a,'amount':1}],'results':[{'name':b_,'amount':1}]}
# Air comes from nowhere, and water is free, so gases may appear; everything else may not.
AIR={'ds-hydrogen','ds-oxygen','ds-nitrogen','ds-helium','ds-argon','ds-neon','ds-krypton','ds-xenon','ds-rare-gas'}
def gain(D,bonus,every=0,more=[]):
    # Things that grow or fall from the sky feed no loop here, because they have no recipe.
    names=[n for n in D['recipe'] if ok(D,n) and not n.startswith('ds-air-') and n!='ds-water-electrolysis']; items,m=matrix(D,names,bonus,every); res={}
    for x in metals+more:
        if x not in items or x in AIR or x=='ds-phosphorus': continue  # phosphorus grows, like the spoilage it comes from
        s=linprog(-m[items[x]],A_ub=-m,b_ub=np.zeros(len(items)),A_eq=np.ones((1,len(names))),b_eq=[1],bounds=(0,None),method='highs')
        if s.status==0 and -s.fun>1e-7: res[x]=(round(-s.fun,5),[names[i] for i in np.argsort(-s.x)[:6] if s.x[i]>1e-6])
    return res
g=gain(M,0); out('no loop makes metal from nothing',not g,g)
g1,gv=gain(M,.5),gain(V,.5); out('nor with +50% productivity, beyond what vanilla allows',set(g1)<=set(gv),{k:v for k,v in g1.items() if k not in gv} or f'vanilla has {len(gv)}')
# The productivity of a dimension works on every recipe, even on those that take no modules.
g2=gain(M,.5,.15,['barrel','fluoroketone-cold','fluoroketone-hot','iron-plate','copper-plate']); out('nor with the +15% of a dimension on top',set(g2)<=set(gv),{k:v for k,v in g2.items() if k not in gv} or 'none')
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
# With the highest bonus, +300%, no recipe that takes productivity may give back more than it takes. Vanilla's own recipes are left alone.
rich=[]
for n,r in M['recipe'].items():
    if not n.startswith('ds-') or not r.get('allow_productivity') or len(r.get('results') or [])!=1: continue
    q=M['recipe'].get(r['results'][0]['name']+'-recycling')
    if not q: continue
    use={i['name']:i['amount'] for i in r['ingredients']}
    for p in q['results']:
        if p['name'] in use and 4*amt(p)*amt(r['results'][0])>use[p['name']]+1e-9: rich.append((n,p['name'],4*amt(p)*amt(r['results'][0]),use[p['name']]))
out('nor more than it used, even with +300% productivity',not rich,rich)
def paths(x):
    if isinstance(x,dict):
        for v in x.values(): yield from paths(v)
    elif isinstance(x,list):
        for v in x: yield from paths(v)
    elif isinstance(x,str) and x.startswith('__') and x.endswith(('.png','.ogg')): yield x
known=set(paths(V)); lost_=sorted({x for x in paths(M) if not (os.path.exists(MOD+x[len('__refractorio__'):]) if x.startswith('__refractorio__') else x in known)}) if not MOD.endswith('.zip') else []
out('every picture and sound exists',not lost_,lost_)  # the engine without graphics does not look for them
b={p['name'] for p in M['recipe']['battery-recycling']['results']}; out('batteries give lead back, not iron','ds-lead-plate' in b and 'iron-plate' not in b,b)
# A recipe opens with a technology that already leads through everything it is made of.
def before(t,seen):
    for p in M['technology'][t].get('prerequisites') or []:
        if p not in seen: seen.add(p); before(p,seen)
    return seen
for recipe,tech,wants in (('concrete','concrete','ds-wash-magnetite'),('ds-deep-drill','ds-prospecting','electric-mining-drill'),('ds-irradiation-chamber','ds-isotopes','processing-unit')):
    had={e.get('recipe') for t in before(tech,set())|{tech} for e in M['technology'][t].get('effects') or []}
    out(f'{recipe} opens when its parts can be made',recipe in had and wants in had,wants)
# 3 every byproduct has an outlet, every item a source and a use, every byproduct element one job
dump={M['recipe'][n]['ingredients'][0]['name'] for n in M['recipe'] if n.startswith(('ds-dump-','ds-vent-'))}
own=lambda n:n.startswith('ds-') and not n.startswith(('ds-dump-','ds-vent-')) and not n.endswith('-recycling')
by=set()
for n in M['recipe']:
    r=M['recipe'][n]; res_=r.get('results') or []
    if own(n) and len(res_)>1:
        main=r.get('main_product') or res_[0]['name']
        by|={p['name'] for p in res_ if p['name']!=main and p['name'] not in {i['name'] for i in r.get('ingredients') or []}}
by-={'iron-ore','uranium-238','uranium-235','fluoroketone-hot','holmium-solution','depleted-uranium-fuel-cell'}
# A barrel is emptied, and what was in it has to have an outlet.
dump|={M['recipe'][n]['ingredients'][0]['name'] for n in M['recipe'] if n.startswith('empty-') and any(p['name'] in dump for p in M['recipe'][n]['results'])}
out('every byproduct has an outlet',by<=dump,by-dump or len(by))
made={};used={}
for n,r in M['recipe'].items():
    if n.startswith(('ds-dump-','ds-vent-')) or n.endswith('-recycling') and n!='scrap-recycling' or 'barrel' in n: continue
    for p in r.get('results') or []: made.setdefault(p['name'],[]).append(n)
    for i in r.get('ingredients') or []: used.setdefault(i['name'],[]).append(n)
mined={p['name'] for e in M['resource'].values() for p in (e['minable'].get('results') or [{'name':e['minable'].get('result')}]) if p['name']}
import re
code=''.join(open(os.path.join(p,f)).read() for p,_,fs in os.walk(MOD) for f in fs if f.endswith('.lua') and f not in ('elements.lua','materials.lua')) if not MOD.endswith('.zip') else ''
new_=[e['proto'] for e in ELEMENTS if e['proto'].startswith('ds-')]+['ds-'+m['name'] for m in MATERIALS]
out('every new item has a source',not [n for n in new_ if n not in made and n not in mined],[n for n in new_ if n not in made and n not in mined])
fuels={n for t in ('item','fluid') for n,i in M[t].items() if i.get('fuel_value')}
idle=[n for n in new_ if n not in used and n not in fuels and n not in shared_jobs] if (shared_jobs:=set(re.findall(r'ds%-job "([^"]+)"'.replace('%',''),code))) is not None else []
out('every new item has a use',not idle,idle)
names_={}
for f in os.listdir(MOD+'/locale/en') if not MOD.endswith('.zip') else []:
    head=None
    for l in open(MOD+'/locale/en/'+f):
        l=l.strip()
        if l.startswith('['): head=l[1:-1]
        elif '=' in l: k,v=l.split('=',1); names_.setdefault(head,{})
        if '=' in l and not l.startswith('['):
            if k in names_[head]: names_.setdefault('double',{})[head+'.'+k]=f
            names_[head][k]=v
if names_:
    entity_types={e for e in M if e in {'assembling-machine','furnace','resource','container','electric-pole','accumulator','radar','mining-drill','reactor','generator','burner-generator','electric-energy-interface','thruster','ammo-turret','electric-turret','lab','inserter','wall','heat-pipe','boiler','solar-panel','construction-robot','logistic-robot','power-switch','simple-entity-with-owner','cargo-wagon','cargo-bay','pipe-to-ground','constant-combinator','projectile'}}
    lost=[]
    def has(section,n): return n in names_.get(section,{})
    for n,r in M['recipe'].items():
        if not own(n) or r.get('localised_name') or r.get('hidden') or 'barrel' in n: continue
        res_=r.get('results') or []; main=r.get('main_product') or (len(res_)==1 and res_[0]['name']) or ''
        if not (has('recipe-name',n) or main==n and (has('item-name',n) or has('fluid-name',n) or has('entity-name',n) or has('equipment-name',n))): lost.append('recipe '+n)
    for t_ in ('item','fluid','capsule','ammo','tool','item-with-entity-data'):
        for n,i in M.get(t_,{}).items():
            if n.startswith('ds-') and not i.get('localised_name') and not i.get('hidden') and 'barrel' not in n and not (has('item-name',n) or has('fluid-name',n) or has('entity-name',i.get('place_result') or '')): lost.append(t_+' '+n)
    for t_ in entity_types:
        for n,i in M.get(t_,{}).items():
            if n.startswith('ds-') and not i.get('localised_name') and not i.get('hidden') and not has('entity-name',n): lost.append(t_+' '+n)
    for n,i in M['technology'].items():
        if n.startswith('ds-') and not (i.get('localised_name') or has('technology-name',n)) : lost.append('technology '+n)
        if n.startswith('ds-') and not (i.get('localised_description') or has('technology-description',n)) : lost.append('technology text '+n)
    out('everything has a name',not lost,lost); out('no name is given twice','double' not in names_,names_.get('double'))
    taught={e['recipe'] for t_ in M['technology'].values() for e in t_.get('effects') or [] if e['type']=='unlock-recipe'}
    untaught=[n for n,r in M['recipe'].items() if own(n) and n not in taught and not r.get('enabled') and r.get('enabled') is not None and not r.get('hidden') and 'barrel' not in n]
    out('a technology opens every recipe',not untaught,untaught)
# 4 ore per science pack
ores={'iron-ore':1,'copper-ore':1}; mins={'ds-magnetite':1,'ds-hematite':1,'ds-chalcopyrite':1,'ds-galena':1,'ds-bauxite':1}
free=['spoilage','biter-egg','ds-brine','ds-cassiterite','water','stone','coal','crude-oil','wood','steam','calcite','uranium-ore','raw-fish']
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
