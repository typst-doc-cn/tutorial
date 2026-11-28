#import "mod.typ": *

#show: book.page.with(title: [电路图])

绘制电路原理图推荐使用社区包 `@preview/zap:0.6.0`，它基于 CeTZ，遵循 IEC 与 IEEE/ANSI 常用元件符号标准，支持无源元件、电源、半导体、逻辑门、运放与自动连线。

== RC 低通滤波电路

在 `zap.circuit({ import zap: *; ... })` 中，每个元件通过 `(name, 起点, 终点)` 放置在坐标系上，支持绝对坐标 `(x, y)`、相对坐标 `(rel: (dx, dy))` 以及通过元件锚点（如 `"r1.out"`）首尾相连：

#code(```typ
#import "@preview/zap:0.6.0"

#align(center, zap.circuit({
  import zap: *

  vsource("v1", (0, 0), (0, 3), label: $V_"in"$)
  resistor("r1", (0, 3), (3, 3), label: $R$, i: $i$)
  capacitor("c1", (3, 3), (3, 0), label: $C$)
  wire((0, 0), (5, 0))
  wire((3, 3), (5, 3))
  node("out+", (5, 3), label: $V_"out"$)
  node("out-", (5, 0))
  ground("gnd", (1.5, 0))
}))
```)

== 切换符号标准与常用元件

`zap` 默认采用 IEC（欧洲矩形电阻）风格，也可以在单个元件上传入 `variant: "ieee"`（或在 `zap.circuit` 内部用 `zap.cetz.draw.set-style(zap: (variant: "ieee"))` 全局切换）为 IEEE/ANSI 锯齿形风格；常用导出元件包括：

- 无源元件：`resistor`、`capacitor`、`inductor`、`potentiometer`、`fuse`、`switch`
- 电源与接地：`vsource`、`isource`、`acvsource`、`battery`、`cell`、`vcc`、`ground`、`earth`
- 半导体与集成电路：`diode`、`led`、`zener`、`bjt`、`mosfet`、`opamp`、`mcu`
- 逻辑门与连线：`land`、`lor`、`lnot`、`lnand`、`lxor`、`wire`、`node`

#code(```typ
#import "@preview/zap:0.6.0"

#align(center, zap.circuit({
  import zap: *

  vsource("vs", (0, 0), (0, 2.5), label: $5"V"$)
  resistor("r", (0, 2.5), (3, 2.5), label: $330 Omega$, variant: "ieee")
  led("d1", (3, 2.5), (3, 0), label: [LED])
  wire((3, 0), (0, 0))
}))
```)
