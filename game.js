// All positions are world pixels. Actor origins are at the feet. Y increases downward.
const $=id=>document.getElementById(id), canvas=document.querySelector('canvas'), c=canvas.getContext('2d');
const source='<!doctype html>'+document.documentElement.outerHTML;
const clone=v=>JSON.parse(JSON.stringify(v)), clamp=(v,a,b)=>Math.max(a,Math.min(b,v));
const defaults={
 style:"cel",
 rules:{shift:.5,jump:735,speed:335,dash:190,echo:3,wind:1,damage:1},
 // Platforms [left,top,width], spawns [kind,x,footY], bell and memory [x,footY].
 rooms:[
 {name:'The Sunken Walk',line:'We tied bells to the roofs so the boats could find us.',
 ledges:[[265,455,235],[585,350,240],[960,445,285]],mobs:[['beetle',710,605]],bell:[1120,445],memory:[705,315]},
 {name:'A House of Wings',line:'My brother learned to whistle our address.',
 ledges:[[40,440,240],[415,330,230],[755,465,230],[1015,290,235]],mobs:[['bat',630,275],['beetle',885,605]],bell:[1130,290],memory:[155,395]},
 {name:'The Drowned Choir',line:'When the water took the street, he whistled all night.',
 ledges:[[185,425,250],[535,270,215],[860,415,285]],mobs:[['beetle',520,605],['bat',800,265],['bellguard',1050,605]],bell:[640,270],memory:[1040,380]},
 {name:'The Empty Ferry',line:'The ferryman heard him. So did the keeper of the tower.',
 ledges:[[80,355,215],[395,490,205],[705,340,215],[1000,480,230]],mobs:[['bat',370,250],['bat',970,285],['hunter',810,605],['beetle',560,605]],bell:[1115,480],memory:[185,315]},
 {name:'The High Belfry',line:'I still whistle it sometimes. Just to see who answers.',
 ledges:[[120,415,245],[920,415,245]],mobs:[['warden',965,605]],bell:[640,605],memory:[640,245]}
 ]};
