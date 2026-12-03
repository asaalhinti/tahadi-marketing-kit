// usage: node render_promo.mjs config.json outdir [firstFrame lastFrame]   (a frame range lets several runs share the work)
import puppeteer from 'puppeteer-core';
import fs from 'fs';
const cfg = JSON.parse(fs.readFileSync(process.argv[2], 'utf8'));
const out = process.argv[3]; fs.mkdirSync(out, { recursive: true });
const b = await puppeteer.launch({ executablePath: process.env.CHROME || '/usr/bin/google-chrome', args: ['--no-sandbox', '--allow-file-access-from-files', '--autoplay-policy=no-user-gesture-required'] });
const p = await b.newPage(); await p.setViewport({ width: 1080, height: 1920 });
await p.goto('file://' + process.cwd() + '/promo.html#' + encodeURIComponent(JSON.stringify(cfg)));
await p.evaluate(() => document.fonts.ready); await p.evaluate(() => window.ready());
const N = Math.round(cfg.duration * 30);
const from = Number(process.argv[4] || 0), to = Math.min(N, Number(process.argv[5] || N));
for (let i = from; i < to; i++) {
  await p.evaluate(t => window.renderFrame(t), i / 30);
  await p.screenshot({ path: `${out}/f${String(i).padStart(4, '0')}.jpg`, type: 'jpeg', quality: 90 });
}
await b.close();
