#import "mod.typ": *

#show: book.page.with(title: [拓扑图])

绘制有向无环图（DAG）、流程图、网络拓扑或代数交换图时，社区包 `@preview/fletcher:0.6.0`（基于 CeTZ 的节点连线绘图库）提供了简洁的网格坐标与箭头语法。

== 基本节点与有向边

在 `diagram(...)` 中，用 `node((x, y), [内容], name: <标签>)` 放置节点，用 `edge(<起点>, <终点>, "->")` 按标签连线；通过 `bend` 可画出弯曲回边：

#code(al: top, ```typ
#import "@preview/fletcher:0.6.0": diagram, node, edge

#align(center, diagram(
  node-stroke: 0.8pt,
  node-corner-radius: 4pt,
  spacing: 2.4em,
  node((0, 0), [Parse], name: <p>),
  node((1, 0), [Eval], name: <e>),
  node((2, 0), [Layout], name: <l>),
  edge(<p>, <e>, "->"),
  edge(<e>, <l>, "->"),
  edge(<l>, <e>, "->", bend: -40deg, stroke: (dash: "dashed"), label: [retry]),
))
```)

== 节点形状与网络拓扑

给 `node` 传入 `shape: "pill"`、`"cylinder"`、`"circle"` 或 `"diamond"` 即可切换节点外形，适合快速绘制依赖图或服务拓扑：

#code(al: top, ```typ
#import "@preview/fletcher:0.6.0": diagram, node, edge

#align(center, diagram(
  node-stroke: 0.8pt,
  spacing: (2.2em, 1.6em),
  node((0.5, 0), [Gateway], name: <gw>, shape: "pill"),
  node((0, 1), [API], name: <api>),
  node((1, 1), [Worker], name: <wk>),
  node((0.5, 2), [DB], name: <db>, shape: "cylinder"),
  edge(<gw>, <api>, "->"),
  edge(<gw>, <wk>, "->"),
  edge(<api>, <db>, "->"),
  edge(<wk>, <db>, "->", stroke: (dash: "dotted")),
))
```)

== 数学交换图

在 `fletcher:0.6.0` 中，通过 `edge.with(in-math: true)` 即可在 `$ ... $` 数学矩阵中直接穿插箭头，写范畴论与代数交换图尤为简洁：

#code(al: top, ```typ
#import "@preview/fletcher:0.6.0": diagram, edge
#let hom = edge.with(in-math: true)

#align(center, diagram(spacing: (3.2em, 2.4em), $
  G hom(f, ->) hom("d", pi, ->>) & op("im")(f) \
  G slash ker(f) hom("ur", tilde(f), "hook-->")
$))
```)
