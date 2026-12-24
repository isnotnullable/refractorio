-- Every recipe, voltage, cooling, surveying and platform temperature, on a laboratory map.
local L = require("lib")
local SN, out, mk, src, craft = L.SN, L.out, L.mk, L.src, L.craft
script.on_init(function()
  L.info=L.info storage.t={} local t=storage.t
  local ct=game.forces.player.technologies
  out("copper refining waits for another planet",not ct["ds-copper-refining"].enabled,"")
  ct["agricultural-science-pack"].researched=true out("copper refining opens with any planet's science",ct["ds-copper-refining"].enabled,"")
  game.forces.player.research_all_technologies()
  ct["ds-copper-refining"].researched=true
  local s=game.create_surface("lab",{width=1000,height=1000,default_enable_all_autoplace_controls=false})
  s.generate_with_lab_tiles=true s.always_day=true
  s.request_to_generate_chunks({0,0},8) s.force_generate_chunk_requests()
  for _,e in pairs(s.find_entities()) do e.destroy() end
  t.s=s
  -- A wrong/right voltage
  src(s,0,0) t.lvp=mk(s,"small-electric-pole",2,0) t.a2lv=mk(s,"assembling-machine-2",4.5,1.5) craft(t.a2lv,"iron-gear-wheel")
  src(s,30,0) mk(s,"medium-electric-pole",32,0) t.a2mv=mk(s,"assembling-machine-2",34.5,1.5) craft(t.a2mv,"iron-gear-wheel")
  -- wires between tiers
  t.w1=mk(s,"small-electric-pole",60,0) t.w2=mk(s,"medium-electric-pole",63,0)
  t.w1.get_wire_connector(defines.wire_connector_id.pole_copper,true).connect_to(t.w2.get_wire_connector(defines.wire_connector_id.pole_copper,true),false)
  -- dead pole exploit: HV live + dead MV pole on am2
  src(s,90,0) mk(s,"small-electric-pole",92,0) mk(s,"small-electric-pole",94,0) t.ex=mk(s,"assembling-machine-2",96.5,1.5) craft(t.ex,"iron-gear-wheel") mk(s,"medium-electric-pole",98.5,0.5)
  -- higher voltage is accepted
  src(s,120,0) mk(s,"substation",123,0) t.a1hv=mk(s,"assembling-machine-1",126.5,1.5) craft(t.a1hv,"iron-gear-wheel") src(s,150,0) mk(s,"big-electric-pole",153,0) t.fmv=mk(s,"foundry",157.5,.5) t.a3mv=mk(s,"assembling-machine-3",153.5,2.5) craft(t.a3mv,"iron-gear-wheel")
  -- transformer LV -> MV feeding am2
  src(s,0,40) t.tl=mk(s,"small-electric-pole",2,40) t.tr=mk(s,"medium-electric-pole",12,40) t.x=mk(s,"ds-transformer-mv",7,40)
  local C=defines.wire_connector_id
  t.x.get_wire_connector(C.power_switch_left_copper,true).connect_to(t.tl.get_wire_connector(C.pole_copper,true),false)
  t.x.get_wire_connector(C.power_switch_right_copper,true).connect_to(t.tr.get_wire_connector(C.pole_copper,true),false)
  t.ta=mk(s,"assembling-machine-2",14.5,41.5) craft(t.ta,"iron-gear-wheel")
  t.load=mk(s,"electric-energy-interface",12,43) t.load.power_production=0 t.load.power_usage=5e6/60 t.load.electric_buffer_size=1e6
  -- overload on LV
  src(s,40,40) t.op={} for i=0,3 do t.op[#t.op+1]=mk(s,"small-electric-pole",42+i*5,40) end
  t.l=mk(s,"electric-energy-interface",44,42) t.l.electric_interface_mode=defines.electric_interface_mode.secondary_input t.l.power_production=0 t.l.power_usage=20e6/60 t.l.electric_buffer_size=1e7
  -- cooling
  src(s,0,80) mk(s,"medium-electric-pole",2,80)
  t.cold=mk(s,"ds-refrigerated-chest",3.5,80.5) t.warm=mk(s,"ds-refrigerated-chest",60.5,80.5) t.plain=mk(s,"steel-chest",61.5,82.5)
  for _,c in pairs{t.cold,t.warm,t.plain} do c.insert{name="yumako",count=50} end
  t.vault=mk(s,"ds-cryogenic-vault",5.5,83.5) t.vault.insert{name="yumako",count=50}
  t.vchill=s.find_entities_filtered{name="ds-vault-chiller"}[1] t.vchill.set_fluid(1,{name="fluoroketone-cold",amount=190,temperature=-150})
  for i=0,9 do mk(s,"straight-rail",101,81+i*2,{direction=defines.direction.north}) end
  t.loco=mk(s,"locomotive",101,85,{direction=0}) t.wag=mk(s,"ds-refrigerated-wagon",101,92,{direction=0})
  if t.loco then t.loco.insert{name="coal",count=50} end if t.wag then t.wag.insert{name="yumako",count=50} out("train",#t.loco.train.carriages==2,#t.loco.train.carriages) end
  -- every ore machine/recipe
  t.crafts={}
  local where={["ds-crushing"]={"ds-jaw-crusher","small-electric-pole"},["ds-washing"]={"ds-ore-washer","medium-electric-pole"},["ds-separation"]={"ds-ore-centrifuge","ds-high-voltage-tower"},["ds-electrolysis"]={"ds-electrolyser","big-electric-pole"},["smelting"]={"stone-furnace"},["chemistry"]={"chemical-plant","medium-electric-pole"},["crafting"]={"assembling-machine-2","medium-electric-pole"},["crafting-with-fluid"]={"assembling-machine-2","medium-electric-pole"}}
  local n=0
  for name,r in pairs(prototypes.recipe) do if name:sub(1,3)=="ds-" and not name:find("recycling") then for _,c in pairs(r.categories) do local k=type(c)=="string" and c or _ local w=where[k]
    if w then local x,y=(n%12)*12-70,120+math.floor(n/12)*12 n=n+1
      local m=mk(s,w[1],x+.5,y+.5) if w[2] then src(s,x+4,y+4) mk(s,w[2],x+2.5,y+((w[2]=="big-electric-pole" or w[2]=="ds-high-voltage-tower") and 3 or 2.5)) craft(m,name) else m.insert{name="coal",count=5} m.insert{name=r.ingredients[1].name,count=50} end
      t.crafts[name]=m end end end end
  -- platforms
  game.forces.player.unlock_space_platforms()
  t.pl={} for _,loc in pairs{"nauvis","aquilo","vulcanus","fulgora"} do
    local p=game.forces.player.create_space_platform{name=loc,planet="nauvis",starter_pack="space-platform-starter-pack"} p.apply_starter_pack()
    local tt={} for x=-15,15 do for y=-15,15 do tt[#tt+1]={name="space-platform-foundation",position={x,y}} end end p.surface.set_tiles(tt)
    p.space_location=loc
    local ps=p.surface src(ps,-12,-12)
    local q={p=p} q.far=mk(ps,"assembling-machine-3",10.5,10.5) craft(q.far,"iron-gear-wheel") q.near=mk(ps,"assembling-machine-3",-9.5,10.5) craft(q.near,"iron-gear-wheel")
    q.heater=mk(ps,"ds-electric-heater",-13.5,6.5) for y=8,12 do mk(ps,"heat-pipe",-13.5+0,y+.5) end q.pipe=mk(ps,"heat-pipe",-12.5,10.5) mk(ps,"heat-pipe",-11.5,10.5)
    q.ins=mk(ps,"inserter",10.5,6.5)
    t.pl[loc]=q end
  -- prospecting on nauvis
  local n1=game.surfaces.nauvis t.n=n1
  n1.request_to_generate_chunks({0,0},10) n1.force_generate_chunk_requests()
  local pos=n1.find_non_colliding_position("ds-prospector-radar",{0,0},200,1) t.radar=mk(n1,"ds-prospector-radar",pos.x,pos.y)
  local pp=n1.find_non_colliding_position("medium-electric-pole",{pos.x+3,pos.y},8,.5) mk(n1,"medium-electric-pole",pp.x,pp.y) local sp=n1.find_non_colliding_position("electric-energy-interface",{pp.x+1,pp.y+2},4,.5) src(n1,sp.x,sp.y)
  local tp=n1.find_non_colliding_position("ds-survey-terminal",{pos.x-4,pos.y},20,1) t.term=mk(n1,"ds-survey-terminal",tp.x,tp.y)
  local spp=n1.find_non_colliding_position("spidertron",{pos.x+8,pos.y+8},60,1) t.spider=mk(n1,"spidertron",spp.x,spp.y) t.sp0=t.spider.position
  local cnt={} for _,r in pairs(n1.find_entities_filtered{type="resource"}) do cnt[r.name]=(cnt[r.name] or 0)+1 end log("TESTINFO ores "..serpent.line(cnt))
end)
local function spoil(c) local i=c.get_inventory(1) return i[1].valid_for_read and i[1].spoil_percent end
script.on_event(defines.events.on_tick,function(e)
 local t=storage.t local k=e.tick
 if k==60 then remote.call("refractorio","toggle_exploring",t.spider) end
 if k%60==0 and t.vchill.valid then t.vchill.clear_fluid(2) t.vchill.set_fluid(1,{name='fluoroketone-cold',amount=190,temperature=-150}) end
 if k==600 then
  out("am2 on LV stops",t.a2lv.disabled_by_script and t.a2lv.products_finished<3,t.a2lv.products_finished)
  out("am2 on MV runs",not t.a2mv.disabled_by_script and t.a2mv.products_finished>5,t.a2mv.products_finished)
  out("assembler 1 runs on high",not t.a1hv.disabled_by_script and t.a1hv.products_finished>2,t.a1hv.products_finished) out("foundry accepts medium",not t.fmv.disabled_by_script,"") out("assembler 3 refuses medium",t.a3mv.disabled_by_script,t.a3mv.products_finished)
  out("mixed wire cut",t.w1.electric_network_id~=t.w2.electric_network_id,"")
  out("dead pole exploit closed",t.ex.disabled_by_script,t.ex.products_finished)
  out("transformer networks separate",t.tl.electric_network_id~=t.tr.electric_network_id,"")
  out("transformer feeds am2",t.ta.products_finished>5,t.ta.products_finished.." load E "..t.load.energy)
  for n,m in pairs(t.crafts) do if m.name~="assembling-machine-2" and m.name~="chemical-plant" and m.name~="ds-electrolyser" then out("recipe "..n,m.products_finished>0,m.products_finished.." st "..SN[m.status]) end end
  for l,q in pairs(t.pl) do log("TESTINFO "..l.." T="..tostring(remote.call("refractorio","platform_temperature",q.p.index)).." loc="..tostring(q.p.space_location and q.p.space_location.name).." heater="..q.heater.temperature.." pipe="..q.pipe.temperature) end
 end
 if k==3000 then for n,m in pairs(t.crafts) do if m.name=="assembling-machine-2" or m.name=="chemical-plant" or m.name=="ds-electrolyser" then out("recipe "..n,m.products_finished>0,m.products_finished.." st "..SN[m.status]) end end local c,w,p,v=spoil(t.cold),spoil(t.warm),spoil(t.plain),spoil(t.vault)
  out("chest ratio 0.25",math.abs(c/p-0.25)<0.06,c/p) out("unpowered chest ratio 1",math.abs(w/p-1)<0.02,w/p) out("vault ratio 0.1",math.abs(v/p-0.1)<0.06,v/p.." chiller "..t.vchill.status.." hot "..serpent.line(t.vchill.get_fluid(2)))
  if t.wag then local g=t.wag.get_inventory(defines.inventory.cargo_wagon)[1].spoil_percent out("wagon ratio 0.5",math.abs(g/p-0.5)<0.05,g/p) end
  local alive=0 for _,o in pairs(t.op) do if o.valid then alive=alive+1 end end out("overload burned a pole",alive<4,alive.." of 4 left")
  t.ex2=t.vault.destroy() end
 if k==3060 then out("vault companion removed",not t.vchill.valid,"") t.x.destroy() end
 if k==3120 then local g=game.surfaces["ds-grid"] out("transformer parts removed",#g.find_entities()==0,#g.find_entities()) end
 if k==9000 then
  for l,q in pairs(t.pl) do local cold=(l=="aquilo" or l=="fulgora") local hot=l=="vulcanus"
   local info="T="..string.format("%.0f",remote.call("refractorio","platform_temperature",q.p.index)).." pipe="..string.format("%.0f",q.pipe.temperature)
   out(l.." unheated machine",(q.far.custom_status~=nil)==(cold or hot),info) out(l.." heated machine",(q.near.custom_status~=nil)==hot,info) out(l.." inserter",(q.ins.custom_status~=nil)==cold,info) end
  local q=t.pl.vulcanus for i=0,6 do mk(q.p.surface,"ds-radiator",-10+i*3.5,-6) end
  t.pl.aquilo.p.space_location="nauvis" 
  t.temp=true
 end
 if k==20000 then
  out("radiators cool vulcanus",not t.pl.vulcanus.far.custom_status,remote.call("refractorio","platform_temperature",t.pl.vulcanus.p.index))
  out("aquilo platform thaws at nauvis",not t.pl.aquilo.far.custom_status,remote.call("refractorio","platform_temperature",t.pl.aquilo.p.index))
  local s=remote.call("refractorio","survey",t.n.index,"player") out("survey finds ore",s.deposits>0,serpent.line(s))
  local f=t.term.get_control_behavior() out("terminal signals",f and #f.get_section(1).filters>2,f and #f.get_section(1).filters)
  local tags=game.forces.player.find_chart_tags(t.n) out("map tags",#tags>0,#tags)
  local d=t.spider.position out("spidertron moved",math.abs(d.x-t.sp0.x)+math.abs(d.y-t.sp0.y)>60,serpent.line(d))
  L.done()
 end
end)
