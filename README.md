<div align="center">

<img src="assets/avatar.svg" width="112" alt="夏晴眩" />

# 夏晴眩 · 作品集

*从硬件网关的原始报文，到数据库里的一条历史记录，再到屏幕上一格实时状态 —— 把这三段接成能跑起来的东西。*

`IoT` · `Spring Boot` · `Vue 3` · `Docker`

</div>

---

## 这是什么

一个数据驱动的单页作品集：`data/projects.js` 存项目清单，`index.html` 渲染成卡片墙，推到 Gitee Pages 就是可分享的在线页面。

**私有仓库只在这里露出公开摘要**——架构怎么搭、关键问题怎么解、结果是什么。源码本身不公开，需要时按项目单独授权。

- 🌐 在线预览：**待发布** —— Gitee Pages 已于 2024 年下线（官方回复「由于不可抗原因，Pages 服务已经下线」），替代路径见 [docs/DEPLOY-WEB.md](docs/DEPLOY-WEB.md)
- 📦 免托管版本：`node tools/build-standalone.mjs` 生成 `dist/portfolio.html` —— 全内联单文件，双击即开，可当附件直接发人
- 👤 Gitee 主页：<https://gitee.com/summer-clear-sky>

## 项目

| # | 项目 | 方向 | 技术栈 | 状态 |
|---|------|------|--------|------|
| 01 | [SP-WG200C 厕位监测系统](#01-sp-wg200c-厕位监测系统) | IoT · 全栈 | Spring Boot / Vue 3 / EMQX / MySQL / Redis / Docker | 可运行 · 私有 |
| 02 | [飞书审批驱动的系统状态](#02-飞书审批驱动的系统状态) | 企业集成 · 自动化 | Java 17 / 飞书 oapi-sdk / SQLite / Docker | 可运行 · 私有 |
| 03 | 示例 · 桌面工具 | 桌面端 | C# / .NET / WinForms | 可运行 · 私有 |
| 04 | 示例 · 小程序 | 移动端 | uni-app / Vue 3 / 云开发 | 开发中 · 私有 |
| 05 | 示例 · 自动化脚本 | 自动化 | Python / Playwright / PowerShell | 可运行 · 公开 |

> 03–05 是仓库自带的**占位条目**，用来演示卡片布局。在 `data/projects.js` 里改成你自己的项目，或直接删掉。

---

### 01. SP-WG200C 厕位监测系统

> 基于 SP-WG200C 网关的公厕厕位实时监测系统，单网关 10 个厕位（男 M01–M04 / 女 F01–F06）。

```
SP-WG200C 网关 → MQTT/EMQX → Spring Boot → MySQL + Redis → WebSocket → Vue 3 大屏
```

| 指标 | 值 |
|------|----|
| 厕位 | 10 |
| 容器服务 | 5（EMQX / MySQL / Redis / backend / nginx） |
| 端到端延迟 | < 1s |
| 数据表 | 4（映射 / 当前状态 / 状态历史 / 原始报文） |

**关键设计**

- **防抖状态机**：占用持续 3s 确认、空闲持续 10s 确认、120s 无消息判离线，过滤传感器抖动误报。
- **事务一致性**：Redis 写入与 WebSocket 广播统一放在 `afterCommit` 执行，数据库回滚不会污染缓存。
- **异步批量落库**：原始报文先进内存队列、每秒批量写入，MQTT 消费线程零阻塞。
- **启动顺序可控**：`autoStartup=false` + 手动 `start()`，先预热 Redis 再订阅，杜绝首条消息竞态。
- **锁池设计**：用 `ConcurrentHashMap` 锁池替代 `String.intern()`，避免 JVM 常量池长期膨胀。
- **可观测**：Actuator 健康检查（含 MQTT、Redis 组件状态）、Prometheus 指标、Swagger 文档。
- **一键部署**：五容器编排 + MySQL 每日 03:00 自动备份，保留 7 天。

<details>
<summary>展开：数据流与目录结构</summary>

```
[MqttMessageService] 收报文 → 解析 topic/payload → 原始日志入队
        ↓
[ToiletStatusService] 锁池串行 → 映射解析 → 状态判定 → 防抖 → 比对 Redis
        ↓ 仅状态变化时
[事务] UPSERT status + INSERT history → afterCommit → 写 Redis + 发事件
        ↓
[WebSocketHandler] 全量快照 / 增量推送 → [Vue 3] reactive 渲染
```

```
├─ toilet-monitor-backend/    Spring Boot · MQTT · JPA · WebSocket
├─ toilet-monitor-frontend/   Vue 3 · Vite · nginx
├─ docker/emqx/               EMQX 配置 + MySQL 认证初始化
├─ scripts/                   MQTT / WS 测试脚本
└─ docs/                      调试记录
```
</details>

---

### 02. 飞书审批驱动的系统状态

> 加班 / 外出 / 出差审批的状态变化，自动映射成飞书个人系统状态的开关——审批通过到点开启，驳回 / 撤销 / 删除立即关闭。

```
飞书审批事件 → SQLite（event_id 去重 + 事务 ACK）→ 到点调度 → batch_open / batch_close → 重试与对账
```

| 指标 | 值 |
|------|----|
| 审批类型 | 3（加班 / 外出 / 出差） |
| 规模 | 40 个主类 · 60 个测试类 · 约 2 万行 Java |
| 事件恢复 | 重启恢复 PENDING / PROCESSING / FAILED，指数退避至 300s |
| 交付形态 | Shade 可执行 JAR / Docker Compose / systemd / Windows 服务 |

**关键设计**

- **先落库再 ACK**：回调事件写入 SQLite 事务后才确认，唯一 `event_id` 去重；进程崩溃重启后未完成事件继续执行。
- **时间语义分层**：APPROVED 不立即开启，到单据开始时间才 `batch_open`，并带 `end_time` 由飞书到点自动关闭；驳回 / 撤销 / 删除 / 撤回则立即关闭。
- **区间聚合**：同一人同一状态的多张单据按有效时段聚合，重叠与非连续行程都不会误关——所有来源失效才 `batch_close`。
- **优先级不硬编码**：业务序 `TRIP > OUT > OVERTIME` 叠加夜间分段例外；priority 读租户已占用集合后动态分配，冲突 `2005005` 重算并写审计。
- **离线对账 + 补偿**：窗口拆分 → 检查点恢复 → 分页拉取（`has_more=false` 才判完成）→ 跨页去重 → 差异分类 → 幂等补偿任务，失败窗口从 60s 起退避、5 次转死信。
- **运维可见**：`/admin` 只读控制台（Token 鉴权、手动触发拉取、审计日志）、`HEALTHY / DEGRADED / UNHEALTHY` 合成评级、`/health` 与 `/health/detail`，输出不含 token / open_id 明文。

<details>
<summary>展开：处理流程</summary>

```
飞书审批事件
   ├─ 长连接：官方 SDK EventDispatcher 回调（加班 / 外出 / 出差）
   └─ Webhook：POST → 签名校验 → AES 解密 → Verify Token
                └─ event_id 去重 → SQLite 事务提交 → 200
                             │
                             └→ 到开始时间才调度
                                  ├─ 解析 open_id / 起止时间（显式时区）
                                  ├─ APPROVED → batch_open(end_time = 单据结束)
                                  └─ REJECTED / CANCELED / REVERTED / DELETED
                                       └ 聚合后 batch_close
                                            └ 失败指数退避重试，完成状态永久留档
```
</details>

---

## 技能

| 分组 | 内容 |
|------|------|
| Backend | Java 17 · Spring Boot · Spring Data JPA · REST · WebSocket · MQTT / Spring Integration · 飞书开放平台 SDK · JUnit 5 |
| Frontend | Vue 3 · Vite · 原生 JS · HTML / CSS · 响应式布局 · WebSocket 客户端 |
| Infra & Data | Docker / Compose · MySQL 8 · SQLite · Redis · EMQX · Nginx · Prometheus / Actuator |
| Tooling | Git / Gitee · PowerShell · Node.js · Linux 运维 · 压力测试脚本 |

---

## 仓库结构

```
portfolio/
├─ index.html            # 单页作品集（无框架、无构建，双击即开）
├─ data/projects.js      # 唯一数据源：改这里就更新全站
├─ assets/
│  ├─ avatar.svg
│  ├─ favicon.svg
│  └─ covers/            # 每个项目一张 SVG 封面
├─ tools/
│  └─ build-standalone.mjs  # 构建 dist/site + dist/portfolio.html
├─ deploy/
│  ├─ publish.ps1        # 一键发布：github / cloudflare / netlify / vercel / server
│  └─ nginx-portfolio.conf  # 自有服务器用的 nginx 配置
├─ docs/
│  ├─ ADD-PROJECT.md     # 如何新增一条项目
│  ├─ DEPLOY-WEB.md      # Gitee Pages 下线后的托管方案对比与步骤
│  └─ PUBLISH.md         # 推到 Gitee 的流程（Pages 部分已过时）
├─ scripts/add-project.ps1
├─ LICENSE
└─ README.md
```

## 本地预览

```powershell
# 方式一：直接双击 index.html（数据是本地 js，file:// 也能跑）

# 方式二：起个静态服务，更接近线上
npx --yes serve .
```

## 发布

Gitee Pages 已下线（2024 年），平台选项与步骤见 [docs/DEPLOY-WEB.md](docs/DEPLOY-WEB.md)。一条命令：

```powershell
node tools/build-standalone.mjs                                        # 生成 dist/site + dist/portfolio.html
powershell -ExecutionPolicy Bypass -File deploy\publish.ps1 -Target list      # 看选项
powershell -ExecutionPolicy Bypass -File deploy\publish.ps1 -Target cloudflare # 或 github / netlify / vercel / server
```

`dist/portfolio.html` 是**全内联单文件**（CSS + JS + 数据 + 8 张 SVG 封面全在里面，零外部引用），双击可看，也能当附件发给别人。

## 更新内容

1. 打开 `data/projects.js`，复制一条项目、改字段——`order` 控制排序，`private` 控制是否显示源码入口。
2. 刷新 `index.html` 看效果；封面图放 `assets/covers/`，没有就自动用 `placeholder.svg`。
3. `git add . && git commit -m "update projects" && git push`，然后在 Gitee Pages 里点「更新」。

不想手写？跑交互式脚本：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\add-project.ps1
```

## 更新日志

- **2026-12** Gitee Pages 下线应对：新增 `tools/build-standalone.mjs`（单文件构建）与 `deploy/publish.ps1`（GitHub / Cloudflare / Netlify / Vercel / 自有服务器五种发布路径）。
- **2026-12** 收录「飞书审批驱动的系统状态」：审批事件 → 系统状态的可靠性链路、离线对账与补偿。
- **2026-12** 仓库建立：数据驱动的单页作品集，收录 SP-WG200C 厕位监测系统。

## 许可

[MIT](LICENSE) · 页面与文字可自由引用，项目截图与源码版权归作者所有。
