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

- 🌐 在线预览：`https://summer-clear-sky.gitee.io/portfolio`（开通 Pages 后生效）
- 👤 Gitee 主页：<https://gitee.com/summer-clear-sky>

## 项目

| # | 项目 | 方向 | 技术栈 | 状态 |
|---|------|------|--------|------|
| 01 | [SP-WG200C 厕位监测系统](#01-sp-wg200c-厕位监测系统) | IoT · 全栈 | Spring Boot / Vue 3 / EMQX / MySQL / Redis / Docker | 可运行 · 私有 |
| 02 | 示例 · 桌面工具 | 桌面端 | C# / .NET / WinForms | 可运行 · 私有 |
| 03 | 示例 · 小程序 | 移动端 | uni-app / Vue 3 / 云开发 | 开发中 · 私有 |
| 04 | 示例 · 自动化脚本 | 自动化 | Python / Playwright / PowerShell | 可运行 · 公开 |

> 02–04 是仓库自带的**占位条目**，用来演示卡片布局。在 `data/projects.js` 里改成你自己的项目，或直接删掉。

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

## 技能

| 分组 | 内容 |
|------|------|
| Backend | Java 17 · Spring Boot · Spring Data JPA · REST · WebSocket · MQTT / Spring Integration |
| Frontend | Vue 3 · Vite · 原生 JS · HTML / CSS · 响应式布局 · WebSocket 客户端 |
| Infra & Data | Docker / Compose · MySQL 8 · Redis · EMQX · Nginx · Prometheus / Actuator |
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
├─ docs/
│  ├─ ADD-PROJECT.md     # 如何新增一条项目
│  └─ PUBLISH.md         # 推到 Gitee + 开 Pages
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

## 更新内容

1. 打开 `data/projects.js`，复制一条项目、改字段——`order` 控制排序，`private` 控制是否显示源码入口。
2. 刷新 `index.html` 看效果；封面图放 `assets/covers/`，没有就自动用 `placeholder.svg`。
3. `git add . && git commit -m "update projects" && git push`，然后在 Gitee Pages 里点「更新」。

不想手写？跑交互式脚本：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\add-project.ps1
```

## 更新日志

- **2026-12** 仓库建立：数据驱动的单页作品集，收录 SP-WG200C 厕位监测系统。

## 许可

[MIT](LICENSE) · 页面与文字可自由引用，项目截图与源码版权归作者所有。
