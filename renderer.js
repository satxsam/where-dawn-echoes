const atlas={
 idle:[16,90,453,355],run:[526,111,377,324],thrust:[1041,87,485,302],
 beetle:[40,680,423,268],bat:[515,587,495,328],warden:[1025,513,497,468],
 ledge:[8,15,1520,329],spirit:[54,405,496,478],bell:[561,345,464,648],lamp:[1217,346,145,644]
};
const W=1280,H=720,white='#fff4db',dim='#c2d1d2',ink='#05121a';
let buttons=[],hover=-1;
function art(name,x,y,h,flip=false,w=0,rot=0){
 const frame=atlas[name],width=w||h*frame[2]/frame[3];
 c.save();c.translate(x,y);c.rotate(rot);if(flip)c.scale(-1,1);
 c.drawImage(['ledge','spirit','bell','lamp'].includes(name)?images.props:images.sprites,...frame,-width/2,-h,width,h);c.restore();
}
function rect(x,y,w,h,color){c.fillStyle=color;c.fillRect(x,y,w,h)}
function line(x,y,X,Y,color,l=1){c.beginPath();c.moveTo(x,y);c.lineTo(X,Y);c.strokeStyle=color;c.lineWidth=l;c.stroke()}
function circle(x,y,r,col,fill=true,width=1){
 c.beginPath();c.arc(x,y,r,0,Math.PI*2);
 if(fill){c.fillStyle=col;c.fill()}else{c.strokeStyle=col;c.lineWidth=width;c.stroke()}
}
function glow(x,y,r,col){
 let g=c.createRadialGradient(x,y,0,x,y,r);g.addColorStop(0,col);g.addColorStop(1,'transparent');
 rect(x-r,y-r,2*r,2*r,g)
}
function label(str,x,y,size=20,color=white,align='center',tracking=0,sans=false){
 c.save();c.font=size+(sans?'px "Segoe UI", Arial, sans-serif':'px Georgia, "Times New Roman", serif');
 c.textAlign=align;c.textBaseline='middle';c.fillStyle=color;c.letterSpacing=tracking+'px';
 c.shadowColor='#02090f';c.shadowBlur=5;c.shadowOffsetY=2;c.fillText(str,x,y);c.restore()
}
function diamond(x,y,r,color){c.save();c.translate(x,y);c.rotate(.7854);rect(-r/2,-r/2,r,r,color);c.restore()}
function ornament(x,y,w){
 for(const d of [-1,1]){
 line(x+d*14,y,x+d*w,y,'#d9b37a');diamond(x+d*14,y,4,gold);
 }
 diamond(x,y,10,gold);diamond(x,y,6,ink)
}
function veil(x,y,X,Y,a,b,w=1280,h=720){
 let g=c.createLinearGradient(x,y,X,Y);g.addColorStop(0,a);g.addColorStop(1,b);rect(0,0,w,h,g)
}
function dust(){
 for(let i=1;i<=88;i++){
  const x=(173*i+time*(14+i%20))%1320-20,y=720-((i*73+time*(13+i%14))%720)+Math.sin(time+i)*10;
  c.globalAlpha=.38+Math.sin(time*1.5+i)*.29;
  if(i%8===0){c.save();c.translate(x,y);c.rotate(time+i);rect(-5,-2,10,4,'#f44b3e');c.restore()}
  else circle(x,y,i%3*.67+.55,gold)
 }
 c.globalAlpha=1
}
function button(x,y,w,h,action,index=-1){buttons.push({x:x-w/2,y:y-h/2,w,h,action,index})}
function controls(){
 const x=1220,y=48;
 for(const X of [x-60,x]){
  circle(X,y,21,'#04121bd9');circle(X,y,21,'#ccba91',false);
 }
 for(const i of [-1,1])for(const j of [-1,1]){
  line(x+9*i,y+9*j,x+3*i,y+9*j,white,1.5);line(x+9*i,y+9*j,x+9*i,y+3*j,white,1.5)
 }
 label('♫',x-60,y,22);if(muted)line(x-72,y+11,x-48,y-11,red,2);
 button(x,y,46,46,full);button(x-60,y,46,46,mute);
}
function menu(items,x,y,gap=55){
 items.forEach(([str,fn],i)=>{
  const Y=y+i*gap,s=i===selected;
  if(s){
   let g=c.createLinearGradient(x-169,0,x+169,0);
   g.addColorStop(0,'transparent');g.addColorStop(.5,'#d1ad6330');g.addColorStop(1,'transparent');
   rect(x-169,Y-22,338,44,g);
   for(const d of [-1,1]){diamond(x+d*(148+Math.sin(time*3)*4),Y,8,gold);line(x+d*157,Y,x+d*182,Y,gold)}
  }
  label(str,x,Y,24,s?gold:dim,'center',1.55);
  button(x,Y,360,gap-3,fn,i)
 });
 menuItems=items
}
function title(){
 c.drawImage(images.cover,0,0,W,H);
 veil(0,0,750,0,'#01081188','transparent');dust();
 const x=327;
 label('WHERE',x,163,26,gold,'center',6);
 line(168,163,255,163,gold);line(396,163,483,163,gold);
 diamond(168,163,6,gold);diamond(483,163,6,gold);
 label('DAWN ECHOES',x,239,69,white,'center',1.5);
 label('DAWN   &   DUSK',x,317,23,gold,'center',5);
 menu([['Begin journey',()=>start(0,true)],['How to play',help],['Design studio',studio],['Cast gallery',openGallery]],x,400,57);
 label(gamepad?'D-PAD   SELECT      /      A   CONFIRM':'↑ ↓   SELECT      /      ENTER   CONFIRM',x,655,14,'#c2c3b6','center',2,true);controls()
}
function platform([x,y,w]){
 let h=clamp(w*.22,58,126);
 art('ledge',x+w/2,y+h*.716,h,false,w+4)
}
function sigil(x,y,dark,scale=1){
 c.save();c.translate(x,y);c.scale(scale,scale);
 const col=skyInk(dark);
 circle(0,0,16,'#05111deb');circle(0,0,16,col,false,1);
 if(dark){circle(0,0,10,col);circle(4,-3,9,ink)}
 else{
  circle(0,0,6,col);
  for(let j=0;j<8;j++){c.rotate(Math.PI/4);line(8,0,12,0,col,2)}
 }
 c.restore()
}
function sky(i,cam,dark){
 c.save();
 if(dark)c.filter=['none','hue-rotate(22deg)','none','hue-rotate(-18deg)','none'][i];
 const name=(dark?'':'day')+(i===2?'choir':i===4?'tower':'city');
 c.drawImage(images[name],-50-cam,-42,1380,780);c.restore();
 rect(0,0,W,H,dark?'#07152b58':'#39214124');
 veil(0,0,0,200,'#020812ef','transparent');
 veil(0,720,0,350,'#030913ed','transparent');
}
function backdrop(i,cam,edit){
 const dark=edit?previewDark:p.dark;
 if(!edit&&p.wave>0){
  sky(i,cam,!dark);
  const [x,y]=p.origin,r=65+1470*(1-p.wave/.36);
  c.save();c.beginPath();c.arc(x,y,r,0,Math.PI*2);c.clip();sky(i,cam,dark);c.restore();
  circle(x,y,r,skyInk(dark),false,3);circle(x,y,r-14,'#ffffff66',false,1)
 }else sky(i,cam,dark);
 for(const x of [46,1234]){
  art('lamp',x-cam*1.5,606,223);glow(x-cam*1.5,436,76,'#ffb84096')
 }
 for(const x of [-5,638])platform([x,605,648]);
}
function feather(x,y){
 c.save();c.translate(x,y+Math.sin(time*3)*4);glow(0,0,35,'#392037f0');glow(0,0,45,'#ffe58c88');c.rotate(.52);
 c.fillStyle='#ffedb6';c.beginPath();c.moveTo(0,-23);c.quadraticCurveTo(18,0,0,14);
 c.lineTo(-7,6);c.lineTo(-2,7);c.quadraticCurveTo(-15,-1,0,-23);c.fill();c.strokeStyle='#995a20';c.lineWidth=1.4;c.stroke();
 line(0,-12,0,21,'#87623a',1.5);c.restore()
}
function shrine(r,active){
 const [x,y]=r.bell;
 if(active){glow(x,y-62,105,'#ffe288ba');circle(x,y-63,53+Math.sin(time*3)*4,gold,false)}
 art('bell',x,y,135);
}
// All atlas rectangles are offset from the same projected floor point.
// Mirror the pivot, never the crop (the sword changes the crop dramatically).
function drawGuardian(a){
 const [x,y,w,h,dx,dy]=motionData.rects[a.poseFrame];
 c.save();c.translate(a.x,a.y);c.scale(.465*a.dir,.465);
 c.drawImage(images[design.style],x,y,w,h,dx,dy-2,w,h);
 c.restore();
}
function player(a,spirit=false){
 c.save();
 if(spirit){c.globalAlpha=.76;c.filter=a.dark?'brightness(1.7) hue-rotate(254deg)':'sepia(1) brightness(1.6)';glow(a.x,a.y-35,75,skyInk(a.dark))}
 else if(a.inv>0&&Math.floor(time*12)%2)c.globalAlpha=.55;
 const attack=a.swing>0||a.dash>0,run=a.run&&a.on;
 let y=a.y-(run?Math.abs(Math.sin(a.run*17))*7:0);
 if(spirit)sigil(a.x,a.y-99,a.dark,.78);
 if(a.on)glow(a.x,a.y,31,'#050509af');
 if(a.motion==='double'&&design.style!=='illustrated'){
  const u=clamp((a.poseFrame-221)/12,0,1);
  c.save();c.globalAlpha*=Math.sin(Math.PI*u)*.83;
  for(let i=0;i<6;i++){
   const side=i<3?-1:1, v=i%3;
   c.save();c.translate(a.x+side*(22+u*(45-v*11)),a.y-38+u*70-v*11);
   c.rotate(side*(.48+u*1.2));c.fillStyle=skyInk(a.dark);
   c.beginPath();c.moveTo(0,-12);c.quadraticCurveTo(9,0,0,10);c.quadraticCurveTo(-5,-1,0,-12);c.fill();c.restore()
  }
  c.restore()
 }
 if(design.style!=='illustrated')drawGuardian(a);
 else if(attack)art('thrust',a.x+a.dir*14,y,69,a.dir<0);
 else if(run||!a.on)art('run',a.x,y,76,a.dir<0,0,a.on?.09*Math.sin(a.run*17):-.15*a.dir);
 else art('idle',a.x,y,81+Math.sin(time*3)*1.3,a.dir<0);
 if(striking(a)){
  const t=clamp((.22-a.swing)/.17,0,1);
  c.translate(a.x,a.y-43);c.scale(a.dir*(a.blade?1.3:1),1);c.rotate((a.id%2?1:-1)*(t-.5)*1.9);
  c.globalAlpha*=.77*Math.sin(t*Math.PI);c.fillStyle=a.blade?'#d1acff':'#ffefbb';
  c.shadowColor=skyInk(a.blade);c.shadowBlur=14;c.beginPath();c.moveTo(42,-87);
  c.bezierCurveTo(140,-66,148,56,36,77);c.bezierCurveTo(126,44,120,-56,42,-87);c.fill()
 }
 c.restore();
 if(debug&&!spirit){box(a.x-16,a.y-65,32,65,mint);if(striking(a))box(a.x+(a.dir<0?-(a.blade?151:114):-12),a.y-89,a.blade?163:126,95,gold)}
}
function box(x,y,w,h,color){c.strokeStyle=color;c.lineWidth=1.5;c.strokeRect(x,y,w,h)}
// Keep the projected anchor fixed as wings, weapons and cloaks change the crop.
function castPose(key,clip,u,x,y,h,dir){
 const actor=castData[key],frames=actor.clips[clip];
 const f=frames[clamp(Math.floor(u*frames.length),0,frames.length-1)];
 const [sx,sy,w,dh,dx,dy]=actor.rects[f],scale=h/actor.pixels;
 c.save();c.translate(x,y);c.scale(scale*dir,scale);
 c.drawImage(images['cast-'+design.style],sx,sy,w,dh,dx,dy,w,dh);
 c.restore()
}
function familiar(x,y,h,dir,release=0){
 if(design.style==='illustrated'){art('spirit',x,y,h,dir<0);return}
 const u=1-release/.42;
 c.save();
 if(release>0){c.globalAlpha*=1-u*u;x+=dir*72*u;y+=42*u*u}
 glow(x,y-h*.5,h*.88,'#6affef5c');
 castPose('spirit',release>0?u<.4?'warn':'attack':'travel',
  release>0?u<.4?u/.4:(u-.4)/.6:time*2%1,x,y-h*.5,h,dir);
 c.restore()
}
function enemyPose(e,dark,edit=false){
 const {x,y,h,dir,kind,phase,move}=e;
 const key=kind==='warden'?(dark?'dusk':'dawn'):kind;
 const flyer=kind==='bat',alternate=(move==='shot'||move==='rush')&&castData[key].clips.draw;
 let clip='travel',u=edit?time*1.4%1:flyer?e.age*2.3%1:e.gait%1;
 if(e.death!=null){clip='defeat';u=e.death/.42}
 else if(phase==='sealed'){clip='draw';u=.54+.31*Math.sin(e.age*3)}
 else if(phase==='warn'){clip=alternate?'draw':'warn';u=1-e.timer/e.total}
 else if(phase==='attack'){
  clip=alternate?'lunge':'attack';u=1-e.timer/(move==='rush'?.38:.19);
  if(alternate)u*=.55
 }else if(phase==='recover'){
  clip=alternate?'lunge':'recover';u=1-e.timer/e.recovery;
  if(alternate)u=.55+.45*u
 }
 castPose(key,clip,u,x,flyer?y-h*.5:y-2,h,dir)
}
function monster(e,edit=false){
 const {x,y,w,h,kind,phase,move,dir}=e, warn=phase==='warn',active=phase==='attack';
 const boss=kind==='warden',bat=kind==='bat',s=warn?1-e.timer/e.total:0;
 const dark=edit?previewDark:p.dark;
 if(bat&&!dark){
  c.save();c.globalAlpha=.38;c.filter='brightness(0.1)';
  if(design.style==='illustrated')art('bat',x,y,h,dir>0);else enemyPose(e,dark);
  c.restore();
  sigil(x,y-h-21,true,.94);return
 }
 if(warn||active){
  const color=active?'#ffdbc4a8':'rgba(255,53,73,'+(.17+s*.26)+')';
  if(move==='quake'){
   for(let d of [-300,0,300]){
    rect(e.target+d-66,0,132,605,color);
    line(e.target+d,0,e.target+d,605,active?white:red,active?14:2)
   }
  }else if(move==='slam'){
   const r=boss?192:132;rect(x-r,y-85,r*2,85,color);line(x-r,y-3,x+r,y-3,red,5)
  }else if(move==='rush'&&warn){
   rect(x,y-h,dir*(boss||kind==='bellguard'?348:241),h,color);line(x,y-3,x+dir*(kind==='beetle'?241:348),y-3,red,4)
  }else if(move==='shot'&&warn){glow(x,y-h*.55,60,red);circle(x,y-h*.55,28*(1-s)+6,white,false,2)}
  if(warn){glow(x,y-h-24,26,red);label('!',x,y-h-24,30)}
 }
 c.save();
 if(design.style!=='illustrated'){
  if(e.flash>0)c.filter='brightness(3)';
  else if(dark&&kind==='bellguard')c.filter='hue-rotate(195deg) saturate(.75)';
  else if(dark&&kind==='hunter')c.filter='hue-rotate(285deg)';
  enemyPose(e,dark,edit)
 }else{
 if(e.flash>0)c.filter='brightness(3)';else if(kind==='bellguard'||boss)c.filter=dark?'hue-rotate(250deg) saturate(1.4)':'sepia(.85) brightness(1.32) saturate(1.6)';
 else if(kind==='hunter')c.filter=dark?'hue-rotate(215deg)':'hue-rotate(335deg)';
 const angle=warn?dir*-.19*s:active?dir*.27:phase==='recover'?dir*.13:0;
 art(kind==='bellguard'||kind==='hunter'?'warden':kind,x,y,h+(bat?Math.sin(time*12)*7:Math.sin(time*3)*2),dir>0,0,angle);
 }
 c.restore();
 if(kind==='bellguard'&&!dark)sigil(x+41,y-h-4,true,.9);
 if(e.sealed){
  circle(x,y-85,104,'#a6f6ff99',false,3);
  for(let j=0;j<6;j++){const a=j*Math.PI/3+time;diamond(x+104*Math.cos(a),y-85+104*Math.sin(a),11,mint)}
 }
 if(!edit&&!boss&&e.hp<e.max){rect(x-24,y-h-10,48,4,ink);rect(x-24,y-h-10,48*e.hp/e.max,4,red)}
 if(debug)box(x-w,y-h,w*2,h,red)
}
function hud(){
 const boss=enemies.find(e=>e.kind==='warden');
 for(let i=0;i<6;i++){diamond(54+i*31,48,19,gold);diamond(54+i*31,48,15,i<p.health?'#eb5556':ink);if(i<p.health)diamond(51+i*31,45,5,white)}
 rect(42,77,180,4,'#041820');rect(42,77,p.charge*180,4,mint);
 label(ghost?'REPLAYING':p.charge>=1?(gamepad?'RB   ECHO READY':'Q   ECHO READY'):'ECHO',42,99,14,mint,'left',2,true);
 const skyColor=skyInk(p.dark);
 sigil(282,49,p.dark,1.12);
 label(skyName(p.dark).toUpperCase(),315,40,20,skyColor,'left',2);
 label(shiftKey()+'   SHIFT',315,65,14,white,'left',1,true);
 rect(263,79,143,3,ink);rect(263,79,143*(1-p.shift/rules().shift),3,skyColor);
 label('0'+(level+1)+'    /    05',640,32,14,gold,'center',3,true);
 label(room().name,640,67,29,white,'center',2);
 feather(1000,49);label(collected.filter(Boolean).length+' / 5',1055,49,22);
 label('Ⅱ',1218,49,20);button(1218,49,65,65,pause);
 if(boss&&!boss.sealed){
  veil(0,606,0,640,'transparent','#030d18ea');
  for(let j=0;j<2;j++){
   const x=j?843:437,hp=boss.pools[j],col=skyInk(j);
   label((j?'DUSK':'DAWN')+' REGENT   '+hp+' / 18',x,643,16,col,'center',2,true);
   rect(x-160,661,320,8,ink);rect(x-160,661,320*hp/18,col);
   if(!duet)diamond(x,665,9,white);
   if(j===Number(p.dark))sigil(x-148,640,p.dark,.71)
  }
  if(boss.revive>0)label('Revival in '+Math.ceil(boss.revive)+' s',640,605,21,white);
 }
 let hint=['A D   Move      SPACE   Double jump      J   Strike      SHIFT   Dash      E   Ring',
 'Strike a violet shot to send it back.      Q   Call your echo',
 'Dash through red attacks. Your echo can repeat a full combo.',
 'Q   Freeze time and choose a spirit action.',''][level];
 if(!p.dark&&enemies.some(e=>e.kind==='bat'||e.kind==='bellguard'))hint=shiftKey()+'   Shift to Dusk to strike moon-marked enemies.';
 if(!enemies.length)hint='Reach the glowing bell and press E';
 if(!enemies.length&&level===0&&!atBell())hint='Reach the bell and press E.   '+shiftKey()+'   Shift to change which ledges are solid.';
 if(puzzle())hint=duetHint();
 if(styleHint>time){
  rect(475,87,330,32,'#07151eeb');
  label(styleNames[design.style],640,103,19,gold)
 }
 if(atBell()){
  const state=puzzle()?'Locked  ·  Light both circles':enemies.length?'Locked  ·  Defeat the guards':gamepad?'Y   ·   Ring':'E   ·   Ring';
  const x=clamp(room().bell[0],164,1116),y=Math.max(102,room().bell[1]-166);
  label(state,x,y,21,gold);
 }
 if(noticeT>0){rect(235,120,810,46,'#05121ae0');label(gamepad?notice.replace('press E','press Y'):notice,640,144,21,gold)}
 if(gamepad)hint=hint.replace('A D   Move      SPACE   Double jump      J   Strike      SHIFT   Dash      E   Ring','Stick   Move      A   Double jump      X   Strike      B   Dash      Y   Ring').replace('press E','press Y').replace('Q and J','RB and X').replace('Q   ','RB   ');
 if(hint)veil(0,608,0,665,'transparent','#020d19e8');
 label(hint,640,663,19,white,'center',.35,true);
 label(gamepad?'START   Pause      ·      R3   Cast      ·      TAB   Studio': 'ESC   Pause      ·      H   Controls      ·      V   Cast      ·      TAB   Studio',640,697,15,dim,'center',1,true)
}
function world(edit=null){
 const r=edit||room();
 backdrop(edit?editIndex:level,edit?0:(p.x-640)*.055,edit);
 if(!edit)c.save();
 if(!edit&&shake>0)c.translate((Math.random()-.5)*shake,(Math.random()-.5)*shake);
 r.ledges.forEach((ledge,j)=>{
  const i=edit?editIndex:level,side=worlds[i][j],[x,y,w]=ledge;
  const active=solid(i,j,edit?previewDark:p.dark);
  c.save();
  if(!active)c.globalAlpha=.17;
  else if(side===2)c.filter='hue-rotate(221deg) saturate(1.6)';
  platform(ledge);c.restore();
  if(side){
   c.save();if(!active)c.setLineDash([8,8]);
   line(x,y,x+w,y,skyInk(side===2),active?4:2);c.restore();
   sigil(x+26,y+20,side===2,.85)
  }
 });
 shrine(r,!edit&&!enemies.length&&!puzzle());
 if(!edit&&puzzle()){
  for(const x of seals){
   const lit=onSeal(p,x)||onSeal(ghost?.[ghostAt],x);
   const color=skyInk(x===seals[1]);glow(x,595,lit?106:65,lit?color:color+'77');
   c.save();c.translate(x,599);c.scale(1,.24);circle(0,0,63,lit?white:color,false,6);c.restore();
   sigil(x,497,x===seals[1],1.2);if(lit)label('♫',x+37,497,28,color)
  }
 }
 if(edit||!collected[level])feather(...r.memory);
 if(edit){
  for(const m of r.mobs)monster(enemy(m),true);
  const phase=time%2;
  const motion=phase<.72?'idle':phase<1.2?'heavy':'run';
  const progress=motion==='idle'?phase/.72:motion==='heavy'?(phase-.72)/.48:((phase-1.2)*2.5)%1;
  player({x:105,y:605,dir:1,poseFrame:poseAt(motion,progress),on:true,run:motion==='run'?time:0,
   swing:motion==='heavy'?.22-(phase-.72):0,blade:true,id:1,dark:previewDark});
  drawHandles(r);return
 }
 if(design.style!=='illustrated')for(const e of fallen){
  c.save();c.globalAlpha=clamp((.56-e.death)/.28,0,1);enemyPose(e,e.dark);c.restore()
 }
 for(const e of enemies)monster(e);
 for(const b of shots){
  let color=b.friendly?mint:'#ff5cf8';glow(b.x,b.y,36,color);circle(b.x,b.y,11,color);circle(b.x,b.y,6,white)
 }
 if(p.replay)player(p.replay,true);
 player(p);
 if(p.health>0&&(!p.replay&&p.charge>=1||p.spiritTime>0&&design.style!=='illustrated'))
  familiar(p.x-44*p.dir,p.y-85+Math.sin(time*4)*6,43,p.dir,p.spiritTime);
 for(const f of fx){c.globalAlpha=f.life/f.d;line(f.x,f.y,f.x-f.vx*.035,f.y-f.vy*.035,f.color,2.5)}
 c.globalAlpha=1;c.restore();dust();
 if(damageFlash>0)veil(0,0,0,430,'rgba(210,30,36,'+damageFlash+')','transparent');
 hud()
}
function overlay(){
 if(mode==='echo'){
  c.lineWidth=3;c.strokeStyle=mint;c.beginPath();for(const a of historyPath)c.lineTo(a.x,a.y-38);c.stroke();
  for(let i=0;i<historyPath.length;i+=42)player(historyPath[i],true);
 }
 rect(0,0,W,H,mode==='echo'?'#02121bc9':'#030c13e3');
 if(mode==='help'){
  label('Field guide',640,94,50);ornament(640,145,150);
  const rows=gamepad?[['Stick   /   D-pad','Move across the rooftops'],['A  × 2','Jump, then jump again in midair'],['B','Dash through an attack unharmed'],['X','Hold to strike. Hit incoming shots to reflect them.'],['RB','Freeze time. X replays. B heals in Dawn or blasts in Dusk.'],['Y','Ring the bell after defeating every guard'],['Tab   (keyboard)','Open the studio'],['Start','Pause or resume']]:[['A  D   /   ←  →','Move across the rooftops'],['Space  × 2','Jump, then jump again in midair'],['Shift   /   K','Dash through an attack unharmed'],['J   /   X','Hold to strike. Hit incoming shots to reflect them.'],['Q','Freeze time. Replay, heal in Dawn or blast in Dusk.'],['E','Ring the bell after defeating every guard'],['Tab   /   R','Open the studio or restart this room'],['Esc   /   M   /   F','Pause, mute or toggle fullscreen']];
  rows.forEach(([a,b],i)=>{label(a,460,202+i*45,20,gold,'right');label(b,510,202+i*45,21,white,'left')});
  label(shiftKey()+'   Shift worlds   ·   Dawn lifts your jump. Dusk extends your dash and doubles damage.',640,568,20,gold);
  label('Match the sun or moon to stand on a ledge. Reprise remembers every shift.',640,600,19,mint);
  menu([['Return',backHelp]],640,648);return
 }
 if(mode==='echo'){
  familiar(640,220,110,1);label('An echo answers',640,275,49);ornament(640,328,170);
  menu([[gamepad?'X   ·   Reprise':'J   ·   Reprise',()=>cast(true)],[(gamepad?'B':'K')+'   ·   '+(p.dark?'Nightfall':'Shelter'),()=>cast(false)]],640,395,68);
  const hits=new Set(historyPath.filter(a=>a.swing>0).map(a=>a.id)).size;
  label(selected?(p.dark?'Blast nearby enemies for 5 damage and clear projectiles.':'Restore two hearts, clear projectiles and gain a moment of safety.'):puzzle()?'Reprise plays both worlds. Keep one circle lit while your echo lights the other.':
  'Repeat the last '+(historyPath.length*step).toFixed(1)+' s along the teal path, including '+hits+' sword strikes.',640,553,22,mint);
  label(gamepad?'START    Cancel':'ESC    Cancel',640,637,17,dim);return
 }
 if(mode==='clear'){
  const last=level===4,all=collected.filter(Boolean).length===5;
  art('bell',640,223,151);label(last?(all?'A whistle in reply':'The ferry returns'):'Bell '+(level+1)+' of 5',640,287,50);
  ornament(640,340,170);
  label(collected[level]?room().line:'A golden feather still drifts above these roofs.',640,399,24,gold);
  label(last?(all?'Two small voices carry over the water. This time, the boat turns back.':'Across the drowned city, a lantern stirs.'):'Next   ·   '+design.rooms[level+1].name,640,458,22,dim);
  menu(last?[['Play again',()=>start(0,true)],['Design studio',studio],['Title screen',toTitle]]:
  [['Continue',()=>start(level+1)],['Replay room',()=>start(level)]],640,543,54);return
 }
 const dead=mode==='dead';
 label(dead?'Lost to the tide':'Paused',640,161,58);ornament(640,224,180);
 label(dead?'Dash through the red warning or use Shelter to recover.':room().name,640,278,23,dim);
 menu(dead?[['Try again',()=>start(level)],['Design studio',studio],['Title screen',toTitle]]:
 [['Resume',pause],['Restart room',()=>start(level)],['How to play',help],['Design studio',studio],['Title screen',toTitle]],640,364);
 controls()
}
function draw(){
 buttons=[];menuItems=[];
 if(mode==='gallery'){gallery();return}
 if(mode==='studio'){world(design.rooms[editIndex]);return}
 if(mode==='title'||mode==='help'&&helpBack==='title')title();else world();
 if(mode!=='title'&&mode!=='play'){
  buttons=[];
  if(mode!=='dead'||p.death>=.77)overlay()
 }
}

