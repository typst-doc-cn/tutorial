#import "mod.typ": *

#show: book.page.with(title: [状态机])

绘制有限状态自动机（DFA / NFA）或协议状态迁移图时，需要表示初始状态入口箭头、双圈接受态、自环和弯曲转移边。下面展示用基于 CeTZ 的节点连线绘图包 `@preview/fletcher:0.6.0` 绘制状态机的标准写法。

== 有限状态自动机（DFA）

在 `fletcher` 中：
- 节点统一设为 `node-shape: "circle"`；
- 初始状态用一个隐形起点（坐标 `(x, y)`）连一条 `"->"` 边指向初态；
- 接受态通过 `extrude: (-2.5, 0)` 绘制双层同心圆；
- 自环在 `fletcher:0.6.0` 中可直接写单顶点 `edge(<q>, "->", loop: 90deg)`（`loop` 指定自环朝向角度，可选 `size` 调整半径）。

下面绘制识别“包含奇数个 `1` 的二进制串”的双状态 DFA：

#code(al: top, ```typ
#import "@preview/fletcher:0.6.0": diagram, node, edge

#align(center, diagram(
  node-stroke: 0.9pt,
  node-shape: "circle",
  spacing: 3.5em,
  node((0, 0), $q_0$, name: <q0>, fill: rgb("#f0f7ff")),
  node((1, 0), $q_1$, name: <q1>, extrude: (-2.5, 0), fill: rgb("#eefaf0")),
  edge((-0.9, 0), <q0>, "->"),
  edge(<q0>, "->", loop: 90deg, label: `0`),
  edge(<q1>, "->", loop: 90deg, label: `0`),
  edge(<q0>, <q1>, "->", bend: 25deg, label: `1`),
  edge(<q1>, <q0>, "->", bend: 25deg, label: `1`),
))
```)

== 业务 / 协议状态迁移图

实际工程中的状态机（例如任务或订单状态流转）通常节点文字较长，改用圆角矩形并搭配虚线异常转移会更清晰：

#code(al: top, ```typ
#import "@preview/fletcher:0.6.0": diagram, node, edge

#align(center, diagram(
  node-stroke: 0.8pt,
  node-corner-radius: 5pt,
  spacing: (2.6em, 1.8em),
  node((0, 0), [Pending], name: <idle>),
  node((1, 0), [Running], name: <run>),
  node((2, 0), [Done], name: <done>, extrude: (-2, 0)),
  node((1, 1), [Failed], name: <fail>),
  edge((-0.8, 0), <idle>, "->"),
  edge(<idle>, <run>, "->", label: [start]),
  edge(<run>, <done>, "->", label: [ok]),
  edge(<run>, <fail>, "->", label: [err]),
  edge(<fail>, <run>, "->", bend: -35deg, stroke: (dash: "dashed"), label: [retry]),
))
```)

如果偏好用纯转移表字典（如 `(q0: (q1: "1", q0: "0"), ...)`）声明式生成自动机，也可以参考专门的自动机绘图包 `@preview/finite:0.5.1`。
