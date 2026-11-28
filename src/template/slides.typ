#import "mod.typ": *

#show: book.page.with(title: [演示文稿（PPT）])

用 Typst 制作技术报告和学术答辩幻灯片，既能像写 Markdown 一样专注内容，又能原生渲染高清矢量数学公式与代码高亮。常见有“原生极简”与“Touying 框架”两种方案。

== 原生极简方案（零依赖）

如果只需要静态分页幻灯片，把纸张设为 16:9 横屏（`"presentation-16-9"`）并在页脚显示“当前页 / 总页数”：

```typ
#set page(
  paper: "presentation-16-9",
  margin: (x: 2.2cm, y: 1.8cm),
  footer: context align(right, counter(page).display("1 / 1", both: true)),
)
```

再放大正文字号，并让每个一级标题自动另起一页作为新幻灯片标题：

```typ
#set text(size: 20pt)
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  block(below: 1em, text(size: 28pt, fill: rgb("#1e40af"), it.body))
}
```

下面用全宽盒子模拟单张 16:9 幻灯片的左右分栏版面：

#code(al: top, ```typ
#block(width: 100%, inset: 12pt, radius: 4pt, fill: rgb("#f8fafc"), stroke: 0.8pt + rgb("#cbd5e1"))[
  #text(size: 14pt, weight: "bold", fill: rgb("#1e3a8a"))[增量排版引擎]
  #line(length: 100%, stroke: 1pt + rgb("#3b82f6"))
  #grid(
    columns: (1fr, 1fr), column-gutter: 12pt,
    [
      - 语法简洁，实时预览
      - 原生公式与代码高亮
    ],
    align(center + horizon, rect(fill: rgb("#dbeafe"), stroke: 0.6pt + rgb("#3b82f6"), radius: 4pt, inset: 8pt)[
      $ T_"compile" approx O(Delta "AST") $
    ]),
  )
]
```)

== 使用 `@preview/touying`（主流框架）

需要渐进展示、内置学术主题（`simple` / `metropolis` / `university` / `dewdrop` / `aqua` / `stargazer`）、演讲者备注与讲义模式时，推荐使用 `@preview/touying:0.8.0`。先导入主题并配置封面信息：

```typ
#import "@preview/touying:0.8.0": *
#import themes.metropolis: *

#show: metropolis-theme.with(
  aspect-ratio: "16-9",
  config-info(title: [Typst 演示文稿], author: [Alice], date: datetime.today()),
)
#title-slide()
```

正文用一级标题划分章节、二级标题分页，穿插 `#pause` 或 `#uncover(3)[...]` 即可自动拆分渐进动画页：

```typ
= 核心特性
== 渐进动画演示
第一条要点先显示。
#pause
第二条要点在下一页出现，也可用 `#uncover(3)[...]` 控制精确步进。
```

== 实用技巧与动画集成

+ *图表渐进动画*：在 `touying:0.8.0` 中可用 `#let cetz-canvas = touying-reduce.with(cetz)` 或 `touying-reduce.with(fletcher)`，直接在画布或流程图内部穿插 `#pause` 分步显现节点与边。
+ *讲义模式（合并动画页）*：在配置中加入 `config-common(handout: true)`，所有 `#pause` 会合并为最终状态，方便打印或发给听众。
+ *演讲者备注*：用 `#speaker-note[...]` 写提词，配合 `config-common(show-notes-on-second-screen: right)` 导出双屏 PDF，借助 `pdfpc` 或 `pympress` 放映。
+ *中文字体*：演示文稿建议优先选用无衬线黑体（如 `Noto Sans CJK SC`），投影仪远距离辨识度高于细宋体。
