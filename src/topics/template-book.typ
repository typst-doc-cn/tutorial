#import "mod.typ": *

#show: book.page.with(title: [制作一个书籍模板])

如果只是写一本技术手册或小说，Typst Universe 已有开箱即用的书籍模板——例如 `typst init @preview/wonderous-book:0.1.2`、`@preview/orange-book:0.7.1` 或 `@preview/ilm:3.0.0`，几秒即可开始写作。本专题参考社区书籍模板 `frugal-10191/frugal-typst`（一套带全幅封面、章首横幅与双面页眉的印刷风书籍模板，并将其旧版 `locate` 升级为 Typst 0.15 的 `context` 写法），拆解自制书籍模板最关键的 3 个短模块。

== 1. 全出血封面与分段页码

封面页通常不需要页眉、页码与常规页边距，用一次性的 `page(margin: 0cm, ...)` 单独包裹即可（需要铺满整页封面底图时，可再传入 `background: image(...)`）：

```typ
#page(margin: 0cm, header: none, numbering: none)[
  #align(center + horizon, block(width: 100%, fill: rgb("#e0e7ff"), inset: 2cm)[
    #text(size: 24pt, weight: "bold")[书名] \ #v(0.5em) 作者
  ])
]
```

紧接着的前言部分（版权页与目录）一般使用小写罗马页码，用 `align(bottom)` 把版权声明沉底：

```typ
#set page(numbering: "i")
#page(header: none)[#align(bottom)[© 2026 版权声明]]
#outline(title: [目录], indent: auto)
```

进入正文前，用 `pagebreak(to: "odd", weak: true)` 强制从奇数右页开篇（若当前已在空白奇数页则不插多余空白页），再重置计数器并切回阿拉伯页码：

```typ
#pagebreak(to: "odd", weak: true)
#counter(page).update(1)
#set page(numbering: "1")
```

== 2. 奇偶页镜像动态页眉

双面印刷的书籍通常会在奇数页显示当前章名、偶数页显示当前节名（或镜像排布页码），并且在每章开头第一页自动隐藏页眉，避免和章标题重复。

=== 用现成库：`@preview/hydra`（推荐）

不必手写复杂的页面查询逻辑——社区专门用于动态页眉的包 `@preview/hydra:0.6.3` 会自动追踪当前页所属的各级标题，并在新章首页自动隐藏页眉。其中 `hydra(1)` 表示当前一级标题（章），`hydra(2)` 表示当前二级标题（节）：

```typ
#import "@preview/hydra:0.6.3": hydra

#set page(header: context {
  if calc.odd(here().page()) {
    align(right, emph(hydra(1)))
  } else {
    align(left, emph(hydra(2)))
  }
})
```

- `here().page()` 返回当前页的物理页码，配合 `calc.odd(...)` 判断奇偶页，分别右对齐或左对齐排布。

=== 手写原理（拆成两步）

如果不想引入外部包，也可以利用#(refs.content-stateful)[《状态化》]中学过的 `context` 与 `query` 手动实现，核心分为两步。

第一步，查询当前页之前出现过的所有一级标题，取最后一个作为当前所属章；如果还在正文之前，或者这一章正好从当前页开始，就返回 `none` 表示本页不画页眉：

```typ
#let current-chapter() = {
  let chapters = query(heading.where(level: 1).before(here()))
  if chapters.len() == 0 { return none }
  let chapter = chapters.last()
  if chapter.location().page() == here().page() { return none }
  chapter
}
```

第二步，在 `set page(header: context ...)` 里取出当前章标题和页码，按奇偶页决定它们在弹性空白 `h(1fr)` 两侧的左右顺序：

```typ
#set page(header: context {
  let chapter = current-chapter()
  if chapter == none { return }
  let page-number = counter(page).display()
  if calc.odd(here().page()) { chapter.body + h(1fr) + page-number }
  else { page-number + h(1fr) + chapter.body }
})
```

== 3. 章首开篇与左缘悬挂节号

书籍的一级标题（章）往往要另起奇数页、留出上方空白并用粗线装饰，直接用 `show heading.where(level: 1)` 定制即可：

```typ
#show heading.where(level: 1): it => {
  pagebreak(to: "odd", weak: true)
  v(1.2cm)
  text(size: 10pt, fill: rgb("#1e3a8a"))[第 #counter(heading).display("1") 章]
  v(0.3em)
  text(size: 20pt, weight: "bold", it.body)
  line(length: 100%, stroke: 1.2pt + rgb("#1e3a8a"))
}
```

至于节号（如 `1.1`、`1.12`），`frugal-typst` 的招牌做法是将其“悬挂”在左页边距中，让所有正文与标题文字的左边缘保持笔直。关键是用 `place(dx: -1.8cm, ...)` 把编号向左推出正文边界，并包进固定宽度的右对齐 `box`：

#code(al: top, ```typ
#let accent = rgb("#1e3a8a")

#let hanging-section(number, title) = {
  place(dx: -1.8cm, box(width: 1.4cm, align(right, text(weight: "bold", fill: accent, number))))
  strong(title)
}

#pad(left: 2cm)[
  #hanging-section("1.1", "增量求值与版面缓存")

  将节号放进宽度固定的右对齐 `box` 并向左平移，无论节号是 `1.1` 还是 `1.12`，右侧都与正文保持恒定间距，正文左边缘始终对齐。
]
```)

- 若希望每章拥有独立的顶部横幅插图，可像 `frugal-typst` 那样定义一个 `state("chapter-image", none)`，在 `show heading.where(level: 1)` 中读取并用 `place(move(dx: -margin, dy: -margin, ...))` 铺满页顶。
- 若希望同一份分章源码同时导出为 PDF 与在线网页书，可参考《书籍模板》专题中基于 `shiroa`（Typst 静态网页书构建工具）的双形态方案。
