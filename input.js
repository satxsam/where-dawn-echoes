let menuItems=[],last=0,acc=0;
function toTitle(){mode='title';selected=level=0}
function pause(){mode=mode==='play'?'paused':'play';selected=0;keys.clear()}
function help(){helpBack=mode;mode='help';selected=0}
function backHelp(){mode=helpBack;selected=0}
function full(){if(document.fullscreenElement)document.exitFullscreen();else document.documentElement.requestFullscreen?.().catch(()=>{})}
function mute(){muted=!muted;if(bus)bus.gain.value=muted?0:.46}
function press(k){
 if(mode==='studio'){if(k==='Tab'||k==='Escape')leave();return}
 if(k==='KeyV'&&(mode==='play'||mode==='gallery')){cycleStyle();return}
 if(k==='KeyM'){mute();return}
 if(k==='KeyF'){full();return}
 if(mode==='gallery'){
  if(['KeyA','ArrowLeft'].includes(k))turnGallery(-1);
  if(['KeyD','ArrowRight'].includes(k))turnGallery(1);
  if(['Space','Enter'].includes(k))cycleStyle();
  if(['Escape','KeyK'].includes(k))toTitle();
  return
 }
 if(k==='Tab'&&mode!=='help'){studio();return}
 if(mode==='help'&&(k==='KeyH'||k==='Escape')){backHelp();return}
 if(k==='KeyH'&&['play','paused','title'].includes(mode)){help();return}
 if(k==='KeyR'&&['play','paused','dead'].includes(mode)){start(level);return}
 if(k==='Escape'){
  if(mode==='play'||mode==='paused')pause();else if(mode==='echo'){mode='play';selected=0}else toTitle();
  return
 }
 if(mode==='play'){taps.add(k);return}
 if(mode==='echo'&&(k==='KeyJ'||k==='KeyK')){cast(k==='KeyJ');return}
 if(!menuItems.length)return;
 if(['ArrowUp','ArrowDown','KeyW','KeyS'].includes(k)){
  selected=(selected+(['ArrowUp','KeyW'].includes(k)?-1:1)+menuItems.length)%menuItems.length;
  tone(523,.17,.08)
 }
 if(k==='Enter'||k==='Space')menuItems[selected]?.[1]()
}
window.addEventListener('keydown',e=>{
 if(e.metaKey||e.ctrlKey||e.altKey)return;
 if(mode==='studio'&&!['Tab','Escape'].includes(e.code))return;
 e.preventDefault();if(e.repeat)return;gamepad=false;unlock();keys.add(e.code);press(e.code)
});
window.addEventListener('keyup',e=>keys.delete(e.code));
window.addEventListener('blur',()=>{keys.clear();taps.clear();if(mode==='play')pause()});
function point(e){let r=canvas.getBoundingClientRect();return [(e.clientX-r.left)*W/r.width,(e.clientY-r.top)*H/r.height]}
function target(x,y){return buttons.find(b=>x>b.x&&x<b.x+b.w&&y>b.y&&y<b.y+b.h)}
canvas.onpointermove=e=>{
 const [x,y]=point(e);
 if(mode==='studio'){if(drag)move(x,y);return}
 let b=target(x,y);canvas.style.cursor=b?'pointer':'default';
 if(b&&b.index>=0)selected=b.index;
};
canvas.onpointerdown=e=>{
 unlock();const [x,y]=point(e);
 if(mode==='studio'){canvas.setPointerCapture(e.pointerId);grab(x,y);return}
 target(x,y)?.action()
};
canvas.onpointerup=canvas.onpointercancel=()=>{drag=null;canvas.style.cursor=mode==='studio'?'grab':'default'};
// The browser standard mapping uses Xbox-style button names in prompts.
function pollPad(){
 let pad;
 try{pad=Array.from(navigator.getGamepads?.()||[]).find(p=>p?.mapping==='standard')}catch{}
 if(!pad||mode==='studio'||document.hidden){padKeys.clear();if(!pad)gamepad=false;return}
 const down=new Set(),btn=i=>pad.buttons[i]?.pressed;
 if(btn(14)||pad.axes[0]<-.4)down.add('KeyA');
 if(btn(15)||pad.axes[0]>.4)down.add('KeyD');
 if(mode!=='play'){
  if(btn(12)||pad.axes[1]<-.5)down.add('ArrowUp');
  if(btn(13)||pad.axes[1]>.5)down.add('ArrowDown')
 }
 for(const [i,k] of [[0,'Space'],[1,'KeyK'],[2,'KeyJ'],[3,'KeyE'],[4,'KeyL'],[5,'KeyQ'],[9,'Escape'],[11,'KeyV']]){
  if(btn(i))down.add(k)
 }
 for(const k of down)if(!padKeys.has(k)){gamepad=true;unlock();press(k)}
 padKeys=down
}
function frame(now){
 pollPad();
 const dt=Math.min(.075,(now-last)*.001);last=now;time+=dt;
 acc+=dt;
 while(acc>=step){
  const frozen=stop>0&&mode==='play';tick(step);
  if(!frozen)taps.clear();acc-=step
 }
 score();draw();requestAnimationFrame(frame)
}
Promise.all(Object.keys(images).map(async name=>{
 const img=new Image();img.src=images[name];await img.decode();images[name]=img;
})).then(()=>requestAnimationFrame(frame));
