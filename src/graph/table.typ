#import "mod.typ": *
#import "../mod.typ": typst-func

#show: book.page.with(title: [制表])

Typst 原生 #typst-func("table") 已覆盖学术三线表、单元格合并、动态条件着色、跨页重复表头与外部数据驱动等绝大多数制表需求，一般无需额外宏包。

== 学术三线表

关闭默认网格线（`stroke: none`），再用 `table.hline()` 与 `table.header()` 即可做出标准三线表；当表格跨页时，`table.header` 会自动在下一页重复表头：

#code(```typ
#figure(
  caption: [常见编译器对比],
  table(
    columns: (auto, 1fr, auto),
    align: (left, left, right),
    stroke: none,
    table.hline(stroke: 1.2pt),
    table.header([*工具*], [*排版机制*], [*增量编译*]),
    table.hline(stroke: 0.6pt),
    [Typst], [增量求值与布局], [毫秒级],
    [XeLaTeX], [宏展开 + 多遍编译], [秒级],
    [Markdown], [HTML/CSS 渲染], [毫秒级],
    table.hline(stroke: 1.2pt),
  ),
)
```)

== 合并单元格与局部线条

用 `table.cell(colspan: ..., rowspan: ...)` 合并多列或多行，用 `table.hline(start: ..., end: ...)` 绘制分组下划线：

#code(```typ
#table(
  columns: 4,
  align: center + horizon,
  stroke: none,
  table.hline(stroke: 1.2pt),
  table.cell(rowspan: 2)[*模型*],
  table.cell(colspan: 2)[*准确率 (%)*],
  table.cell(rowspan: 2)[*延迟 (ms)*],
  table.hline(start: 1, end: 3, stroke: 0.5pt),
  [中文], [英文],
  table.hline(stroke: 0.6pt),
  [Model A], [91.2], [93.5], [12.4],
  [Model B], [94.8], [95.1], [18.9],
  table.hline(stroke: 1.2pt),
)
```)

== 函数式着色与数据驱动

`fill`、`align` 和 `stroke` 都接受 `(x, y) => ...` 函数参数，可以一行代码实现表头底色、斑马纹或按列对齐：

#code(```typ
#let rows = (
  ("Q1", "120", "+8%"),
  ("Q2", "145", "+21%"),
  ("Q3", "138", "-5%"),
  ("Q4", "172", "+25%"),
)

#table(
  columns: (1fr, 1fr, 1fr),
  inset: 6pt,
  stroke: (x: none, y: 0.5pt + luma(220)),
  align: (x, y) => if x == 0 { left } else { right },
  fill: (x, y) => if y == 0 { rgb("#eef4fb") } else if calc.odd(y) { luma(248) },
  table.header([*季度*], [*营收*], [*环比*]),
  ..rows.flatten(),
)
```)

当表格数据较多时，可将原始数据存为 `.csv`，用 `#let (header, ..rows) = csv("data.csv")` 直接展开填充（详见《读取外部文件和文本处理》）；若习惯用 Markdown 竖线语法快速写表，也可以使用社区包 `@preview/tablem:0.3.0`（支持 `tablem` 与三线表函数 `three-line-table`）。
