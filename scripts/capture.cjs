// Local visual walkthrough. Build web with DEMO_CONTENT=true before running.
const { chromium } = require('../.tools/node_modules/playwright-core');
const http = require('node:http');
const fs = require('node:fs/promises');
const path = require('node:path');
const root = path.resolve(__dirname, '../build/web');
const out = path.resolve(__dirname, '../docs/screenshots');
const mime = {'.html':'text/html','.js':'text/javascript','.json':'application/json','.wasm':'application/wasm','.png':'image/png','.svg':'image/svg+xml','.ttf':'font/ttf','.otf':'font/otf','.bin':'application/octet-stream'};
const server = http.createServer(async (req, res) => {
  try {
    const name = decodeURIComponent(new URL(req.url, 'http://localhost').pathname);
    const file = path.resolve(root, '.' + (name === '/' ? '/index.html' : name));
    if (!file.startsWith(root + path.sep)) { res.writeHead(404).end(); return; }
    const bytes = await fs.readFile(file);
    res.writeHead(200, {'Content-Type': mime[path.extname(file)] || 'application/octet-stream'}).end(bytes);
  } catch { res.writeHead(404).end(); }
});
async function main() {
  await fs.mkdir(out, {recursive:true});
  await new Promise(r => server.listen(18765, '127.0.0.1', r));
  const browser = await chromium.launch({
    executablePath: process.env.CHROME_PATH || 'C:/Program Files/Google/Chrome/Application/chrome.exe',
    headless: true,
  });
  const page = await browser.newPage({viewport:{width:430,height:900},deviceScaleFactor:2});
  page.on('pageerror', e => console.error('Page error:', e.message));
  const frames = path.resolve(__dirname, '../.tools/frames');
  let recording = false, recordingTask;
  const times = [];
  try {
    await page.goto('http://127.0.0.1:18765', {waitUntil:'networkidle',timeout:90000});
    await page.waitForTimeout(3000);
    if (process.env.RECORD_VIDEO) {
      await fs.mkdir(frames, {recursive:true});
      recording = true;
      recordingTask = (async () => {
        while (recording) {
          const name = 'frame-' + String(times.length).padStart(5,'0') + '.png';
          await page.screenshot({path:path.join(frames,name), animations:'allow'});
          times.push({name, time:Date.now()});
          await page.waitForTimeout(160);
        }
      })();
    }
    const shot = async name => {
      await page.waitForTimeout(700);
      await page.screenshot({path:path.join(out, name + '.png')});
    };
    await shot('01-onboarding');
    if (process.env.PREVIEW_ONLY) return;
    // Flutter exposes its semantics tree after activating accessibility.
    const placeholder = page.locator('flt-semantics-placeholder');
    if (await placeholder.count()) await placeholder.evaluate(el => el.click());
    const click = async label => {
      await page.getByText(label, {exact:true}).first().click({timeout:15000});
      await page.waitForTimeout(500);
    };
    await click('Next'); await shot('02-follow-tags-onboarding');
    await click('Next'); await shot('03-notes-onboarding');
    await click('Get started'); await shot('04-login');
    await click('New here? Create an account'); await shot('05-signup');
    const fields = page.locator('input');
    await fields.nth(0).fill('Student');
    await fields.nth(1).fill('student@example.com');
    await fields.nth(2).fill('password123');
    await click('Sign up'); await shot('06-feed');
    const tap = async (x,y) => { await page.mouse.click(x,y); await page.waitForTimeout(850); };
    await tap(130,860); await shot('07-tags');
    await tap(70,120); await shot('08-tag-questions');
    await tap(28,28);
    await tap(43,860);
    await tap(392,45); await shot('09-search');
    await tap(28,28);
    await tap(43,860);
    await tap(140,190); await shot('10-question');
    await tap(400,28);
    await tap(350,28); await shot('11-note-editor');
    const noteFields = page.locator('input, textarea');
    if (await noteFields.count() >= 3) {
      await noteFields.nth(2).fill('Use a PageStorageKey to restore list position.');
      await tap(405,28);
    } else { await tap(24,24); }
    await tap(28,28);
    await tap(215,860); await shot('12-bookmarks');
    await tap(300,860); await shot('13-notes');
    await tap(385,860); await shot('14-profile');
  } finally {
    recording = false;
    if (recordingTask) await recordingTask;
    if (times.length) {
      const lines = ['ffconcat version 1.0'];
      for (let i=0;i<times.length;i++) {
        lines.push("file '" + times[i].name + "'");
        lines.push('duration ' + (i+1<times.length ? Math.max(.08,(times[i+1].time-times[i].time)/1000) : 1).toFixed(3));
      }
      lines.push("file '" + times[times.length-1].name + "'");
      await fs.writeFile(path.join(frames,'frames.txt'), lines.join('\n'));
    }
    await browser.close();
    server.close();
  }
}
main().catch(e => { console.error(e); server.close(); process.exitCode=1; });
