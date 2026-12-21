// The workbench operates on the same data as the live simulation.
const styleNames={cel:'Blender · Cel',model:'Blender · Studio',illustrated:'Illustrated'};
let styleHint=0;
const rulesAndRooms=()=>JSON.stringify([design.rules,design.rooms]);
function chooseStyle(name){
 design.style=name;
 for(const b of $('styles').querySelectorAll('button'))b.setAttribute('aria-pressed',String(b.dataset.style===name));
 if(mode==='play')styleHint=time+1.5
}
for(const [key,name] of Object.entries(styleNames)){
 const b=document.createElement('button');b.textContent=name;b.dataset.style=key;
 b.onclick=()=>chooseStyle(key);$('styles').append(b)
}
chooseStyle(design.style||'cel');
function cycleStyle(){
 const names=Object.keys(styleNames);chooseStyle(names[(names.indexOf(design.style)+1)%names.length])
}
let baseline=null;
let editIndex=0,drag=null,undoStack=[],original,changed=false;
const fields=[['shift','World shift cooldown',.2,1.5,.05,' s'],
 ['jump','Jump impulse',560,925,5,' px/s'],['speed','Run speed',215,480,5,' px/s'],
 ['dash','Dash distance',90,320,10,' px'],['echo','Replay duration',1,6,.5,' s'],
 ['wind','Enemy warning time',.5,2,.05,'×'],['damage','Sword damage',1,4,1,' HP']
];
fields.forEach(([id,name,min,max,step,unit])=>{
 const el=document.createElement('label');
 el.innerHTML=name+'<output id="v'+id+'"></output><input id="'+id+'" type="range" min="'+min+'" max="'+max+'" step="'+step+'">';
 $('knobs').append(el);
 $(id).oninput=()=>{remember();design.rules[id]=Number($(id).value);sync()};
});
design.rooms.forEach((r,i)=>$('room').add(new Option((i+1)+'  ·  '+r.name,i)));
function remember(){undoStack.push([clone(design),editIndex]);if(undoStack.length>120)undoStack.shift()}
function sync(){
 $('room').value=editIndex;
 fields.forEach(([id,,,,,unit])=>{$(id).value=design.rules[id];$('v'+id).value=design.rules[id]+unit});
 changed=rulesAndRooms()!==original;
 $('undo').disabled=!undoStack.length;
 $('close').textContent=changed?'Apply · Tab':'Back · Tab';
 const r=rules();
 $('note').textContent='Dusk jump ≈ '+Math.round(r.jump*r.jump/3640)+' px high, '+Math.round(2*r.jump*r.speed/1820)+' px across. '+(changed?'Applying restarts the selected room.':'Save a copy to keep your changes.');
 let s=previous;
 const result=t=>t.seconds.toFixed(1)+' s  ·  '+t.hits+' hits taken  ·  '+t.parries+' parries  ·  '+t.shifts+' shifts  ·  '+t.echoDamage+' echo dmg';
 $('stats').textContent=s?s.room+'  /  '+result(s):'Try warning time at 0.65×. Can you read the attack?';
 $('pin').disabled=!s;
 $('ref').textContent=baseline?'A  /  '+baseline.room+'  /  '+result(baseline):'';
 $('pin').textContent=baseline?'Clear A':'Pin as A';
}
function studio(){
 if(mode==='play'||mode==='paused'||mode==='echo')previous=clone(stats);
 previewDark=mode==='title'?false:!!p?.dark;
 $('sky').textContent=skyName(previewDark)+' ⇄';
 studioBack=mode;mode='studio';editIndex=level;original=rulesAndRooms();undoStack=[];keys.clear();
 $('studio').className='open';$('stage').append(canvas);sync();
}
function leave(test=false){
 drag=null;$('studio').className='';document.querySelector('main').prepend(canvas);
 mode=studioBack;keys.clear();taps.clear();
 if(test||changed)start(editIndex);
 selected=0;
}
$('pin').onclick=()=>{baseline=baseline?null:clone(previous);sync()};
$('room').onchange=()=>{editIndex=+$('room').value;sync()};
$('close').onclick=()=>leave();$('test').onclick=()=>leave(true);
$('debug').onchange=()=>debug=$('debug').checked;
$('reset').onclick=()=>{remember();design.rooms[editIndex]=clone(defaults.rooms[editIndex]);sync()};
$('rules').onclick=()=>{remember();design.rules=clone(defaults.rules);sync()};
$('undo').onclick=()=>{if(undoStack.length){const style=design.style;[design,editIndex]=undoStack.pop();chooseStyle(style);sync()}};
$('save').onclick=()=>{
 const html=source.replace(/(<script type="application\/json" id="build">)[^<]+/,(_,tag)=>tag+JSON.stringify(design));
 const a=document.createElement('a');a.href=URL.createObjectURL(new Blob([html],{type:'text/html'}));
 a.download='Where Dawn Echoes - Dawn and Dusk remix.html';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),5000);
};
function handles(r){
 return [...r.ledges.map(a=>({a,x:a[0]+a[2]/2,y:a[1]+14,kind:'ledge'})),
 ...r.mobs.map(a=>({a,x:a[1],y:a[2]-enemy(a).h/2,kind:a[0]})),
 {a:r.memory,x:r.memory[0],y:r.memory[1],kind:'memory'},
 {a:r.bell,x:r.bell[0],y:r.bell[1]-65,kind:'bell'}];
}
function drawHandles(r){
 for(let x=0;x<W;x+=40)line(x,0,x,H,'#d5ffff16');
 for(let y=0;y<H;y+=40)line(0,y,W,y,'#d5ffff16');
 for(const h of handles(r)){
  circle(h.x,h.y,25,'#04111e89');circle(h.x,h.y,25,h.a===drag?.a?gold:mint,false,2);
  label('✥',h.x,h.y,25);
 }
}
function grab(x,y){
 drag=handles(design.rooms[editIndex]).reverse().find(h=>Math.hypot(h.x-x,h.y-y)<43);
 if(drag){remember();canvas.style.cursor='grabbing'}
}
function move(x,y){
 const r=design.rooms[editIndex],{kind,a}=drag;
 x=clamp(Math.round(x/10)*10,50,1230);y=clamp(Math.round(y/10)*10,155,605);
 if(kind==='ledge'){
  const left=clamp(x-a[2]/2,0,1280-a[2]),top=clamp(y-15,205,525);
  for(const other of [...r.mobs.filter(m=>m[0]!=='bat'),r.bell]){
   let i=other===r.bell?0:1;
   if(other[i]>=a[0]&&other[i]<=a[0]+a[2]&&other[i+1]===a[1]){
    other[i]+=left-a[0];other[i+1]=top;
   }
  }
  a[0]=left;a[1]=top
 }else if(kind==='memory'||kind==='bat'){
  let i=kind==='bat'?1:0;a[i]=x;a[i+1]=Math.min(565,y)
 }else{
  let i=kind==='bell'?0:1,feet=y+(i?enemy(a).h/2:65);
  const surfaces=[floor,...r.ledges].filter(([l,,w])=>x>=l+25&&x<=l+w-25);
  a[i]=x;a[i+1]=surfaces.sort((u,v)=>Math.abs(u[1]-feet)-Math.abs(v[1]-feet))[0][1]
 }
 sync()
}
let previewDark=false;
$('sky').onclick=()=>{previewDark=!previewDark;$('sky').textContent=(previewDark?'Dusk':'Dawn')+' ⇄'};
