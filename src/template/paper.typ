#import "mod.typ": *
#import "../mod.typ": pro-tip

#show: book.page.with(title: [论文模板])

本专题总结使用与定制学术论文模板（期刊/会议论文及中文学位论文）的通用方法；IEEE 双栏模板的内部实现细节可参考《制作一个IEEE模板》。

== 优先用 `typst init` 初始化现成模板

写论文不需要从白纸起步，Typst CLI 内置 `typst init` 可直接从 Typst Universe（https://typst.app/universe）拉取现成模板。

例如初始化官方维护的 IEEE 双栏会议论文模板：

```bash
typst init @preview/charged-ieee:0.1.4 my-ieee-paper
```

或者初始化中文高校学位论文模板（可在 Typst Universe 按目标高校名检索，以下以南京大学模板为例）：

```bash
typst init @preview/modern-nju-thesis:0.4.1 my-thesis
```

== 高频格式要求的极简配置

改造模板或自建轻量论文时，绝大多数格式规范都可以用几行规则或成熟小包解决：

+ *图表与公式按章编号（如 `图 1.1`、`式 (2.1)`）*：不必手写多个计数器重置规则，直接用 `@preview/i-figured:0.2.4` 两行搞定：
  ```typ
  #import "@preview/i-figured:0.2.4"
  #set heading(numbering: "1.1")
  #show heading: i-figured.reset-counters
  #show figure: i-figured.show-figure
  #show math.equation: i-figured.show-equation
  ```
+ *表题置顶、图题置底*：一行 `show` 规则即可统一规范所有表格：
  ```typ
  #show figure.where(kind: table): set figure.caption(position: top)
  ```
+ *国标 / 国际参考文献样式*：Typst 原生内置 CSL 引擎，直接切换 `"gb-7714-2015-numeric"`、`"gb-7714-2015-author-date"`、`"ieee"` 或传入自定义 `.csl` 文件：
  ```typ
  #bibliography("refs.bib", title: [参考文献], style: "gb-7714-2015-numeric")
  ```
+ *摘要罗马页码与正文重置*：前置目录页设 `set page(numbering: "I")`，进入正文时执行 `counter(page).update(1)` 并切回 `set page(numbering: "1")`。

== 三线表与表题置顶预览

#code(al: top, ```typ
#show figure.where(kind: table): set figure.caption(position: top)
#set figure(supplement: [表])

#figure(
  caption: [不同排版工具的增量编译耗时],
  table(
    columns: 3, stroke: none,
    table.hline(stroke: 1pt),
    table.header([*工具*], [*50 页*], [*200 页*]),
    table.hline(stroke: 0.5pt),
    [Typst], [18 ms], [45 ms],
    [LaTeX], [3.2 s], [11.5 s],
    table.hline(stroke: 1pt),
  ),
)
```)

#pro-tip[
  使用 `@preview/i-figured` 时，交叉引用标签需按类型加前缀（图片 `@fig:name`、表格 `@tbl:name`、公式 `@eqt:name`）；若仅需多行公式按需编号，可配合 `@preview/equate:0.3.3`。
]
