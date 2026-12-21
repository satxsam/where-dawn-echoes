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
 label('T H E',x,163,27,gold,'center',5);
 line(168,163,255,163,gold);line(396,163,483,163,gold);
 diamond(168,163,6,gold);diamond(483,163,6,gold);
 label('LAST BELL',x,242,94,white,'center',1.5);
 ornament(x,316,185);
 menu([['Begin journey',()=>start(0,true)],['How to play',help],['Design studio',studio]],x,409,61);
 label(gamepad?'D-PAD   SELECT      /      A   CONFIRM':'↑ ↓   SELECT      /      ENTER   CONFIRM',x,655,14,'#c2c3b6','center',2,true);controls()
}
function platform([x,y,w]){
 let h=clamp(w*.22,58,126);
 art('ledge',x+w/2,y+h*.716,h,false,w+4)
}
function backdrop(i,cam){
 c.save();
 c.filter=['none','hue-rotate(22deg)','none','hue-rotate(-18deg)','none'][i];
 c.drawImage(i===2?images.choir:i===4?images.tower:images.city,-50-cam,-42,1380,780);c.restore();
 rect(0,0,W,H,'#06182c49');
 veil(0,0,0,200,'#020812d9','transparent');
 veil(0,720,0,350,'#030913ed','transparent');
 for(const x of [46,1234]){
  art('lamp',x-cam*1.5,606,223);glow(x-cam*1.5,436,76,'#ffb84096')
 }
 for(const x of [-5,638])platform([x,605,648]);
}
function feather(x,y){
 c.save();c.translate(x,y+Math.sin(time*3)*4);glow(0,0,41,'#ffe58cbe');c.rotate(.52);
 c.fillStyle='#ffedb6';c.beginPath();c.moveTo(0,-23);c.quadraticCurveTo(18,0,0,14);
 c.lineTo(-7,6);c.lineTo(-2,7);c.quadraticCurveTo(-15,-1,0,-23);c.fill();
 line(0,-12,0,21,'#87623a',1.5);c.restore()
}
function shrine(r,active){
 const [x,y]=r.bell;
 if(active){glow(x,y-62,105,'#ffe288ba');circle(x,y-63,53+Math.sin(time*3)*4,gold,false)}
 art('bell',x,y,135);
}
function player(a,spirit=false){
 c.save();
 if(spirit){c.globalAlpha=.68;c.filter='brightness(1.8) hue-rotate(135deg)';glow(a.x,a.y-35,75,mint)}
 else if(a.inv>0&&Math.floor(time*12)%2)c.globalAlpha=.55;
 const attack=a.swing>0||a.dash>0,run=a.run&&a.on;
 let y=a.y-(run?Math.abs(Math.sin(a.run*17))*7:0);
 if(a.on)glow(a.x,a.y,31,'#050509af');
 if(attack)art('thrust',a.x+a.dir*14,y,69,a.dir<0);
 else if(run||!a.on)art('run',a.x,y,76,a.dir<0,0,a.on?.09*Math.sin(a.run*17):-.15*a.dir);
 else art('idle',a.x,y,81+Math.sin(time*3)*1.3,a.dir<0);
 if(a.swing>0){
  const t=(.22-a.swing)/.22;
  c.translate(a.x,a.y-43);c.scale(a.dir,1);c.rotate((a.id%2?1:-1)*(t-.5)*1.9);
  c.globalAlpha*=Math.sin(t*Math.PI);c.fillStyle=spirit?mint:'#ffefbb';
  c.shadowColor=spirit?mint:gold;c.shadowBlur=14;c.beginPath();c.moveTo(42,-87);
  c.bezierCurveTo(140,-66,148,56,36,77);c.bezierCurveTo(126,44,120,-56,42,-87);c.fill()
 }
 c.restore();
 if(debug&&!spirit){box(a.x-16,a.y-65,32,65,mint);if(a.swing>=.075)box(a.x+(a.dir<0?-114:-12),a.y-89,126,95,gold)}
}
function box(x,y,w,h,color){c.strokeStyle=color;c.lineWidth=1.5;c.strokeRect(x,y,w,h)}
function monster(e,edit=false){
 const {x,y,w,h,kind,phase,move,dir}=e, warn=phase==='warn',active=phase==='attack';
 const boss=kind==='warden',bat=kind==='bat',s=warn?1-e.timer/e.total:0;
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
 if(e.flash>0)c.filter='brightness(3)';else if(kind==='bellguard')c.filter='hue-rotate(256deg)';
 const angle=warn?dir*-.19*s:active?dir*.27:phase==='recover'?dir*.13:0;
 art(kind==='bellguard'?'warden':kind,x,y,h+(bat?Math.sin(time*12)*7:Math.sin(time*3)*2),dir>0,0,angle);
 c.restore();
 if(e.armored||e.sealed){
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
 label('0'+(level+1)+'    /    05',640,32,14,gold,'center',3,true);
 label(room().name,640,67,29,white,'center',2);
 feather(1000,49);label(collected.filter(Boolean).length+' / 5',1055,49,22);
 label('Ⅱ',1218,49,20);button(1218,49,65,65,pause);
 if(boss&&!boss.sealed){
  label(boss.sealed?'THE STOLEN SONG':boss.hp>boss.max/2?'THE FERRY KEEPER':'THE FERRY KEEPER   ·   FLOOD TIDE',640,646,16,gold,'center',3,true);
  rect(354,663,572,8,ink);rect(354,663,572*boss.hp/boss.max,8,'#ed5754');diamond(640,667,9,gold);
 }
 let hint=['A D   Move      SPACE   Double jump      J   Strike      SHIFT   Dash      E   Ring',
 'Strike a violet shot to send it back.      Q   Call your echo',
 'Dash through red attacks. Your echo can repeat a full combo.',
 'Q   Freeze time and choose a spirit action.',''][level];
 if(!enemies.length)hint='Reach the glowing bell and press E';
 if(puzzle()){
  const seen=seals.some(x=>historyPath.some(a=>onSeal(a,x)));
  hint=ghost?'Run to the opposite circle while your echo plays.':seen?'Move to the other circle, then press Q and J to replay your path.':'Stand in a glowing circle for a moment. Your echo is recording.';
 }
 if(near(room().bell,82)&&!enemies.length&&!puzzle())label(gamepad?'Y   ·   Ring':'E   ·   Ring',room().bell[0],room().bell[1]-166,23,gold);
 if(noticeT>0){rect(235,120,810,46,'#05121ae0');label(gamepad?notice.replace('press E','press Y'):notice,640,144,21,gold)}
 if(gamepad)hint=hint.replace('A D   Move      SPACE   Double jump      J   Strike      SHIFT   Dash      E   Ring','Stick   Move      A   Double jump      X   Strike      B   Dash      Y   Ring').replace('press E','press Y').replace('Q and J','RB and X').replace('Q   ','RB   ');
 if(hint)veil(0,632,0,682,'transparent','#020d19e8');
 label(hint,640,663,19,white,'center',.35,true);
 label(gamepad?'START   Pause      ·      TAB   Studio': 'ESC   Pause      ·      H   Controls      ·      TAB   Studio',640,697,15,dim,'center',1,true)
}
function world(edit=null){
 const r=edit||room();
 backdrop(edit?editIndex:level,edit?0:(p.x-640)*.055);
 if(!edit)c.save();
 if(!edit&&shake>0)c.translate((Math.random()-.5)*shake,(Math.random()-.5)*shake);
 r.ledges.forEach(platform);shrine(r,!edit&&!enemies.length&&!puzzle());
 if(!edit&&puzzle()){
  for(const x of seals){
   const lit=onSeal(p,x)||onSeal(ghost?.[ghostAt],x);
   glow(x,595,lit?106:65,lit?mint:'#8ef9ff77');
   c.save();c.translate(x,599);c.scale(1,.24);circle(0,0,63,lit?white:mint,false,6);c.restore();
   label(lit?'♫':'♪',x,495,34,lit?white:mint)
  }
 }
 if(edit||!collected[level])feather(...r.memory);
 if(edit){
  for(const m of r.mobs)monster(enemy(m),true);
  art('idle',105,605,81);drawHandles(r);return
 }
 for(const e of enemies)monster(e);
 for(const b of shots){
  let color=b.friendly?mint:'#ff5cf8';glow(b.x,b.y,36,color);circle(b.x,b.y,11,color);circle(b.x,b.y,6,white)
 }
 if(ghost)player(ghost[ghostAt],true);
 player(p);
 if(!ghost&&p.charge>=1)art('spirit',p.x-44*p.dir,p.y-85+Math.sin(time*4)*6,43,p.dir<0);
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
  const rows=gamepad?[['Stick   /   D-pad','Move across the rooftops'],['A  × 2','Jump, then jump again in midair'],['B','Dash through an attack unharmed'],['X','Hold to strike. Hit incoming shots to reflect them.'],['RB','Freeze time. X replays attacks and B heals.'],['Y','Ring the bell after defeating every guard'],['Tab   (keyboard)','Open the studio'],['Start','Pause or resume']]:[['A  D   /   ←  →','Move across the rooftops'],['Space  × 2','Jump, then jump again in midair'],['Shift   /   K','Dash through an attack unharmed'],['J   /   X','Hold to strike. Hit incoming shots to reflect them.'],['Q','Freeze time. Replay your attacks or heal.'],['E','Ring the bell after defeating every guard'],['Tab   /   R','Open the studio or restart this room'],['Esc   /   M   /   F','Pause, mute or toggle fullscreen']];
  rows.forEach(([a,b],i)=>{label(a,460,202+i*45,20,gold,'right');label(b,510,202+i*45,21,white,'left')});
  label('Find a feather on each roof to hear the full song.',640,580,21,mint);
  menu([['Return',backHelp]],640,648);return
 }
 if(mode==='echo'){
  art('spirit',640,220,110);label('An echo answers',640,275,49);ornament(640,328,170);
  menu([[gamepad?'X   ·   Reprise':'J   ·   Reprise',()=>cast(true)],[gamepad?'B   ·   Shelter':'K   ·   Shelter',()=>cast(false)]],640,395,68);
  const hits=new Set(historyPath.filter(a=>a.swing>0).map(a=>a.id)).size;
  label(selected?'Restore two hearts, clear projectiles and gain a moment of safety.':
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
 if(mode==='studio'){world(design.rooms[editIndex]);return}
 if(mode==='title'||mode==='help'&&helpBack==='title')title();else world();
 if(mode!=='title'&&mode!=='play'){buttons=[];overlay()}
}
