# 新增一个项目

全站只有一个数据源：`data/projects.js`。改它，页面和详情弹窗同时更新。

## 一、最短路径：跑脚本

```powershell
# 在仓库根目录
powershell -ExecutionPolicy Bypass -File .\scripts\add-project.ps1
```

按提示填：项目名、一句话简介、详细描述、技术栈（逗号分隔）、标签（逗号分隔）、年份、是否私有。脚本会把新条目插到 `projects: [` 之后，id 自动生成。

想一次给全参数（不交互）：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\add-project.ps1 `
  -Name "内部工单系统" `
  -Tagline "把散落在群里的需求收进一张看板" `
  -Summary "Spring Boot + Vue 3 的轻量工单平台，含权限、通知与统计。" `
  -Stack "Spring Boot,Vue 3,MySQL,Redis" `
  -Tags "全栈,后台" `
  -Year 2026 -Private
```

## 二、手写一条

在 `projects: [` 之后粘一段，字段含义如下：

```js
{
  id: "internal-ticket",            // 唯一，详情弹窗靠它定位；字母/数字/短横线
  name: "内部工单系统",              // 卡片标题
  en: "Internal Ticketing",          // 可选，详情页副标题用
  tagline: "把散落在群里的需求收进一张看板",   // 卡片上的一行简介，控制在 30 字内
  summary: "……",                    // 详情页正文，2–3 句，讲清「解决什么问题 + 你怎么做的」
  tags: ["全栈", "后台"],            // 顶部筛选按钮由这些标签自动汇总
  stack: ["Spring Boot", "Vue 3"],   // 卡片显示前 4 个，其余折叠成 +N
  private: true,                     // true = 显示「私有仓库」，不出现源码按钮
  year: 2026,
  status: "可运行",                  // 可运行 / 开发中 / 暂停（决定小圆点颜色）
  order: 5,                          // 越小越靠前，不填按年份倒序
  cover: "assets/covers/internal-ticket.svg",  // 缺省用 placeholder.svg
  repo: "https://gitee.com/summer-clear-sky/REPO",  // private:true 时不展示
  demo: "https://example.com/demo",  // 可选，公开演示地址
  metrics: [                         // 可选，详情页顶部的小方块
    { label: "模块", value: "6" },
    { label: "响应", value: "<200ms" }
  ],
  highlights: [                      // 详情页「关键点」，建议 3–6 条
    "一句话说清一个设计决策，以及它解决了什么",
    "带上数字更有说服力：耗时从 8s 降到 0.3s",
    "别写「使用了 Redis」，要写「为什么必须用 Redis」"
  ],
  note: "代码私有 · 可申请演示"      // 可选，详情页按钮旁的小字
}
```

> 数组里最后一个对象后面**不要加逗号**，前面每个对象都要有——`projects.js` 是真正的 JS 文件，语法错误会让整页空白。

## 三、做一张封面

`assets/covers/` 下都是 1200×675 的 SVG，直接复制一份改配色最快：

```powershell
Copy-Item assets/covers/sample-c.svg assets/covers/internal-ticket.svg
```

改三处就够：

1. `<linearGradient id="...">` 里两个 `stop-color`（主色）；
2. 中间几何图形（保留结构，换文字）；
3. 底部那行技术栈文案。

用截图也可以：放 16:9 的 png/jpg 到同目录，把 `cover` 改成对应路径即可，卡片会自动裁切填充。

## 四、写完检查

```powershell
# 1. 语法
node --check data/projects.js

# 2. 打开页面看卡片和详情
start index.html
```

- 卡片没出现 → `id` 重复，或该条目前面漏了逗号。
- 顶部筛选少了标签 → 检查 `tags` 拼写。
- 排名不对 → 调 `order`。
