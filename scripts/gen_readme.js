// Builds README.md from the data arrays in USB-Toolkit.html. Usage: node gen_readme.js <html> <out.md>
const fs = require('fs'), vm = require('vm');
const html = fs.readFileSync(process.argv[2], 'utf8');
const js = html.slice(html.indexOf('var META'), html.indexOf('/* ── render'));
const ctx = {}; vm.createContext(ctx); vm.runInContext(js, ctx);
const { META, BOOT, TOOLS } = ctx, REMOTE = ctx.REMOTE || [], CUSTOM = ctx.CUSTOM || [];

const md = s => String(s)
  .replace(/<code>(.*?)<\/code>/g, '`$1`').replace(/<[^>]+>/g, '')
  .replace(/&amp;/g, '&').replace(/&nbsp;/g, ' ').replace(/\|/g, '\\|');
const table = (head, rows) =>
  ['| ' + head.join(' | ') + ' |', '|' + head.map(() => '---').join('|') + '|']
    .concat(rows.map(r => '| ' + r.map(md).join(' | ') + ' |')).join('\n');

const out = [];
out.push('# Multiboot USB: Field Index', '');
out.push(`One 120 GB Ventoy stick carrying ${BOOT.length} bootable systems, ${TOOLS.length} portable tools, ${REMOTE.length} remote access tools and ${CUSTOM.length} custom apps. ISO images were checked against the publishers' checksums; tools against their code signatures.`, '');
out.push(`Generated ${META.generated}. Used ${META.used} GB, free ${META.free} GB, capacity ${META.cap} GB.`, '');
out.push('## What is on the stick', '');
out.push(table(['Path', 'Contents'], [
  ['`\\*.iso`', 'Bootable images. Boot from the stick and the Ventoy menu lists them.'],
  ['`\\Tools`', 'Portable tools, one folder each.'],
  ['`\\RemoteAccess`', 'Portable remote access tools.'],
  ['`\\RemoteAccess\\Remote-Access-Guide.html`', 'Features of each remote access tool and when to use which.'],
  ['`\\CustomTools`', "The owner's own published apps, each as installer and portable build."],
  ['`\\Docs\\USB-Field-Guide.html`', 'Interactive guide: search a task (e.g. "forgot password"), filter by OS, click any result for a rich card (what it is, how to run, tips, source). Offline, no AI.'],
  ['`\\Docs\\USB-Toolkit.html`', 'This index as a printable web page, with collapsible tables.'],
  ['`\\Docs\\UPDATE-PROMPT.txt`', 'A prompt to paste into an AI agent to update everything here.'],
  ['`\\README.md`', 'This file.']
]), '');

out.push(`## Bootables (${BOOT.length}, ${META.bootSize})`, '');
out.push(table(['Image', 'What it is', 'Best use', 'Size'], BOOT), '');

out.push(`## Tools (${TOOLS.length}, ${META.toolSize})`, '');
out.push('**archive** means the tool is kept zipped so antivirus leaves it alone: unzip before use. **installer** means it is a setup program, not a run-from-USB build.', '');
out.push(table(['Tool', 'What it does', 'Best use / example', 'Size'],
  TOOLS.map(t => [t[0] + (t[4] ? ` (**${t[4]}**)` : ''), t[1], t[2], t[3]])), '');

TOOLS.filter(t => t[5]).forEach(t => {
  out.push(`### ${md(t[0])}: ${t[5].label}`, '');
  out.push(table(['Program', 'What it does', 'Example'], t[5].rows), '');
});

if (REMOTE.length) {
  out.push(`## Remote access (${REMOTE.length}, ${META.remoteSize})`, '');
  out.push('AnyDesk and TeamViewer are free for personal use only.', '');
  out.push(table(['Tool', 'What it does', 'Best use / example', 'Size'], REMOTE), '');
}
if (CUSTOM.length) {
  out.push(`## Custom apps (${CUSTOM.length}, ${META.customSize})`, '');
  out.push("The owner's own published apps, in `\\CustomTools`, each carried as both its installer and a run-from-USB build extracted from it. Self-published and unsigned.", '');
  out.push(table(['App', 'What it does', 'Best use / example', 'Size'], CUSTOM), '');
}
out.push('Use the password-audit and network-scanning tools only on systems you are authorised to test.', '');
fs.writeFileSync(process.argv[3], out.join('\r\n'), 'utf8');
console.log('README written: ' + out.length + ' blocks');
