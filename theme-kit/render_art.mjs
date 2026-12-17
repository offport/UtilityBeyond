// Renders the antialiased art pieces of the boot theme (logo strip, heading) from art.html into out/.
import pw from 'playwright';
const { chromium } = pw;
const b = await chromium.launch();
const p = await b.newPage({ viewport: { width: 1600, height: 500 }, deviceScaleFactor: 1 });
const errs = [];
p.on('console', m => { if (m.type() === 'error') errs.push(m.text()); });
p.on('pageerror', e => errs.push('PAGEERR ' + e.message));
await p.goto('file:///C:/UtilityBeyond/work/theme/art.html', { waitUntil: 'networkidle' });
await p.evaluate(() => document.fonts.ready);
const fonts = await p.evaluate(() => [...document.fonts].map(f => f.family + ' ' + f.weight + ' ' + f.status).join(', '));
for (const id of ['brand', 'heading']) {
  const el = p.locator('#' + id);
  const box = await el.boundingBox();
  await el.screenshot({ path: `C:/UtilityBeyond/work/theme/out/${id}.png` });
  console.log(id, Math.round(box.width) + 'x' + Math.round(box.height));
}
console.log('fonts:', fonts);
console.log('errors:', errs.length, errs.join(' | '));
await b.close();
