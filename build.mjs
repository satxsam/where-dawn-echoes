// node build.mjs uses checked-in atlases. Add --blender to render both saved scenes first.
import { readFileSync, writeFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
process.chdir(fileURLToPath(new URL('.', import.meta.url)));
if(process.argv.includes('--blender')){
  const blender=process.env.BLENDER||'blender';
  execFileSync(blender,['-b','blender/OwlGuardian.blend','--python-exit-code','1',
    '-P','blender/floor.py','-P','blender/render_game.py'],{stdio:'inherit'});
  execFileSync(process.env.PYTHON||'python3',['blender/pack_game.py'],{stdio:'inherit'});
}
if(process.argv.includes('--blender')||process.argv.includes('--cast')){
  execFileSync(process.env.BLENDER||'blender',['-b','blender/Cast.blend','--python-exit-code','1',
    '-P','blender/render_cast.py'],{stdio:'inherit'});
  execFileSync(process.env.PYTHON||'python3',['blender/pack_game.py','--cast'],{stdio:'inherit'});
}
const read=file=>readFileSync(file,'utf8');
const assets={};
for(const name of ['daycity','daychoir','daytower','choir','tower','cover','city','props','sprites','model','cel','cast-model','cast-cel']){
  assets[name]='data:image/webp;base64,'+readFileSync('art/'+name+'.webp').toString('base64');
}
const cast=JSON.parse(read('art/cast.json'));
for(const [actor,data] of Object.entries(cast)){
  for(const f of Object.values(data.clips).flat())if(!data.rects[f])throw Error('Missing '+actor+' frame '+f);
}
const motions=JSON.parse(read('art/motions.json'));
for(const f of Object.values(motions.clips).flat())if(!motions.rects[f])throw Error('Unpacked frame '+f);
const code=['game','renderer','studio','input'].map(n=>read(n+'.js')).join('\n');
writeFileSync('index.html',read('template.html').replace('CONFIG','null').replace('ASSETS',()=>JSON.stringify(assets))
 .replace('SOURCE',()=>'const motionData='+JSON.stringify(motions)+',castData='+JSON.stringify(cast)+';\n'+code));
