# 推到 Gitee 并开通 Pages

> ⚠️ **Gitee Pages 已于 2024 年下线**（官方回复「由于不可抗原因，Pages 服务已经下线，暂无具体计划再次上线」，帮助页 <https://gitee.com/help/articles/4228> 标题即「功能已下线」），服务菜单里不会再出现这个入口。
>
> 本文第 1、2 节（建仓库 + 推送）仍然有效；第 3 节及以后已过时，页面托管请改看 [DEPLOY-WEB.md](DEPLOY-WEB.md)。

## 0. 前置检查（本机已通过）

```powershell
git --version                 # git 2.56 ✓
ssh -T git@gitee.com          # Hi 夏晴眩(@summer-clear-sky)! ✓
```

SSH 已经能认证，后面全部用 `git@gitee.com:` 地址，不用输密码。

## 1. 在 Gitee 建空仓库

浏览器打开 <https://gitee.com/projects/new>：

| 选项 | 填什么 |
|------|--------|
| 仓库名称 | `portfolio` |
| 路径 | `summer-clear-sky/portfolio` |
| 仓库介绍 | 夏晴眩的项目作品集 · IoT / 后端 / 前端 / 部署 |
| 可见性 | **公开**（Pages 页面要给外人看，私有仓库无法公开访问） |
| 初始化仓库 | **全部不勾**（不要 README、不要 .gitignore、不要许可证） |
| 语言 / 模板 | 随意，建议 `JavaScript` |

> 勾了「使用 Readme 初始化」会让首次 push 被拒，处理方式见文末「首次 push 被拒」。

## 2. 首次推送

```powershell
cd D:\测试\portfolio
git remote add origin git@gitee.com:summer-clear-sky/portfolio.git
git push -u origin main
```

已有提交时这步直接完成；若提示 `remote: …` 权限错误，回去确认公钥在 <https://gitee.com/profile/sshkeys>。

## 3. 开通 Gitee Pages

1. 仓库页顶部 **服务** → **Gitee Pages**。
2. 首次使用要求**实名认证**，按提示走完（身份证 + 人脸）。
3. 部署设置：
   - 部署分支：`main`
   - 部署目录：**留空**（仓库根目录就是站点根目录）
   - 强制 HTTPS：**勾选**
4. 点 **启动**，等 1–3 分钟。

访问地址：

```
https://summer-clear-sky.gitee.io/portfolio
```

把这个地址填回 `README.md` 和 `data/projects.js` 里的 `website` 字段（可选）。

## 4. 每次更新后

Gitee Pages 免费版**不会自动重新部署**：

```powershell
git add .
git commit -m "update: 新增项目 X"
git push
```

然后回 Pages 页面点 **更新**（在同一个「服务 → Gitee Pages」里），等 1 分钟左右生效。

Pro 版支持 push 后自动部署，个人免费版就手动点一下。

## 5. 自定义域名（可选）

需要 Gitee Pages Pro。开启后把域名 CNAME 解析到 `summer-clear-sky.gitee.io`，再在 Pages 设置里填域名并申请 HTTPS 证书。

## 6. 常见问题

| 现象 | 处理 |
|------|------|
| 首次 push 被拒：`fetch first` | 远端有初始化提交：`git pull --rebase origin main` 后再 push |
| `Permission denied (publickey)` | 公钥没进 Gitee，或换了机器：`Get-Content $env:USERPROFILE\.ssh\id_ed25519.pub \| Set-Clipboard` 粘贴到 SSH 公钥页 |
| Pages 打开是 404 | 分支名写错（默认可能是 `master`），或 Pages 还没点「启动」；仓库必须是公开的 |
| 页面空白、控制台报 `PORTFOLIO is undefined` | `data/projects.js` 语法错误：`node --check data/projects.js` |
| 卡片封面不显示 | 路径写错或文件没提交；缺省会自动回落到 `placeholder.svg` |
| 样式正常但中文乱码 | 文件必须以 **UTF-8（无 BOM）** 保存，Gitee Pages 的静态文件不带 charset 推断 |
| 更新后线上还是旧版 | 忘了在 Pages 页面点「更新」 |
