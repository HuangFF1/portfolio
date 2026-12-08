# 页面托管：Gitee Pages 下线之后怎么办

## 先说结论

**Gitee Pages 不是你没有找到，是它已经下线了。**

- Gitee 官方在 2024 年 4–5 月关闭了 Pages：`由于不可抗原因，Pages 服务已经下线，暂无具体计划再次上线`（[反馈帖 I9LOM3](https://gitee.com/oschina/git-osc/issues/I9LOM3)、[I9L0LN](https://gitee.com/oschina/git-osc/issues/I9L0LN)、[IAJJZV](https://gitee.com/oschina/git-osc/issues/IAJJZV)），此后只对企业版开放。
- 官方帮助页标题直接是「功能已下线」：<https://gitee.com/help/articles/4228>
- **CODING Pages** 也已于 2025-09-01 随 CODING DevOps 系列一起下线。
- **AtomGit Pages** 目前系统升级暂停申请，且不支持自定义域名。

所以仓库本身没问题，只是这条路没了。下面是 2026 年底仍然可用的替代方案。

## 方案对比

| 平台 | 费用 | 国内访问 | 需要什么 | 产出地址 | 自动部署 |
|---|---|---|---|---|---|
| **GitHub Pages** | 免费 | 偏慢、偶尔不稳 | GitHub 账号 + 公钥 | `USER.github.io/portfolio` | ✅ push 即部署 |
| **Cloudflare Pages** | 免费 | 一般可访问 | 账号（直传目录，不用 Git） | `portfolio.pages.dev` | 手动命令 |
| **Netlify** | 免费 100GB/月 | 一般 | 账号 | `xxx.netlify.app` | 手动命令 |
| **Vercel** | 免费 Hobby | 一般（域名时有干扰） | 账号 | `xxx.vercel.app` | 手动命令 |
| **腾讯云 EdgeOne Pages** | 免费额度 | **快**（国内节点） | 实名认证 | `xxx.edgeone.app` | 控制台上传 |
| **自有服务器 + nginx** | 你的服务器 | 取决于机器 | 能 ssh 的机器 | 自己的域名/IP | scp 上传 |
| ~~Gitee Pages~~ | — | — | — | — | ❌ 已下线 |
| ~~CODING Pages~~ | — | — | — | — | ❌ 2025-09 下线 |

> 想用**自己的域名**：国内平台（EdgeOne、OSS/COS）要求域名已 ICP 备案；海外平台（GitHub / Cloudflare / Netlify / Vercel）不需要备案，给的是平台子域名，绑自有域名也免备案。

## 一条命令发布

脚本在 `deploy/publish.ps1`，会先构建 `dist/site`（可部署目录）和 `dist/portfolio.html`（单文件版）：

```powershell
# 看所有选项
powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1 -Target list

# 先只看命令，不真发
powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1 -Target cloudflare -DryRun

# 真发（首次会弹浏览器授权）
powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1 -Target cloudflare
powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1 -Target netlify
powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1 -Target vercel

# 自有服务器（先把公钥加到服务器 authorized_keys）
powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1 -Target server `
  -ServerHost 1.2.3.4 -ServerUser root -RemotePath /var/www/portfolio
```

## 各平台具体步骤

### A. GitHub Pages（推荐：免费 + 自动部署）

```powershell
# 1. 本机公钥（还没注册 GitHub 的话先注册）
Get-Content $env:USERPROFILE\.ssh\id_ed25519.pub | Set-Clipboard
# 2. GitHub → Settings → SSH and GPG keys → New SSH key → 粘贴
ssh -T git@github.com     # 看到 "Hi USER! You've successfully authenticated" 即成功
# 3. 网页新建仓库 portfolio（不要勾 README / .gitignore / license）
# 4. 推送
powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1 -Target github
# 5. 仓库 Settings → Pages → Source: Deploy from a branch → main / (root) → Save
```

产物地址 `https://USER.github.io/portfolio/`，几十秒后生效；之后每次 `git push` 自动重新部署，不需要点按钮。根目录也能直接放 `index.html`，仓库里的 `data/`、`assets/` 会被一起发布。

### B. Cloudflare Pages（不用 Git 仓库，直接传目录）

```powershell
powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1 -Target cloudflare
```

内部执行的是 `npx wrangler pages deploy dist/site --project-name portfolio`。首次会打开浏览器登录 Cloudflare 并授权，之后凭据留在本机。要绑定自定义域名，在 Cloudflare 控制台 Pages 项目里加 Custom domain。

### C. Netlify / Vercel

```powershell
powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1 -Target netlify   # npx netlify-cli deploy --dir dist/site --prod
powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1 -Target vercel    # npx vercel deploy dist/site --prod
```

也可以直接把 `dist/site` 拖到 <https://app.netlify.com/drop>，不用命令行。

### D. 腾讯云 EdgeOne Pages（国内最快）

控制台 → Pages → 新建项目 → 上传 `dist/site`（或关联 Git 仓库）→ 发布。需要腾讯云账号实名认证，免费额度足够个人作品集。子域名形如 `xxx.edgeone.app`，绑自有域名要备案。

### E. 自有服务器 + nginx

```powershell
powershell -ExecutionPolicy Bypass -File .\deploy\publish.ps1 -Target server `
  -ServerHost 1.2.3.4 -ServerUser root -RemotePath /var/www/portfolio
```

服务器上：

```bash
cp nginx-portfolio.conf /etc/nginx/conf.d/portfolio.conf
nginx -t && systemctl reload nginx
# HTTPS：
apt install certbot python3-certbot-nginx && certbot --nginx -d your.domain.com
```

## 不需要任何平台的做法

`dist/portfolio.html` 是**全内联单文件**：CSS、JS、项目数据、8 张 SVG 封面（base64）全在里面，没有一个外部引用。双击就能打开，也可以：

- 直接当附件发给别人（微信/邮件里点开就能看）
- 丢进任何静态目录、对象存储、内网服务器
- 塞进 U 盘、放进网盘分享

```powershell
node tools/build-standalone.mjs     # 改完 data/projects.js 后重新生成
```

## 常见错误

| 现象 | 原因 / 处理 |
|---|---|
| `Permission denied (publickey)` 推 GitHub | 公钥没加到 GitHub，见上面 A 的第 2 步 |
| Cloudflare 报 project name 已存在 | 换个 `--project-name`，或在控制台删旧项目 |
| 部署成功但页面 404 | 确认上传的是 `dist/site` 而不是 `dist`；`index.html` 必须在根 |
| 页面空白，控制台 `PORTFOLIO is undefined` | `data/projects.js` 语法错，`node --check data/projects.js` |
| 中文乱码 | 文件必须是 UTF-8 **无 BOM**（`index.html`、`data/projects.js` 都是；只有 `.ps1` 用 BOM） |
| 改完数据线上没变 | 重新 `node tools/build-standalone.mjs` 并重新部署 |