// The gallery reads the same packed frames as combat and keeps its own clock.
const portraits=[
 ['guardian','Owl Guardian','A quick cut in Dawn becomes a longer, heavier strike in Dusk.'],
 ['spirit','Spirit Owl','Watch for the little owl above your shoulder when Reprise is ready.'],
 ['beetle','Bronze Stag','It drops low and folds its legs before charging across the roof.'],
 ['bat','Hollow Singer','A shadow in Dawn. In Dusk it spreads its wings and sings a bolt of light.'],
 ['bellguard','Gilded Sentinel','Turn its own shot against the armor, or slip through the gilding in Dusk.'],
 ['hunter','Mirror Hunter','Shift to Dawn and it rushes you. Shift to Dusk and it fires.'],
 ['dawn','Regent of Dawn','Watch the hammer. Jump clear when it comes down.'],
 ['dusk','Regent of Dusk','The twins share a perch. A recorded blade can reach across worlds.']
];
let galleryIndex=0,galleryStart=0;
function openGallery(){mode='gallery';galleryIndex=0;galleryStart=time}
function turnGallery(d){galleryIndex=(galleryIndex+d+portraits.length)%portraits.length;galleryStart=time}
function gallery(){
 const [key,name,note]=portraits[galleryIndex],t=(time-galleryStart)%4;
 const wing=key==='spirit'||key==='bat',ground=key==='beetle';
 const ranged=['hunter','dusk'].includes(key);
 const color=key==='dawn'||key==='bellguard'?gold:mint;
 c.drawImage(images.tower,0,0,W,H);rect(0,0,W,H,'#030d18dc');dust();
 glow(640,315,310,color+'35');
 for(const r of [190,198])circle(640,315,r,color+'44',false,1);
 label('CAST    /    0'+(galleryIndex+1)+'   OF   08',640,47,15,gold,'center',3,true);
 label(name,640,99,44);ornament(640,141,135);
 const x=key==='guardian'?572:wing||ground?640:610;
 const h=wing?157:ground?179:258;
 if(!wing){
  c.save();c.translate(640,467);c.scale(1,.09);circle(0,0,165,'#02061296');c.restore()
 }
 let action=t<1.5?'Travel':t<2.5?'Windup':t<3?'Release':'Recovery';
 if(key==='guardian'){
  const motion=t<1.5?'run':t<2.5?'idle':t<3?'heavy':'land';
  const u=t<1.5?t*2%1:t<2.5?t-1.5:t<3?(t-2.5)*2:t-3;
  action={run:'Sprint',idle:'Breathe',heavy:'Lunge',land:'Landing'}[motion];
  if(design.style==='illustrated')art(t<1.5?'run':motion==='heavy'?'thrust':'idle',x,469,220);
  else{c.save();c.translate(x,469);c.scale(2.65,2.65);drawGuardian({x:0,y:0,dir:1,poseFrame:poseAt(motion,u)});c.restore()}
 }else if(design.style==='illustrated'){
  const id=wing||ground?key:'warden';
  art(id,x,wing?392:467,h,key!=='spirit',0,t<1.5?0:t<2.5?-.14:t<3?.21:0)
 }else{
  const clip=t<1.5?'travel':t<2.5?ranged?'draw':'warn':ranged?'lunge':t<3?'attack':'recover';
  const u=t<1.5?t*2%1:t<2.5?t-1.5:ranged?(t-2.5)/1.5:t<3?(t-2.5)*2:t-3;
  castPose(key,clip,u,x,wing?318:467,h,1)
 }
 for(const d of [-1,1]){
  const X=640+d*407;
  circle(X,317,31,'#081722');circle(X,317,31,gold,false,1);
  for(const j of [-1,1])line(X+d*6,317,X-d*5,317+j*11,gold,2);
  button(X,317,86,86,()=>turnGallery(d))
 }
 label(design.style==='illustrated'?'Original artwork':action,640,520,17,color,'center',2,true);
 label(note,640,567,23,white);
 label(styleNames[design.style],640,626,24,gold);button(640,626,300,48,cycleStyle);
 label(gamepad?'←  →    Browse       ·       A    Style       ·       B    Back':'←  →    Browse       ·       V    Style       ·       Esc    Back',640,679,16,dim,'center',1,true);
 button(818,679,170,42,toTitle);controls()
}
