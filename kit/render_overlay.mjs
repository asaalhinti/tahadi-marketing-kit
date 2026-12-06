import puppeteer from 'puppeteer-core';
const [html,out]=process.argv.slice(2);
const b=await puppeteer.launch({executablePath:'/usr/bin/google-chrome',args:['--no-sandbox','--allow-file-access-from-files']});
const p=await b.newPage(); await p.setViewport({width:1080,height:1920});
await p.goto('file://'+process.cwd()+'/'+html); await p.evaluate(()=>document.fonts.ready);
await p.screenshot({path:out,omitBackground:true}); await b.close();
