import puppeteer from 'puppeteer-core'; import fs from 'fs';
const out=process.argv[2], D=Number(process.argv[3]); fs.mkdirSync(out,{recursive:true});
const b=await puppeteer.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox','--allow-file-access-from-files']});
const p=await b.newPage(); await p.setViewport({width:1080,height:1920});
await p.goto('file://'+process.cwd()+'/'+(process.env.TPL||'oneq.html')); await p.evaluate(()=>document.fonts.ready);
const from=Number(process.argv[4]||0), to=Math.min(Math.round(D*30),Number(process.argv[5]||1e9));
for(let i=from;i<to;i++){await p.evaluate(t=>window.renderFrame(t),i/30);await p.screenshot({path:`${out}/f${String(i).padStart(4,'0')}.jpg`,type:'jpeg',quality:90});}
await b.close();
