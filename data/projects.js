/* ============================================================
 * 作品集数据源 —— 只改这个文件就能更新 index.html 与 README
 * ------------------------------------------------------------
 * 排序：order 小的在前（不填按 year 倒序）
 * 私有仓库：private: true → 卡片显示「私有仓库」，不出现源码链接，
 *           详情页按钮变为「申请查看私有源码」
 * 新增条目：跑 scripts/add-project.ps1 或照抄下面任意一条改字段
 * ============================================================ */

window.PORTFOLIO = {

  owner: {
    name: "夏晴眩",
    slug: "summer-clear-sky",
    status: "OPEN FOR COLLABORATION",
    tagline: "传感器的一次触发、审批单的一次通过、本机端口的一次占用——本质上都是信号。我的活是把它们接成能跑、能恢复、能运维的系统。",
    gitee: "https://gitee.com/summer-clear-sky",
    email: "",          // 填上邮箱才会出现在「联系」区，例如 "you@example.com"
    website: "https://HuangFF1.github.io/portfolio/",   // 公网作品集（GitHub Pages）
    repoName: "portfolio"
  },

  /* ---------------- 技能矩阵 ---------------- */
  skills: [
    { group: "Backend", items: ["Java 17", "Spring Boot", "Spring Data JPA", "REST API", "WebSocket", "MQTT / Spring Integration", "飞书开放平台 SDK", "JUnit 5"] },
    { group: "Desktop", items: ["C# / .NET 8", "WPF / XAML", "MVVM", "Win32 P/Invoke", "WMI", "Docker Engine API", "Inno Setup", "xUnit"] },
    { group: "Frontend", items: ["Vue 3", "Vite", "原生 JS", "HTML / CSS", "响应式布局", "WebSocket 客户端"] },
    { group: "Infra & Data", items: ["Docker / Compose", "MySQL 8", "SQLite", "Redis", "EMQX", "Nginx", "Prometheus / Actuator"] },
    { group: "Tooling", items: ["Git / Gitee", "PowerShell", "Node.js", "Linux 运维", "压力测试脚本"] }
  ],

  /* ---------------- 项目列表 ---------------- */
  projects: [
    {
      id: "sp-wg200c",
      name: "SP-WG200C 厕位监测系统",
      en: "Smart Restroom Monitor",
      tagline: "从网关原始报文到大屏实时状态的完整 IoT 链路",
      summary: "基于 SP-WG200C 网关的公厕厕位实时监测系统：网关 → MQTT/EMQX → Spring Boot → MySQL + Redis → WebSocket → Vue 3 大屏，单网关 10 个厕位（男 M01–M04 / 女 F01–F06）。含防抖状态机、事务后推送、异步批量落库与 Docker Compose 一键部署。",
      tags: ["IoT", "全栈", "系统集成"],
      stack: ["Spring Boot", "Java 17", "Vue 3", "EMQX", "MySQL 8", "Redis", "Docker Compose", "WebSocket", "Prometheus"],
      private: true,
      year: 2026,
      status: "可运行",
      order: 1,
      cover: "assets/covers/sp-wg200c.svg",
      repo: "https://gitee.com/summer-clear-sky/sp-wg200c",
      metrics: [
        { label: "厕位", value: "10" },
        { label: "容器服务", value: "5" },
        { label: "端到端延迟", value: "<1s" },
        { label: "数据表", value: "4" }
      ],
      highlights: [
        "防抖状态机：占用持续 3s 确认、空闲持续 10s 确认、120s 无消息判离线，过滤传感器抖动误报",
        "事务一致性：Redis 写入与 WebSocket 广播统一放在 afterCommit 执行，数据库回滚不会污染缓存",
        "异步批量落库：原始报文先进内存队列、每秒批量写入，MQTT 消费线程零阻塞",
        "启动顺序可控：autoStartup=false + 手动 start，先预热 Redis 再订阅，杜绝首条消息竞态",
        "锁池设计：用 ConcurrentHashMap 锁池替代 String.intern()，避免 JVM 常量池长期膨胀",
        "一键部署：EMQX / MySQL / Redis / backend / nginx 五容器编排，MySQL 每日 03:00 自动备份保留 7 天",
        "可观测：Actuator 健康检查（含 MQTT、Redis 组件状态）、Prometheus 指标、Swagger 接口文档"
      ],
      note: "代码私有 · 可申请演示"
    },

    {
      id: "feishu-system-status",
      name: "飞书审批驱动的系统状态",
      en: "Feishu Approval → System Status",
      tagline: "审批通过自动开状态，驳回、撤销、删除自动关",
      summary: "把飞书考勤审批与个人系统状态打通：加班、外出、出差三类审批的 APPROVED / REJECTED / CANCELED / REVERTED / DELETED 事件，驱动 open_id 级的状态开关。单机集中式、约 200 人规模，Java 17 + 飞书官方 oapi-sdk + SQLite，带离线对账、补偿任务、运维控制台与可观测指标。",
      tags: ["企业集成", "自动化", "后端"],
      stack: ["Java 17", "飞书开放平台", "SQLite", "Jackson", "JUnit 5", "Docker", "Maven"],
      private: true,
      year: 2026,
      status: "可运行",
      order: 2,
      cover: "assets/covers/feishu-system-status.svg",
      repo: "https://gitee.com/summer-clear-sky/feishu-system-status",
      metrics: [
        { label: "审批类型", value: "3" },
        { label: "Java 主类", value: "40" },
        { label: "测试类", value: "60" },
        { label: "代码行", value: "20k" }
      ],
      highlights: [
        "事件可靠性：回调先写 SQLite 事务再 ACK，唯一 event_id 去重；重启自动恢复 PENDING / PROCESSING / FAILED，失败按 1s→300s 指数退避，死信可内部重投",
        "时间语义分层：APPROVED 不立即开启，到单据开始时间才 batch_open 并带 end_time 由飞书到点自动关闭；驳回 / 撤销 / 删除则立即关闭",
        "区间聚合：同一人同一状态的多张单据按有效时段聚合，重叠与非连续行程都不误关——所有来源都失效才 batch_close",
        "优先级模型：租户内状态互斥展示，业务序 TRIP > OUT > OVERTIME 叠加夜间分段例外；priority 不硬编码，读租户已占用集合后动态分配，撞 2005005 重算并写审计",
        "离线对账与补偿：窗口拆分 → 检查点恢复 → 分页拉取（has_more=false 才判完成）→ 跨页去重 → 差异分类 → 幂等补偿任务；失败窗口 60s 起指数退避、5 次转死信",
        "运维与可观测：/admin 只读控制台（Token 鉴权、手动触发拉取、审计日志）、HEALTHY / DEGRADED / UNHEALTHY 合成评级、/health 与 /health/detail，输出不含 token 与 open_id 明文",
        "工程化：40 个主类 / 60 个测试类约 2 万行 Java，覆盖崩溃注入、并发 upsert、迁移安全、分页失败注入等场景；Shade 可执行 JAR + Docker Compose + systemd + Windows 服务四种交付形态"
      ],
      note: "代码私有 · 可申请演示"
    },

    {
      id: "port-guardian",
      name: "PortGuardian 端口管理工具",
      en: "Port Guardian",
      tagline: "看清本机谁占了端口，并且安全地结束它",
      summary: "面向 Windows 10/11 的本地端口查看与进程管理工具：IP Helper API 直接读 TCP/UDP、IPv4/IPv6 端口表，关联进程名称、路径、启动时间、运行用户与内存；识别 MQTT / Spring Boot / MySQL / Redis / PostgreSQL / EMQX 等开发服务，区分 Docker、WSL 与 VMware / VirtualBox / Hyper-V / QEMU 环境。C# + .NET 8 + WPF，自包含单文件 EXE，托盘常驻并监控端口变化。",
      tags: ["桌面端", "Windows", "工具"],
      stack: ["C#", ".NET 8", "WPF", "Win32 P/Invoke", "Docker Engine API", "WMI", "xUnit", "Inno Setup"],
      private: true,
      year: 2026,
      status: "可运行",
      order: 3,
      cover: "assets/covers/port-guardian.svg",
      repo: "https://gitee.com/summer-clear-sky/port-guardian",
      metrics: [
        { label: "代码行", value: "7.5k" },
        { label: "测试文件", value: "22" },
        { label: "页签", value: "3" },
        { label: "发布形态", value: "单 EXE" }
      ],
      highlights: [
        "端口数据直取内核表：iphlpapi.dll 的 GetExtendedTcpTable / GetExtendedUdpTable，TCP、UDP、IPv4、IPv6 一次取全；ERROR_INSUFFICIENT_BUFFER 触发缓冲重取（最多 3 轮），进程信息按 4 路并发补齐，扫描期间界面不阻塞",
        "结束进程三重校验：系统关键进程保护名单（system / svchost / lsass / csrss…）+ 完整进程树递归检查 + 操作前复核 PID、进程名、启动时间，任一项对不上就拒绝执行",
        "端口变化监控不误报：首个快照只作为基线，已有监听不会被当成新开放；之后按 endpoint 做 diff，产出 PORT_OPEN / PORT_CLOSED 并写入 operation.log",
        "归属识别三层：WMI 取进程命令行 → 服务分类器判断开发服务 → 再区分 Docker（npipe / unix socket 调 Engine API 拿容器与发布端口）、WSL 转发，以及 VMware / VirtualBox / Hyper-V / QEMU 宿主进程",
        "桌面工程细节：自包含单文件 EXE（无需装 .NET）+ Inno Setup 安装包；托盘常驻、单实例命令转发（--minimized / --open / --exit）、HKCU 开机启动，配置用同目录临时文件原子替换",
        "设计系统先行：design.md 冻结 Blue Night Workspace 的配色、字号、间距与组件规格（对比度不低于 4.5:1），页面只准引用主题资源，不许自行新增近似色",
        "远程扩展：新增 Agent 与 Remote.Contracts（节点身份、心跳、快照与增量检测），并留下 24 小时 soak 验证记录与 RC1 压力/ TCP / UDP / Docker 证据目录"
      ],
      note: "代码私有 · 可申请演示"
    }
  ]
};
