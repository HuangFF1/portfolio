/**
 * 构建可发布产物：
 *   dist/site/           → 精简站点目录（index.html + assets + data），供任意静态托管上传
 *   dist/portfolio.html  → 全内联单文件，双击即开、可当附件发给任何人
 *
 * 用法：node tools/build-standalone.mjs
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '..');
const dist = path.join(root, 'dist');
const site = path.join(dist, 'site');

/* ---------- 收集 SVG 并转 data URI ---------- */
const svgMap = new Map();
function walk(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(full);
    else if (entry.name.toLowerCase().endsWith('.svg')) {
      const rel = path.relative(root, full).split(path.sep).join('/');
      const b64 = fs.readFileSync(full).toString('base64');
      svgMap.set(rel, `data:image/svg+xml;base64,${b64}`);
    }
  }
}
walk(path.join(root, 'assets'));

/* 长的先替换，避免 assets/covers/x.svg 被更短的路径前缀吃掉 */
const keys = [...svgMap.keys()].sort((a, b) => b.length - a.length);
function inlineAssets(text) {
  let out = text;
  for (const k of keys) out = out.split(k).join(svgMap.get(k));
  return out;
}

/* ---------- 生成 ---------- */
fs.rmSync(dist, { recursive: true, force: true });
fs.mkdirSync(site, { recursive: true });

fs.copyFileSync(path.join(root, 'index.html'), path.join(site, 'index.html'));
for (const dir of ['assets', 'data']) {
  fs.cpSync(path.join(root, dir), path.join(site, dir), { recursive: true });
}

const htmlSrc = fs.readFileSync(path.join(root, 'index.html'), 'utf8');
const dataSrc = fs.readFileSync(path.join(root, 'data', 'projects.js'), 'utf8');

const dataInlined = inlineAssets(dataSrc);
const tag = '<script src="data/projects.js"></script>';
if (!htmlSrc.includes(tag)) throw new Error('index.html 里找不到 ' + tag);

let html = htmlSrc.replace(tag, () => `<script>\n${dataInlined}\n</script>`);
html = inlineAssets(html);
html = html.replace('<meta charset="utf-8" />', '<meta charset="utf-8" />\n<!-- 单文件构建产物：数据与封面已内联，无需同目录资源 -->');

const single = path.join(dist, 'portfolio.html');
fs.writeFileSync(single, html, 'utf8');

const kb = (p) => (fs.statSync(p).size / 1024).toFixed(1) + ' KB';
const siteFiles = [];
(function count(dir) {
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, e.name);
    e.isDirectory() ? count(full) : siteFiles.push(full);
  }
})(site);

console.log('SVG 内联:', svgMap.size, '个');
console.log('dist/site/         ', siteFiles.length, '个文件，', kb(path.join(site, 'index.html')), '(index.html)');
console.log('dist/portfolio.html', kb(single), '(单文件)');
