#import "mod.typ": *
#import "../mod.typ": pro-tip

#show: book.page.with(title: [制作一个组件库])

日常写文档需要提示框、信息卡片时，直接用社区成熟的 `@preview/showybox:2.0.4` 或 `@preview/gentle-clues:1.3.3` 往往只需几行代码。只有当团队需要统一视觉规范或发布通用组件包时，才需要自己封装组件库。本专题先看 `showybox` 的成品美感，再拆解其源码里最核心的三个设计技巧。

== 先用现成库：`@preview/showybox`

`showybox`（`Pablo-Gonzalez-Calderon/showybox-package`）支持圆角、阴影、标题栏与多节分隔，几行即可做出出版级提示框：

#code(al: top, ```typ
#import "@preview/showybox:2.0.4": showybox

#showybox(
  frame: (border-color: rgb("#2563eb"), title-color: rgb("#2563eb"), body-color: rgb("#eff6ff"), radius: 5pt),
  shadow: (offset: 2pt, color: luma(215)),
  title: [组件设计的黄金原则],
)[
  零配置即可使用，局部样式通过字典按需覆写。
][
  传入第二个内容块时，自动插入分隔线划分小节。
]
```)

== 技巧一：字典局部覆盖与变长多节 `..body`

自己编写组件函数时，最容易踩的坑是把 20 个样式参数全平铺在函数签名里。`showybox` 的做法是：把同类样式收进 `frame: (:)` 字典，在入口一次性合并默认值，并把 `..body` 作为变长尾随参数支持多节内容：

#code(al: top, ```typ
#let note-box(title: none, frame: (:), ..body) = {
  // 字典相加：用户传入的字段会覆盖默认值，其余自动继承
  let f = (border: rgb("#2563eb"), bg: rgb("#eff6ff"), radius: 4pt) + frame
  block(width: 100%, radius: f.radius, stroke: 0.9pt + f.border, fill: f.bg, clip: true, {
    if title != none {
      block(width: 100%, fill: f.border, inset: (x: 10pt, y: 5pt), below: 0pt,
        text(fill: white, weight: "bold", title))
    }
    block(width: 100%, inset: (x: 10pt, y: 8pt),
      body.pos().join(line(length: 100%, stroke: (paint: f.border.lighten(45%), dash: "dashed"))))
  })
}

#note-box(title: [小贴士])[默认蓝色主题。][用 `body.pos().join(...)` 一行实现多节虚线分隔。]
#note-box(title: [注意], frame: (border: rgb("#dc2626"), bg: rgb("#fef2f2")))[只覆写两个颜色字段即可换肤。]
```)

- `defaults + frame` 利用 Typst 字典合并特性，省去几十行逐项判空代码；
- `body.pos().join(...)` 直接在任意多个内容块之间插入分隔线，既简短又清晰。

== 技巧二：用 `.with(...)` 派生预设主题

不需要为“警告框 / 提示框 / 成功框”复制粘贴三份实现，用纯函数柯里化 `.with(...)` 即可按语义派生子组件：

```typ
#let warn-box = note-box.with(
  frame: (border: rgb("#dc2626"), bg: rgb("#fef2f2")),
)
#warn-box(title: [危险操作])[删除后不可恢复。]
```

== 技巧三：`showybox` 源码的工程拆分

当组件复杂度上升（如 `showybox` 需要支持阴影、浮动骑跨标题框）时，可以参考它的模块化结构组织 Typst Universe 包（发布流程见#(refs.scripting-modules)[《模块化（多文件）》]）：

- *单一入口*：`showy.typ` 负责规范化参数字典 `props`（并刻意避开命名 `align` 参数以免遮蔽内置 `align` 函数），内部细节拆到 `lib/{func,id,pre-rendering,sections,shadows}.typ`。
- *预渲染测高*：对于需要骑跨在边框正中的浮动标题，`lib/pre-rendering.typ` 用全局计数器 `_showy-id` 分配 ID，通过 `context` + `layout(size => measure(...))` 提前量出标题高度并写入 `state`，再精准向上偏移。

#pro-tip[
  如果组件要同时兼顾网页深色模式与纸质打印，正文尽量继承当前 `text.fill`，不要写死纯黑文字，避免切换暗黑主题后文字不可见。
]
