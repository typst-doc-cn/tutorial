#import "mod.typ": *

#show: book.page.with(title: [统计图])

在 Typst 中绘制函数曲线、散点图与柱状图，推荐使用社区包 `@preview/lilaq:0.6.0`（支持原生数学公式标注、图例、多系列配色，并可直接与 `csv()` / `json()` 数据源联动）。

== 折线图与函数曲线

导入 `@preview/lilaq:0.6.0`（习惯别名为 `lq`）后，在 `lq.diagram(...)` 中组合 `lq.plot(xs, ys)` 即可绘制折线图与函数曲线：

#code(al: top, ```typ
#import "@preview/lilaq:0.6.0" as lq

#let xs = lq.linspace(0, 2 * calc.pi, num: 80)

#align(center, lq.diagram(
  width: 9cm,
  height: 4.5cm,
  xlabel: $x$,
  ylabel: $y$,
  lq.plot(xs, xs.map(calc.sin), mark: none, label: $sin(x)$),
  lq.plot(xs, xs.map(calc.cos), mark: none, label: $cos(x)$),
))
```)

== 柱状图

使用 `lq.bar(xs, heights)` 绘制柱状图，并通过 `xaxis: (ticks: ...)` 自定义分类标签：

#code(al: top, ```typ
#import "@preview/lilaq:0.6.0" as lq

#let labels = ("Q1", "Q2", "Q3", "Q4")
#let values = (42, 58, 51, 74)

#align(center, lq.diagram(
  width: 8cm,
  height: 4.2cm,
  ylabel: [销量],
  xaxis: (
    ticks: labels.enumerate(),
    subticks: none,
  ),
  lq.bar(range(values.len()), values, width: 0.55),
))
```)

== 散点图与数据驱动

`lq.scatter(xs, ys)` 支持按数据点控制颜色与大小，常用于实验观测数据：

#code(al: top, ```typ
#import "@preview/lilaq:0.6.0" as lq

#let x = (1, 2, 3, 4, 5, 6)
#let y = (2.1, 3.9, 6.2, 7.8, 10.3, 11.9)

#align(center, lq.diagram(
  width: 8cm,
  height: 4cm,
  xlabel: [输入],
  ylabel: [观测值],
  lq.scatter(x, y, label: [样本]),
  lq.plot((1, 6), (2, 12), mark: none, stroke: (dash: "dashed"), label: [拟合线]),
))
```)

如果文档已经大量使用 Typst 社区矢量绘图库 CeTZ（`@preview/cetz`），也可以搭配 `@preview/cetz-plot:0.1.4`，在同一块 `cetz.canvas` 画布中混合绘制统计图与几何标注。
