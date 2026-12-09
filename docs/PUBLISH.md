# 发布与托管

当前状态：**已上线 → <https://HuangFF1.github.io/portfolio/>**（GitHub Pages，push 自动部署）

| 远端 | 地址 | 状态 |
|---|---|---|
| `origin` | `git@gitee.com:summer-clear-sky/portfolio.git` | ✅ 已推送，仅作代码仓库（Gitee Pages 已于 2024 年下线） |
| `github` | `git@github.com:HuangFF1/portfolio.git` | ✅ 已推送，GitHub Pages 站点源 |

## 日常发布（已配好，两条命令）

```powershell
cd D:\测试\portfolio
git add .
git commit -m "update: 新增项目 X"
git push origin main      # Gitee
git push github main      # GitHub → Pages 约 1 分钟后自动重建
```

GitHub Pages 不需要像 Gitee 那样手动点「更新」，push 到 `main` 即触发构建。

## 本次上线做了什么

1. Gitee 建公开仓库 → 推送 `main`（保留双份代码）。
2. GitHub 加本机 SSH 公钥（账号 `HuangFF1`）→ 建公开仓库 `portfolio` → 添加 `github` 远端并推送。
3. 仓库 **Settings → Pages**：Source = `Deploy from a branch`，Branch = `main`，目录 `/ (root)`，勾选 **Enforce HTTPS**。
4. 仓库根加 `.nojekyll`，跳过 Jekyll 处理，纯静态直出、构建更快。

## 排错

| 现象 | 原因 / 处理 |
|---|---|
| `https://HuangFF1.github.io/portfolio/` 返回 404 | Pages 还没构建完（等 1–2 分钟）；或 Source 分支不是 `main`；或仓库是 Private |
| Settings 里没有 Pages 菜单 | 账号邮箱未验证：<https://github.com/settings/emails> |
| 页面能开但卡片区空白、统计是「—」 | `data/projects.js` 没加载成功，先 `node --check data/projects.js`，再看浏览器控制台 |
| 封面图不显示 | `assets/covers/` 路径写错或文件没推送；`loading="eager"` 已设为默认，避免懒加载在窄视口下不触发 |
| push 被拒 `non-fast-forward` | 远端有提交：`git pull --rebase github main` 后重试 |
| 想看构建日志 | 仓库 **Actions** 页，找 `pages build and deployment` |

## 其他托管路径

Gitee Pages、CODING Pages 均已下线；需要换平台时看 [DEPLOY-WEB.md](DEPLOY-WEB.md)（GitHub / Cloudflare Pages / Netlify / Vercel / 自有服务器 nginx，脚本 `deploy/publish.ps1`）。

## 免托管版本

```powershell
node tools/build-standalone.mjs
```

产出 `dist/portfolio.html` —— CSS、JS、数据、6 张 SVG 封面全部 base64 内联，0 外部引用，双击即开，可当附件直接发人。

## 附：Gitee 侧的历史步骤（保留备查）

Gitee 仍是代码备份仓库，建仓/推送流程未变：

```powershell
git remote add origin git@gitee.com:summer-clear-sky/portfolio.git
git push -u origin main
```

公钥在 <https://gitee.com/profile/sshkeys>；`ssh -T git@gitee.com` 看到 `successfully authenticated` 即通。
