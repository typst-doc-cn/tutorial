#import "mod.typ": *

#show: book.page.with(title: [制作一个CV模板])

写简历最省心的办法是直接初始化社区模板——例如极简学术风 `typst init @preview/chicv:0.1.0`、现代双色风 `@preview/modern-cv:0.10.0` 或多语言模块化简历 `@preview/brilliant-cv:4.1.1`。本专题以广受欢迎的 `skyzh/chicv` 为例，展示为什么一份清爽耐看的简历往往只需二十行原生 Typst 代码。

== `chicv` 的极简秘诀

打开 `skyzh/chicv` 仓库会发现，它的 `lib.typ` 刻意留空——作者没有封装复杂的模板框架，而是全部用原生 `set` / `show` 规则和极少的微函数写成，方便求职者随时微调版面：

+ *紧凑版心*：`set page(margin: (x: 0.9cm, y: 1.3cm))`、`set par(justify: true)`、`show link: underline`。
+ *紧贴标题的分割线 `chiline()`*：用负间距收紧标题与横线之间的空隙，极大节省一页简历的纵向空间：
  ```typ
  #let chiline() = { v(-3pt); line(length: 100%); v(-5pt) }
  ```
+ *弹性空白 `#h(1fr)` 排布条目头*：不需要套 `grid` 或 `table`，一行 `*机构* #h(1fr) 时间 \` 就能实现左对齐机构、右对齐时间的经典简历行。

== 搭建干净的中文简历块

把 `chiline()` 融进二级标题的 `show` 规则后，正文只需像写 Markdown 一样写 `== 教育背景`，条目头用 `#h(1fr)` 两端对齐即可：

#code(al: top, ```typ
#let accent = rgb("#1e3a8a")

#show heading.where(level: 2): it => block(above: 0.8em, below: 0.4em)[
  #text(size: 10.5pt, weight: "bold", fill: accent, it.body)
  #v(-0.45em)
  #line(length: 100%, stroke: 0.7pt + accent)
]

== 教育背景
*某大学* — 计算机科学与技术（本科） #h(1fr) 2022/09 -- 2026/06 \
- GPA 3.85 / 4.0，主修编译原理、分布式系统与计算机图形学
```)

若想在技能清单里用圆角徽章突出关键词，封装一个 5 行的行内 `skill-tag` 即可：

#code(al: top, ```typ
#let skill-tag(label) = box(
  fill: rgb("#eff6ff"),
  stroke: 0.5pt + rgb("#93c5fd"),
  radius: 2pt,
  inset: (x: 5pt, y: 2pt),
  text(size: 8.5pt, fill: rgb("#1e3a8a"), label),
)

#skill-tag[Rust] #h(4pt) #skill-tag[TypeScript] #h(4pt) #skill-tag[Typst] #h(4pt) #skill-tag[Linux]
```)

- 独立 `cv.typ` 文件顶部再补两行 `#set page(paper: "a4", margin: (x: 1.2cm, y: 1.3cm), numbering: none)` 与中西混排字体，即可导出单页 PDF。

== 多页续页提示与开源脱敏

多页简历可以在页底居中放置续页提示（`scope: "parent"` 确保跨栏居中）：

```typ
#let continues-page() = place(bottom + center, dy: -10pt, float: true, scope: "parent",
  text(fill: gray)[... continues on the next page ...])
```

如果要把简历源码开源在 GitHub，又不想暴露手机号或邮箱，可以通过 `sys.inputs` 读取命令行传入的敏感字段：

```typ
#let phone = sys.inputs.at("phone", default: "138-****-****")
```

投递时运行 `typst compile --input phone=138-0000-0000 cv.typ` 输出完整版，直接运行 `typst compile cv.typ` 则输出脱敏公开版，一份源码两用。