let design=JSON.parse($('build').textContent)||clone(defaults);
const floor=[0,605,1280], step=1/120, gold='#f8d594', mint='#94fff0', red='#ff6972';
let mode='title',level=0,p,enemies,shots,fx,historyPath,ghost,ghostAt,clock=0,time=0,shake=0,stop=0,notice='',noticeT=0,damageFlash=0;
let duet=false,fallen=[];
const seals=[455,825];
const onSeal=(a,x)=>a&&a.dark===(x===seals[1])&&Math.abs(a.x-x)<65&&a.y>=598;
const interlude=()=>level===4&&enemies[0]?.sealed;
const puzzle=()=>level===2&&!enemies.length&&!duet||interlude();
// Use the same interaction area for the prompt and the actual input.
function atBell(){
 const [bx,by]=room().bell;
 return near(room().bell,82)||room().ledges.some(([x,y,w])=>
  y===by&&p.y===y&&bx>=x&&bx<=x+w&&p.x>=x-10&&p.x<=x+w+10);
}
const skyName=dark=>dark?'Dusk':'Dawn';
const skyInk=dark=>dark?'#b6a6ff':gold;
const shiftKey=()=>gamepad?'LB':'L';
// 0 = common stone, 1 = sun, 2 = moon. Bind to the ledge index so edits travel with it.
const worlds=[[1,2,0],[1,2,1,0],[1,0,2],[2,1,2,0],[1,2]];
function solid(i,j,dark){return !worlds[i][j]||worlds[i][j]===(dark?2:1)}
function shiftSky(){
 if(p.shift>0)return;
 p.dark=!p.dark;p.shift=rules().shift;p.wave=.36;stats.shifts++;
 p.origin=[p.x,p.y-40];beat=0;nextNote=0;
 burst(p.x,p.y-40,skyInk(p.dark),34,320);
 tone(p.dark?620:196,.45,.14,'sine',p.dark?147:880);
 if(!p.dark)chime(523);
 for(const e of enemies){
  if(e.kind==='hunter'){
   e.phase='warn';e.timer=e.total=.72*rules().wind;e.dir=Math.sign(p.x-e.x)||1;
   e.move=p.dark?'shot':'rush';
  }
 }
}
function duetHint(){
 const wrong=seals.findIndex(x=>Math.abs(p.x-x)<65&&p.y>=598&&!onSeal(p,x));
 if(wrong>=0)return 'Press '+shiftKey()+' to shift to '+skyName(wrong===1)+' for this circle.';
 const here=seals.findIndex(x=>onSeal(p,x));
 const path=ghost?ghost.slice(ghostAt):historyPath;
 const recorded=seals.map(x=>path.some(a=>onSeal(a,x)));
 if(here>=0&&recorded[1-here]){
  if(ghost)return 'Stay here. Your echo will light the other circle.';
  return gamepad?'Stay here. Press RB, then X for Reprise.':'Stay here. Press Q, then J for Reprise.';
 }
 if(ghost&&!recorded.some(Boolean))return 'No circles left in this replay. Wait for it to finish and try again.';
 if(recorded.some(Boolean)){
  const target=here>=0?1-here:recorded[0]?1:0;
  return 'Run to the '+(target?'right circle in Dusk':'left circle in Dawn')+' and stay there.   '+shiftKey()+'  Shift';
 }
 return 'Stand in the left circle in Dawn or the right in Dusk. Your echo is recording.';
}
let collected=[],stats,previous=null,selected=0,helpBack='title',winT=0,studioBack,debug=false;
const room=()=>design.rooms[level], rules=()=>design.rules;
let gamepad=false,padKeys=new Set();
const keys=new Set(), taps=new Set(), held=(...a)=>a.some(k=>keys.has(k)||padKeys.has(k)), hit=(...a)=>a.some(k=>taps.has(k));
let ac,bus,muted=false,nextNote=0,beat=0;
function unlock(){
 if(!ac && window.AudioContext){ac=new AudioContext();bus=ac.createGain();bus.gain.value=muted?0:.46;bus.connect(ac.destination)}
 if(ac?.state==='suspended')ac.resume();
}
function tone(freq,duration,vol=.12,type='sine',end=freq,delay=0){
 if(!ac||muted)return;
 const osc=ac.createOscillator(),g=ac.createGain(),t=ac.currentTime+delay;
 osc.type=type;osc.frequency.setValueAtTime(freq,t);osc.frequency.exponentialRampToValueAtTime(end,t+duration);
 g.gain.setValueAtTime(.0001,t);g.gain.exponentialRampToValueAtTime(vol,t+.012);
 g.gain.exponentialRampToValueAtTime(.0001,t+duration);
 osc.connect(g);g.connect(bus);osc.start(t);osc.stop(t+duration+.02);
}
const motif=[293.66,349.23,440,392,587.33];
function chime(f,delay=0){
 [1,2.01,2.72,4.19].forEach((r,i)=>tone(f*r,3-i*.46,.19/(1+i),'sine',f*r*.997,delay));
}
function score(){
 if(!ac||ac.currentTime<nextNote||mode!=='play')return;
 const bass=[73.42,58.27,87.31,65.4][Math.floor(beat/8)%4];
 if(beat%8===0){tone(bass,4,.13);tone(bass*1.5,3.8,.065)}
 if(p.dark){
  if(beat%4===0){tone(bass*1.005,2.4,.105,'triangle');tone(bass*3,2.9,.046,'sine',bass*2.96)}
  if(beat%8===7)tone(bass*6,.52,.045,'sine',bass*8);
 }else if(beat%2===0)tone(motif[[0,2,1,3,2,1,0,4][beat/2%8]],1.9,.046);
 if(!p.dark&&beat%4===1)tone(bass*6,1.65,.055,'triangle');
 if(level===4){tone(130,.28,.13,'triangle',39);tone(bass*2,.33,.05)}
 beat++;nextNote=ac.currentTime+(level===4?.29:.48);
}
function say(s,t=2){notice=s;noticeT=t}
function burst(x,y,color,n=15,v=200){
 for(let i=0;i<n;i++){
  const a=Math.random()*6.28,r=Math.random()*v,d=.2+Math.random()*.43;
  fx.push({x,y,vx:Math.cos(a)*r,vy:Math.sin(a)*r-35,color,d,life:d});
 }
}
function enemy([kind,x,y]){
 const hp={beetle:3,bat:2,bellguard:6,hunter:9,warden:36}[kind];
 return {pools:kind==='warden'?[18,18]:null,kind,x,y,hp,max:hp,home:y,gait:0,dir:-1,timer:1.4,age:0,phase:'approach',cycle:0,flash:0,marked:0,echoHit:0,
 h:{beetle:47,bat:56,hunter:105,bellguard:92,warden:166}[kind],w:{beetle:33,bat:30,hunter:38,bellguard:36,warden:57}[kind]};
}
function start(i,fresh=false){
 if(fresh)collected=[];
 duet=false;fallen=[];level=i;mode='play';selected=0;clock=shake=stop=damageFlash=noticeT=winT=0;
 stats={room:room().name,seconds:0,hits:0,parries:0,shifts:0,echoes:0,echoDamage:0};
 p={spiritTime:0,poseFrame:1,motion:"idle",distance:0,land:0,flinch:0,second:0,death:0,shift:0,wave:0,dark:false,blade:false,x:105,y:605,dir:1,vy:0,on:true,air:1,coyote:.09,buffer:0,health:6,inv:0,dash:0,cool:0,swing:0,reload:0,id:0,charge:1,run:0};
 enemies=room().mobs.map(enemy);shots=[];fx=[];historyPath=[];ghost=null;beat=0;
 chime(motif[i]/2);
 say(['Shift between Dawn and Dusk. Look for sun and moon marks.','The Hollow Singer only takes form in Dusk.','Dusk cuts through the Sentinel’s gilded armor.','The Mirror Hunter counters each shift.','Twin Regents  ·  Bring both to half strength, then break their seal.'][i],4);
}
function hurt(x){
 if(mode!=='play'||p.inv>0||p.dash>0)return;
 p.flinch=.23;p.health--;stats.hits++;p.inv=1.15;damageFlash=.32;shake=9;
 p.x=clamp(p.x+(p.x<x?-42:42),24,1256);
 burst(p.x,p.y-32,red);tone(180,.32,.24,'triangle',38);
 if(p.health<=0){mode='dead';p.poseFrame=271;p.motion='death';selected=0;previous=clone(stats)}
}
function wound(e,n,echo=false,reflected=false,dark=p.dark){
 if(e.hp<=0||e.sealed)return;
 if(e.kind==='bat'&&!dark)return;
 if(e.kind==='bellguard'&&!dark&&!reflected){
  say('Gilded armor. Shift to Dusk to pierce it.',1.5);burst(e.x,e.y-50,gold,7);return;
 }
 if(e.pools){
  const k=Number(dark),other=1-k,limit=duet?0:9;
  if(e.pools[k]<=limit){
   say('Shift to '+skyName(!dark)+' to strike the other Regent.',1.6);return
  }
  n=Math.min(n,e.pools[k]-limit);
  e.pools[k]-=n;
  if(!e.pools[k]&&e.pools[other]>0)e.revive=10;
  else if(e.pools[k]===9&&!duet&&e.pools[other]>9)say('One seal broken. Strike the '+skyName(!dark)+' Regent.',3);
 }
 e.hp-=n;e.flash=.13;shake=Math.max(shake,4);stop=.046;
 if(echo)stats.echoDamage+=n;
 else p.charge=Math.min(1,p.charge+.19);
 burst(e.x,e.y-e.h*.5,echo?mint:gold,12);tone(440,.13,.13,'triangle',88);
 if(e.kind==='warden'&&e.hp<=e.max/2&&e.hp+n>e.max/2){
  e.sealed=true;e.hp=e.max/2;e.timer=3.4;e.phase='sealed';e.x=640;e.y=382;
  ghost=null;p.replay=null;historyPath=[];shots=[];p.charge=1;duet=false;
  say('The Regents are sealed. Light both circles across worlds.',4);
  chime(110);burst(e.x,e.y-86,red,60,500)
 }
 if(e.hp<=0){fallen.push({...e,death:0,dark:p.dark});burst(e.x,e.y-e.h*.5,gold,36,350);chime(220);shake=8}
}
function strike(a,echo){
 if(!striking(a))return;
 const tag=echo?'echoHit':'marked';
 for(const e of enemies){
  let d=(e.x-a.x)*a.dir;
  if(e[tag]!==a.id&&d>=-e.w-12&&d<e.w+(a.blade?151:114)&&e.y>=a.y-89&&e.y-e.h<=a.y+6){
   e[tag]=a.id;wound(e,rules().damage*(a.blade?2:1),echo,false,a.blade);
  }
 }
 for(const b of shots){
  if(!b.friendly&&Math.abs(b.x-a.x-50*a.dir)<80&&Math.abs(b.y-a.y+43)<55){
   const target=enemies.filter(e=>e.hp>0).sort((u,v)=>Math.abs(u.x-b.x)-Math.abs(v.x-b.x))[0];
   if(!target)continue;
   const angle=Math.atan2(target.y-target.h/2-b.y,target.x-b.x);
   b.friendly=true;b.dark=a.dark;b.vx=720*Math.cos(angle);b.vy=720*Math.sin(angle);
   stats.parries++;burst(b.x,b.y,mint);chime(880);say('Return to sender',.75);
  }
 }
}
function fire(e,offset=0){
 const x=e.x,y=e.y-e.h*.57,a=Math.atan2(p.y-35-y,p.x-x)+offset,s=e.kind==='bat'?235:315;
 shots.push({x,y,vx:s*Math.cos(a),vy:s*Math.sin(a)});
}
function tickEnemy(e,dt){
 const boss=e.kind==='warden',bat=e.kind==='bat',small=e.kind==='beetle';
 const rage=boss&&e.hp<=e.max/2, dx=p.x-e.x,dist=Math.abs(dx);
 if(bat&&!p.dark)return;
 if(boss&&e.revive>0){
  e.revive-=dt;
  if(e.revive<=0&&e.pools.includes(0)){
   e.pools[e.pools.indexOf(0)]=5;e.hp+=5;say('The other twin restored its fallen sibling.',2.5)
  }
 }
 e.age+=dt;e.timer-=dt;e.flash-=dt;
 if(e.sealed){
  e.y=365+Math.sin(e.age*2)*12;
  if(e.timer<=0){fire(e);e.timer=2.3}
  return;
 }
 if(e.phase==='approach'){
  e.dir=Math.sign(dx)||1;
  if(bat){
   e.x+=clamp(dx,-95,95)*dt;
   e.y+=(clamp(p.y-93,155,e.home+130)+24*Math.sin(e.age*3)-e.y)*dt*1.6;
  }else{
   const surface=[floor,...room().ledges].find(([x,y,w])=>Math.abs(y-e.y)<1&&e.x>=x&&e.x<=x+w)||floor;
   if(dist>(small?56:100))e.x=clamp(e.x+e.dir*dt*(small?103:rage?165:90),surface[0]+25,surface[0]+surface[2]-25);
  }
  if(e.timer<=0){
   e.move=boss&&p.dark&&e.cycle%3!==2?'shot':bat?'shot':small?'rush':boss&&e.cycle%3===2?'quake':dist>325?'shot':e.cycle%2?'rush':'slam';
   e.cycle++;e.phase='warn';e.timer=e.total=(rage?.56:small?.62:.9)*rules().wind*(boss&&e.pools[Number(!p.dark)]<e.pools[Number(p.dark)]?.78:1);
   e.target=p.x;
   if(boss)tone(85,e.timer,.18,'triangle',170);
  }
 }else if(e.phase==='warn'&&e.timer<=0){
  e.armored=false;e.chain=0;e.phase='attack';e.timer=e.move==='rush'?.38:.19;
  if(e.move==='shot'){fire(e);if(rage){fire(e,.28);fire(e,-.28)}}
  if(e.move==='quake'||e.move==='slam'){shake=12;tone(106,.52,.32,'triangle',29);burst(e.move==='quake'?e.target:e.x,e.y,red,45,480)}
 }else if(e.phase==='attack'){
  if(e.move==='rush'){
   let surface=[floor,...room().ledges].find(([x,y,w])=>e.y===y&&e.x>=x&&e.x<=x+w)||floor;
   e.x=clamp(e.x+e.dir*dt*(small?635:915),surface[0]+23,surface[0]+surface[2]-23);
   if(Math.abs(e.x-p.x)<e.w+16&&p.y>e.y-e.h&&p.y-64<e.y)hurt(e.x);
  }
  if(e.move==='slam'&&dist<(boss?192:132)&&p.y>=e.y-85&&p.y<=e.y+60)hurt(e.x);
  if(e.move==='quake'&&[-300,0,300].some(o=>Math.abs(p.x-e.target-o)<66))hurt(e.x);
  if(e.timer<=0){e.phase='recover';e.timer=e.recovery=rage?.38:.72}
 }else if(e.phase==='recover'&&e.timer<=0){e.phase='approach';e.timer=rage?.45:small?1.3:1}
}
// Combat and the visible slash share this interval. Reload and cooldown still
// run on the simulation clock. The first few ticks telegraph the blade.
function striking(a){return a.swing>=.075&&a.swing<=(a.blade?.185:.203)}
function poseAt(name,t){
 const frames=motionData.clips[name];
 return frames[clamp(Math.floor(t*frames.length),0,frames.length-1)];
}
function animateGuardian(){
 function set(name,t){p.motion=name;p.poseFrame=poseAt(name,t)}
 if(!p.health)return set('death',p.death/.72);
 if(p.flinch>0&&!striking(p))return set('hurt',1-p.flinch/.23);
 if(p.dash>0&&!striking(p))return set('dash',1-p.dash/.15);
 if(p.reload>0){
  // Reach the held extension in the active window, then spend the
  // remaining reload time returning the weapon to guard.
  const elapsed=.22-p.swing;
  if(p.blade)return set('heavy',elapsed<.145?elapsed/.145*.61:.61+.39*(elapsed-.145)/.335);
  return set('light',elapsed<.145?elapsed/.145*.64:.64+.36*(elapsed-.145)/.115);
 }
 if(!p.on){
  if(p.second>0)return set('double',1-p.second/.32);
  if(p.vy<0)return set('jump',1+p.vy/rules().jump);
  return set('fall',clock*2.5%1);
 }
 if(p.land>0)return set('land',1-p.land/.115);
 if(p.run)return set('run',p.distance%1);
 // Use the original sampling times so a blink stays quick.
 p.motion='idle';
 const f=1+Math.floor(clock*24)%48;
 p.poseFrame=motionData.clips.idle.filter(k=>k<=f).at(-1);
}
function snapshot(){
 const {x,y,dir,swing,id,run,on,dash,dark,blade,motion,poseFrame}=p;return {x,y,dir,swing,id,run,on,dash,dark,blade,motion,poseFrame};
}
function cast(replay){
 mode='play';p.spiritTime=.42;p.charge=0;stats.echoes++;chime(587);burst(p.x,p.y-42,mint,28);
 if(replay){ghost=historyPath.slice();ghostAt=0;for(const e of enemies)e.echoHit=0}
 else if(p.dark){
  for(const e of enemies)if(Math.abs(e.x-p.x)<360)wound(e,5,false,false,true);
  for(let i=0;i<24;i++)burst(p.x+Math.cos(i*.262)*315,p.y-44+Math.sin(i*.262)*230,skyInk(true),6);
  shots=[];p.inv=.65;shake=10;tone(410,.72,.26,'triangle',38);say('Nightfall  ·  Nearby enemies struck');
 }
 else {p.health=Math.min(6,p.health+2);p.inv=1.6;shots=shots.filter(b=>b.friendly);say('Shelter  ·  Two hearts restored')}
}
function tick(dt){
 if(mode==='dead'){p.death+=dt;animateGuardian();return}
 if(mode==='clear'){winT+=dt;return}
 if(mode!=='play')return;
 if(stop>0){stop-=dt;return}
 p.spiritTime=Math.max(0,p.spiritTime-dt);
 for(const e of fallen)e.death+=dt;
 if(fallen.length)fallen=fallen.filter(e=>e.death<.56);
 stats.seconds=clock+=dt;noticeT-=dt;damageFlash-=dt;shake=Math.max(0,shake-43*dt);
 p.shift=Math.max(0,p.shift-dt);p.wave=Math.max(0,p.wave-dt);
 if(hit('KeyL'))shiftSky();
 if(puzzle()&&!ghost)p.charge=1;
 if(hit('KeyQ')){
  if(p.charge>=1&&historyPath.length>20&&!ghost){mode='echo';selected=0;chime(392);return}
  say(ghost?'Your echo is still playing':p.charge>=1?'Recording your path…':'Land strikes to charge your echo',1.2);
 }
 for(const k of ['inv','dash','cool','swing','reload','buffer','coyote','land','flinch','second'])p[k]-=dt;
 const dir=Number(held('ArrowRight','KeyD'))-Number(held('ArrowLeft','KeyA'));
 if(dir&&p.dash<=0)p.dir=dir;
 if(hit('Space','ArrowUp','KeyW'))p.buffer=.13;
 if(p.buffer>0&&(p.coyote>0||p.air>0)){
  p.land=0;p.second=0;
  if(p.coyote<=0){p.air--;p.second=.32;burst(p.x,p.y-24,skyInk(p.dark),23,180)}
  p.vy=-rules().jump;p.buffer=p.coyote=0;p.on=false;p.dash=0;burst(p.x,p.y,mint,9,105);tone(260,.18,.075,'sine',550);
 }
 if(hit('ShiftLeft','ShiftRight','KeyK')&&p.cool<=0){
  p.stride=rules().dash*(p.dark?1.45:1);p.dash=.15;p.cool=.65;p.inv=Math.max(.22,p.inv);p.vy=0;tone(450,.19,.08,'triangle',55);
 }
 if((held('KeyJ','KeyX')||hit('KeyJ','KeyX'))&&p.reload<=0){
  p.blade=p.dark;p.reload=p.dark?.48:.26;p.swing=.22;p.id++;tone(p.dark?290:710,p.dark?.24:.115,.068,'triangle',82);
 }
 if(p.dash>0){p.x+=p.dir*p.stride*dt/.15;burst(p.x,p.y-29,mint,2,90)}
 else{
  const dx=clamp(p.x+dir*rules().speed*dt,24,1256)-p.x;
  if(p.on)p.distance+=Math.abs(dx)/90;
  p.x+=dx;p.run=dx?p.run+dt:0;
  const old=p.y;
  p.vy+=dt*(p.dark?1820:1580);p.y+=p.vy*dt;p.on=false;
  for(const [x,y,w] of [...room().ledges.filter((_,j)=>solid(level,j,p.dark)),floor]){
   if(old<=y&&p.y>=y&&p.x>=x-10&&p.x<=x+w+10){
    if(p.vy>380){p.land=.115;burst(p.x,y,gold,7,78)}
    p.on=true;p.y=y;p.vy=0;p.air=1;p.coyote=.09;
   }
  }
 }
 p.x=clamp(p.x,24,1256);
 p.charge=Math.min(1,p.charge+dt*.052);
 strike(p,false);
 const replayFrame=ghost?.[ghostAt];p.replay=replayFrame;
 if(replayFrame)strike(replayFrame,true);
 const had=enemies.length;
 for(const b of shots){
  b.x+=dt*b.vx;b.y+=dt*b.vy;
  if(b.friendly){
   for(const e of enemies)if(e.hp>0&&Math.abs(e.x-b.x)<e.w+10&&Math.abs(e.y-e.h/2-b.y)<e.h/2+10){wound(e,3,false,true,b.dark);b.dead=true;break}
  }else if(Math.abs(b.x-p.x)<26&&Math.abs(b.y-p.y+34)<40){hurt(b.x);b.dead=true}
 }
 shots=shots.filter(b=>!b.dead&&b.x>-20&&b.x<1300&&b.y>0&&b.y<655);
 enemies=enemies.filter(e=>e.hp>0);
 for(const e of enemies){
  const x=e.x;
  tickEnemy(e,dt);
  e.gait+=Math.abs(e.x-x)/(e.kind==='beetle'?49:e.h*.66)
 }
 if(had&&!enemies.length){
  shots=[];chime(660);
  if(puzzle()){historyPath=[];ghost=null;p.replay=null;say('Two voices open the choir. Light both circles at once.',4)}
  else say('The bell is free. Approach it and press E.',3);
 }
 if(puzzle()&&ghost&&seals.every(x=>onSeal(p,x)||onSeal(replayFrame,x))){
  duet=true;chime(440);chime(659,.15);
  if(interlude()){
   const boss=enemies[0];boss.sealed=false;boss.y=boss.home;boss.timer=.85;boss.phase='approach';
   boss.cycle=2;shots=[];p.charge=1;shake=10;burst(640,500,mint,60,520);say('Defeat both within ten seconds. Echoes keep their original world.',3);
  }else say('The choir remembers. Ring the bell above.',4);
  seals.forEach(x=>burst(x,600,mint,40,400));
 }
 if(ghost&&++ghostAt>=ghost.length)ghost=null;
 // Save what actually appeared after collisions, including a recoil on this tick.
 animateGuardian();
 historyPath.push(snapshot());if(historyPath.length>rules().echo/step)historyPath.shift();
 for(const f of fx){f.x+=dt*f.vx;f.y+=dt*f.vy;f.vy+=dt*360;f.life-=dt}
 fx=fx.filter(f=>f.life>0);
 if(mode!=='play')return;
 if(!collected[level]&&near(room().memory,44)){
  collected[level]=true;chime(motif[level]*2);burst(p.x,p.y-42,gold,26);say(room().line,4);
 }
 if(hit('KeyE')){
  if(puzzle())say('Use Reprise to light Dawn on the left and Dusk on the right.',3);
  else if(enemies.length)say('Bell locked. Defeat the remaining guards.',3);
  else if(!atBell())say('Move closer to the glowing bell.',2);
  else{
   previous=clone(stats);mode='clear';winT=0;selected=0;chime(motif[level]);
   if(level===4)motif.forEach((f,i)=>chime(f*(collected.filter(Boolean).length===5?2:1),.75+i*.42));
  }
 }
}
function near([x,y],r){return Math.abs(p.x-x)<r&&Math.abs(p.y-37-y)<r+37}
