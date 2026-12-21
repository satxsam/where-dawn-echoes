// Node 18+, no packages. Rebuild the self-contained release after editing source.
import {readFileSync,writeFileSync} from 'node:fs';
const read = file=>readFileSync(file,'utf8');
const assets = {};
for(const name of ['daycity','daychoir','daytower','choir','tower','cover','city','props','sprites']){
  assets[name]='data:image/webp;base64,'+readFileSync('art/'+name+'.webp').toString('base64');
}
const code=['game','renderer','studio','input'].map(n=>read(n+'.js')).join('\n');
writeFileSync('index.html',read('template.html').replace('CONFIG','null').replace('ASSETS',()=>JSON.stringify(assets)).replace('SOURCE',()=>code));
