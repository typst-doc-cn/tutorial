#import "mod.typ": *

#show: book.page.with(title: [制作一个IEEE模板])

向 IEEE 会议或期刊投稿时，*不需要自己从零编写模板*——Typst 官方维护的 `@preview/charged-ieee:0.1.4` 已经完整还原了 `IEEEtran` 规范，一行命令即可初始化项目：

```bash
typst init @preview/charged-ieee:0.1.4 my-paper
```

如果你需要修改官方模板，或者自己定制其他双栏会议模板（如 ACM、CVPR、中文双栏期刊），本专题从 `charged-ieee:0.1.4` 源码中提炼了最值得复用的 4 个核心技巧。

== 1. 双栏页顶跨栏标题与 3 人一行作者网格

先启用双栏版面，再用 `place(top, float: true, scope: "parent", ...)` 把论文标题固定在页面顶部并横跨两栏（`scope: "parent"` 表示相对整页而非当前栏定位，`clearance` 控制下方正文留白）：

```typ
#set page(paper: "us-letter", columns: 2)
#set columns(gutter: 12pt)

#place(top, float: true, scope: "parent", clearance: 30pt)[
  #align(center, text(size: 24pt, title))
]
```

作者列表常有多人，为了避免 4 位作者出现“上 3 下 1 偏左”，可以用数组的 `.chunks(3)` 每 3 人切成一行，每一行按实际人数 `row.len() * (1fr,)` 等宽居中：

```typ
#for row in authors.chunks(3) {
  grid(
    columns: row.len() * (1fr,),
    gutter: 12pt,
    ..row.map(author => align(center)[#author.name \ #emph(author.organization)]),
  )
}
```

== 2. 三级差异化标题与致谢节自动跳号

IEEE 规定一级标题用居中的小型大写字母加罗马数字（`I. INTRODUCTION`），但致谢节（`Acknowledgments`）不参与编号；二级标题为斜体大写字母（`A. Background`）。先设好编号格式，再用 `show heading.where(level: 1)` 匹配标题正文并跳过致谢节即可：

```typ
#set heading(numbering: "I.A.a)")

#show heading.where(level: 1): it => {
  let is-ack = it.body in ([Acknowledgment], [Acknowledgments])
  set align(center)
  show: smallcaps
  if it.numbering != none and not is-ack {
    counter(heading).display("I.")
    h(7pt, weak: true)
  }
  it.body
}
```

二级标题直接加斜体即可：`#show heading.where(level: 2): emph`。

== 3. 表题置顶、图题防缩进与参考文献

IEEE 规定表题置顶居中且用罗马数字（`TABLE I`），图题置底左对齐（`Fig. 1.`），同时将 `figure.caption` 包在 `block` 中防止受到正文首行缩进（`par.first-line-indent`）影响：

```typ
#show figure.where(kind: table): set figure(numbering: "I")
#show figure.where(kind: table): set figure.caption(position: top, separator: [\ ])
#show figure.caption: set text(size: 8pt)
#show figure.caption: it => block(it)
```

参考文献直接启用内置 `"ieee"` CSL 样式：

```typ
#set bibliography(title: text(10pt)[References], style: "ieee")
```

此外，官方模板还显式设置了 `set text(font: "TeX Gyre Termes", size: 10pt, spacing: .35em)`，以还原 `IEEEtran.cls` 经典的宽词距与 Times 视觉风格。

== 4. 双栏版式效果预览

在受限容器内预览跨栏标题、作者网格、摘要关键词与双栏正文排布：

#code(al: top, ```typ
#block(width: 100%, stroke: 0.5pt + luma(210), inset: 10pt)[
  #set text(font: "New Computer Modern", size: 8.5pt)
  #align(center)[
    #text(size: 13pt)[Fast Incremental Document Layout] \ #v(0.25em)
    #grid(columns: (1fr, 1fr),
      align(center)[Alice Zhang \ _Typst Research Lab_],
      align(center)[Bob Li \ _Systems Group_])
  ]
  #v(0.5em)
  #columns(2, gutter: 12pt)[
    #set par(justify: true, leading: 0.5em)
    *_Abstract_---We present an incremental layout architecture for rapid document preview.* \
    *_Index Terms_---Incremental layout, typesetting, WebAssembly.*
    #align(center)[#smallcaps[I. Introduction]]
    Incremental compilation avoids recomputing unchanged subtrees when editing long papers.
    #parbreak()
    _A. Motivation_ \ Traditional batch pipelines re-evaluate the entire document on every keystroke.
  ]
]
```)
