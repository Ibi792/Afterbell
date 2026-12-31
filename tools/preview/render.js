// Renders preview screenshots of the hub and Underside so Claude (and Isaac) can see the map.
// From the repo root:
//   lune run tools/preview/export && node tools/preview/render.js [hub|underside|battle|centers|intro|all] [ZoneId ...]
// centers: every room kind's centerpiece in each world, from the south side of the room.
// battle: each world's fight from the game camera, plus a lineup of every enemy in it, plus the fight on
//   each screen size in Logic/BattleFrame with the HUD's boxes drawn over it (battleN-phone.png and friends).
// fx: every element's hit effect frozen halfway, and an Echo rising behind its user.
// town: a close-up of every crew and side Bond figure on day 1 after the Jukebox scene (who's grey).
// act2: the arcade's front before and after the Act 2 opener (dark, with Stillwater's SOLD banner),
//       and lit again after world 4 (act2-back). Then the library's closing sign by the book cart
//       (act2-library-before, act2-library), and the Lakeday sign by Mrs. Lim's counter (act2-lake).
//       Then the One Quiet Night banner under the billboard after Act 3 opens (act3-banner).
// intro: the start and end frame of every intro shot that shows the hub (Data/Intro).
// Pictures land in tools/preview/out/*.png (not committed). Not Roblox: no real materials, sky or
// lighting engine, but every part's position, size, color, shape and rotation matches the game.
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const here = __dirname;
const out = path.join(here, 'out');
const scenes = JSON.parse(fs.readFileSync(path.join(out, 'scenes.json'), 'utf8'));
const which = process.argv[2] || 'all';
const onlyZones = process.argv.slice(3);
const EYE = 7; // Roblox's default camera sits a bit above and behind your head

function hubShots(hub) {
  let x0 = Infinity, z0 = Infinity, x1 = -Infinity, z1 = -Infinity;
  for (const z of hub.zones) {
    x0 = Math.min(x0, z.area.minX); z0 = Math.min(z0, z.area.minZ);
    x1 = Math.max(x1, z.area.maxX); z1 = Math.max(z1, z.area.maxZ);
  }
  const cx = (x0 + x1) / 2, cz = (z0 + z1) / 2;
  const shots = [];
  if (onlyZones.length === 0) {
    shots.push({ name: 'hub-plan', ortho: [x0 - 20, z0 - 20, x1 + 20, z1 + 20] });
    shots.push({ name: 'hub-outside', roofs: true, fov: 50, from: [cx + 60, 140, z1 + 170], at: [cx, 0, cz] });
    shots.push({ name: 'hub-street-approach', roofs: true, from: [x1 + 30, EYE + 4, z1 + 30], at: [cx + 40, 4, cz] });
  }
  for (const z of hub.zones) {
    if (z.connector || (onlyZones.length && !onlyZones.includes(z.id))) continue;
    const a = z.area, y = z.floorY + EYE, zx = (a.minX + a.maxX) / 2, zz = (a.minZ + a.maxZ) / 2;
    const long = (a.maxX - a.minX) >= (a.maxZ - a.minZ);
    const inset = 3;
    if (long) {
      shots.push({ name: `zone-${z.id}-a`, from: [a.minX + inset, y, zz], at: [a.maxX, z.floorY + 3, zz] });
      shots.push({ name: `zone-${z.id}-b`, from: [a.maxX - inset, y, zz], at: [a.minX, z.floorY + 3, zz] });
    } else {
      shots.push({ name: `zone-${z.id}-a`, from: [zx, y, a.maxZ - inset], at: [zx, z.floorY + 3, a.minZ] });
      shots.push({ name: `zone-${z.id}-b`, from: [zx, y, a.minZ + inset], at: [zx, z.floorY + 3, a.maxZ] });
    }
    shots.push({ name: `zone-${z.id}-plan`, ortho: [a.minX - 6, a.minZ - 6, a.maxX + 6, a.maxZ + 6] });
  }
  return shots;
}

function introShots(intro) {
  const shots = [];
  intro.forEach((s, i) => {
    if (!s.camera) return;
    const c = s.camera, n = String(i + 1).padStart(2, '0');
    shots.push({ name: `intro${n}-${s.id}-start`, roofs: false, fov: c.fov, from: c.from, at: c.at });
    if (c.to || c.atTo) shots.push({ name: `intro${n}-${s.id}-end`, roofs: false, fov: c.fov, from: c.to || c.from, at: c.atTo || c.at });
  });
  return shots;
}

