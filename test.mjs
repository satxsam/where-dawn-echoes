// Exercise the game's fixed-step simulation without a browser or dependencies.
import vm from 'node:vm';
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const document={documentElement:{outerHTML:''},querySelector:()=>({getContext:()=>({})}),getElementById:()=>({textContent:'null'})};
vm.runInNewContext(readFileSync('game.js','utf8')+'\n('+checks.toString()+')()',{document,assert,console});
function checks(){
 function wait(seconds,heldKeys=[],pressed=[]){
  keys.clear();heldKeys.forEach(k=>keys.add(k));pressed.forEach(k=>taps.add(k));
  for(let i=0;i<Math.round(seconds/step);i++){const f=stop>0;tick(step);if(!f)taps.clear()}
 }
 start(0,true);wait(.4,['KeyD'],['Space']);assert(p.y<460);wait(.5,[],['Space']);assert(p.y<330);
 wait(1.1);assert(p.on);
 start(0);wait(.8,['KeyD']);wait(.17,[],['KeyK']);assert(p.x>550);
 wait(2,['KeyJ']);assert.equal(enemies.length,0);
 start(1);shots=[{x:160,y:565,vx:-100,vy:0}];wait(.05,['KeyJ']);assert.equal(stats.parries,1);
 start(4);p.x=850;wait(2.2,['KeyJ']);assert(enemies[0].hp<enemies[0].max);
 wait(.1,[],['KeyQ']);assert.equal(mode,'echo');cast(true);wait(1);assert(stats.echoDamage>0);
 start(4);p.health=2;wait(.5);cast(false);assert.equal(p.health,4);
 start(2);enemies=[];p.x=455;wait(.8);wait(1.1,['KeyD']);wait(.1,[],['KeyQ']);cast(true);wait(.1);assert(duet);
 // The two ends of the choir ledge used to silently discard Ring.
 for(const x of [535,640,750]){
  start(2);enemies=[];p.x=x;p.y=270;
  wait(.025,[],['KeyE']);assert.equal(mode,'play');assert.match(notice,/both floor circles/);
  duet=true;wait(.025,[],['KeyE']);assert.equal(mode,'clear');
 }
 start(2);enemies=[];duet=true;wait(.025,[],['KeyE']);assert.match(notice,/closer/);
 // The very first replay frame may be the only one on the opposite seal.
 start(2);enemies=[];p.x=825;historyPath=[{...snapshot(),x:455},snapshot()];
 assert.match(duetHint(),/Stay here/);cast(true);wait(step);assert(duet);
 for(let i=0;i<5;i++){
  start(i);wait(7);assert(enemies.every(e=>Number.isFinite(e.x+e.y)));assert.equal(mode,'play');
  enemies=[];duet=true;[p.x,p.y]=room().bell;wait(.025,[],['KeyE']);assert.equal(mode,'clear');
 }
 start(4);for(let i=0;i<6;i++){p.inv=0;hurt(700)}assert.equal(mode,'dead');
 console.log('Movement, combat, reflection, both echo actions, duet, room exits and defeat passed.');
// Fixed-step playthrough using only movement and combat inputs.
for(let n=0;n<5;n++){
 start(n,true);
 function drive(dir=0,jump=false,slash=false,key=''){
  keys.clear();if(dir)keys.add(dir>0?'KeyD':'KeyA');if(slash)keys.add('KeyJ');
  if(jump)taps.add('Space');if(key)taps.add(key);
  for(let i=0;i<6;i++){const f=stop>0;tick(step);if(!f)taps.clear()}
 }
 for(let f=0;f<1200&&mode==='play'&&enemies.length;f++){
  if(interlude()){
   for(let i=0;i<20;i++)drive();
   travel(455);for(let i=0;i<24;i++)drive();travel(825);drive(0,false,false,'KeyQ');if(mode==='echo')cast(true);
   for(let i=0;i<64&&interlude();i++)drive();
   continue;
  }
  let e=enemies.slice().sort((a,b)=>Math.abs(a.x-p.x)-Math.abs(b.x-p.x))[0];
  const d=e.x-p.x,dir=Math.sign(d),jump=e.y<p.y-85&&p.on&&Math.abs(d)<190;
  drive(Math.abs(d)>70||dir!==p.dir?dir:0,jump,true,p.charge>=1&&clock>2&&!ghost?'KeyQ':'');
  if(mode==='echo')cast(p.health>=4);
 }
 console.log(n,mode,clock.toFixed(2),enemies.length,p.health,stats.echoDamage);
 assert.equal(enemies.length,0);assert.equal(mode,'play');
 function travel(x){for(let i=0;i<90&&Math.abs(x-p.x)>10;i++)drive(Math.sign(x-p.x))}
 for(let i=0;i<25;i++)drive();
 if(puzzle()){
  travel(455);for(let i=0;i<22;i++)drive();travel(825);drive(0,false,false,'KeyQ');if(mode==='echo')cast(true);
  for(let i=0;i<64;i++)drive();
 }
 function land(x){
  travel(x);for(let i=0;i<25;i++)drive();
  drive(0,true);for(let i=0;i<7;i++)drive();drive(0,true);for(let i=0;i<25;i++)drive();
 }
 if(n===2)land(985);
 if(n===3)land(500);
 if(n===1)land(860);
 if(n===1||n===2){
  const target=room().bell[0];
  for(let i=0;i<33;i++)drive(Math.abs(target-p.x)>10?Math.sign(target-p.x):0,i===0||i===8);
 }else land(room().bell[0]);drive(0,false,false,'KeyE');
 assert.equal(mode,'clear','Bell '+(n+1))
}
console.log('All five default encounters cleared with simulated controls.');
}