function undersideShots(u, i) {
  let x0 = Infinity, z0 = Infinity, x1 = -Infinity, z1 = -Infinity;
  for (const r of u.rooms) {
    x0 = Math.min(x0, r.center[0]); z0 = Math.min(z0, r.center[2]);
    x1 = Math.max(x1, r.center[0]); z1 = Math.max(z1, r.center[2]);
  }
  const h = u.room / 2, y = u.rooms[0].center[1];
  const battle = u.rooms.find((r) => r.kind === 'battle') || u.rooms[0];
  const c = battle.center;
  return [
    { name: `underside${i}-plan`, ortho: [x0 - h, z0 - h, x1 + h, z1 + h] },
    { name: `underside${i}-oblique`, fov: 50, from: [(x0 + x1) / 2 + 40, y + 160, z1 + 170], at: [(x0 + x1) / 2, y, (z0 + z1) / 2] },
    { name: `underside${i}-room`, from: [c[0] - h + 4, y + EYE, c[2] + h - 4], at: [c[0] + h, y + 2, c[2] - h] },
  ];
}

(async () => {
  const browser = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader'] });
  const jobs = [];
  if (which === 'all' || which === 'hub') jobs.push({ kind: 'hub', scene: scenes.hub, shots: hubShots(scenes.hub) });
  if (which === 'intro') jobs.push({ kind: 'hub', scene: scenes.hub, shots: introShots(scenes.intro) });
  if ((which === 'all' || which === 'underside') && onlyZones.length === 0) {
    scenes.underside.forEach((u, i) => jobs.push({ kind: 'underside', scene: u, shots: undersideShots(u, i + 1) }));
  }
  if (which === 'centers') {
    scenes.centers.forEach((u, i) => {
      const h = u.room / 2;
      jobs.push({ kind: 'underside', scene: u, shots: u.rooms.map((r) => {
        const c = r.center;
        return { name: `centers${i + 1}-${r.kind}`, from: [c[0] + 6, c[1] + EYE + 3, c[2] + h - 3], at: [c[0], c[1] + 3, c[2] - h + 4] };
      }) });
    });
  }
  if (which === 'battle') {
    scenes.battle.forEach((b, i) => {
      const w = i + 1, o = b.origin;
      jobs.push({ kind: 'underside', scene: { parts: b.parts, mood: b.mood }, shots: [
        { name: `battle${w}-wide`, fov: b.wide.fov, from: b.wide.from, at: b.wide.at },
        { name: `battle${w}-enemies`, fov: 40, from: [o[0], o[1] + 6, o[2] + 14], at: [o[0], o[1] + 4, o[2] - 6] },
      ] });
      const half = Math.ceil(b.names.length / 2);
      const shots = [];
      for (const [k, from, to] of [[1, 0, half], [2, half, b.names.length]]) {
        const x0 = b.xs[from], x1 = b.xs[to - 1], cx = (x0 + x1) / 2;
        shots.push({ name: `battle${w}-lineup${k}`, fov: 40, from: [o[0] + cx, o[1] + 7, o[2] - 60 + 30 + (x1 - x0) * 0.6], at: [o[0] + cx, o[1] + 5, o[2] - 60] });
      }
      for (const p of b.phones) {
        jobs.push({ kind: 'underside', scene: { parts: b.parts, mood: b.mood }, viewport: { width: p.w, height: p.h }, boxes: p.boxes,
          shots: [{ name: `battle${w}-${p.name.replace(' ', '-')}`, fov: p.shot.fov, from: p.shot.from, at: p.shot.at }] });
      }
      jobs.push({ kind: 'underside', scene: { parts: b.lineup.concat([{ name: 'Floor', pos: [o[0], o[1] - 0.5, o[2] - 60], size: [200, 1, 60], color: [40, 30, 60], material: 'SmoothPlastic', shape: 'Block', transparency: 0 }]), mood: b.mood }, shots });
    });
  }
  if (which === 'town') {
    const t = scenes.town;
    jobs.push({ kind: 'hub', scene: Object.assign({}, scenes.hub, { parts: scenes.hub.parts.concat(t.parts) }),
      shots: t.people.map((p) => {
        // NpcController faces each figure toward the middle of the map, so look from that side.
        const [x, y, z] = p.pos, len = Math.hypot(x, z) || 1;
        const dx = -x / len, dz = -z / len;
        return { name: `town-${p.id}${p.grey ? '-grey' : ''}`, roofs: false, fov: 50,
          from: [x + dx * 12, y + 6, z + dz * 12], at: [x, y + 3, z] };
      }) });
  }
  if (which === 'act2') {
    const a = scenes.act2, [x, y, z] = a.at;
    const shot = (name) => ({ name, roofs: false, fov: 50, from: [x - 2, 7, z + 22], at: [x - 2, y - 5, z] });
    jobs.push({ kind: 'hub', scene: scenes.hub, shots: [shot('act2-before')] });
    jobs.push({ kind: 'hub', scene: Object.assign({}, scenes.hub, { parts: a.after.parts }), shots: [shot('act2-after')] });
    jobs.push({ kind: 'hub', scene: Object.assign({}, scenes.hub, { parts: a.back.parts }), shots: [shot('act2-back')] });
    const [lx, ly, lz] = a.libraryAt;
    const lib = (name) => ({ name, roofs: false, fov: 55, from: [lx + 3, ly + 2, lz - 12], at: [lx, ly - 1, lz] });
    jobs.push({ kind: 'hub', scene: Object.assign({}, scenes.hub, { parts: a.back.parts }), shots: [lib('act2-library-before')] });
    jobs.push({ kind: 'hub', scene: Object.assign({}, scenes.hub, { parts: a.library.parts }), shots: [lib('act2-library')] });
    const [kx, ky, kz] = a.lakeAt;
    const lake = (name) => ({ name, roofs: false, fov: 60, from: [kx - 6, ky + 3, kz - 16], at: [kx - 5, ky - 1, kz + 1] });
    jobs.push({ kind: 'hub', scene: Object.assign({}, scenes.hub, { parts: a.lake.parts }), shots: [lake('act2-lake')] });
    const [px, py, pz] = a.paleAt;
    const pale = (name) => ({ name, roofs: false, fov: 55, from: [px - 4, py - 10, pz + 34], at: [px, py + 3, pz] });
    jobs.push({ kind: 'hub', scene: Object.assign({}, scenes.hub, { parts: a.pale.parts }), shots: [pale('act3-banner')] });
  }
  if (which === 'fx') {
    const f = scenes.fx;
    jobs.push({ kind: 'underside', scene: { parts: f.parts, mood: f.mood }, shots: [
      { name: 'fx-row1', fov: 40, from: [(f.xs[0] + f.xs[3]) / 2, 12, 62], at: [(f.xs[0] + f.xs[3]) / 2, 5, 0] },
      { name: 'fx-row2', fov: 40, from: [(f.xs[4] + f.xs[6]) / 2, 12, 52], at: [(f.xs[4] + f.xs[6]) / 2, 5, 0] },
      { name: 'fx-echo', fov: 50, from: [-6, 9, 32], at: [0, 6, 14] },
    ] });
  }
  for (const job of jobs) {
    const page = await browser.newPage({ viewport: job.viewport || { width: 1280, height: 720 } });
    page.on('pageerror', (e) => console.error('page error:', e.message));
    await page.setContent(fs.readFileSync(path.join(here, 'view.html'), 'utf8').replace(
      '<script>', '<script>' + fs.readFileSync(path.join(here, 'node_modules/three/build/three.min.js'), 'utf8') + '</script><script>'));
    await page.waitForFunction(() => window.ready === true);
    await page.evaluate(([s, k]) => window.build(s, k), [job.scene, job.kind]);
    for (const shot of job.shots) {
      await page.evaluate((s) => window.shoot(s), shot);
      const file = path.join(out, shot.name + '.png');
      if (job.boxes) {
        // The battle HUD's boxes, see-through, so you can tell what they hide.
        await page.evaluate((boxes) => {
          for (const b of boxes) {
            const d = document.createElement('div');
            d.style.cssText = `position:fixed;left:${b.x0}px;top:${b.y0}px;width:${b.x1 - b.x0}px;height:${b.y1 - b.y0}px;` +
              'background:rgba(255,246,228,0.35);border:2px solid #fff;font:12px sans-serif;color:#fff;box-sizing:border-box';
            d.textContent = b.name;
            document.body.appendChild(d);
          }
        }, job.boxes);
        await page.screenshot({ path: file });
      } else {
        await page.locator('canvas').screenshot({ path: file });
      }
      console.log(path.relative(process.cwd(), file));
    }
    await page.close();
  }
  await browser.close();
})();
