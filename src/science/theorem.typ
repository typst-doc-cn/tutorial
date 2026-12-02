#import "mod.typ": *
#import "../mod.typ": pro-tip

#show: book.page.with(title: [定理环境])

数学文档和论文通常需要定理、引理、定义、推论与证明等带编号且支持 `@label` 交叉引用的环境。现代 Typst 生态已经有非常成熟且美观的定理包，无需手写冗长的样式定义。

== 推荐方案一：`@preview/theorion`（开箱即美观 + 原生中文）

`@preview/theorion:0.6.0` 内置多语言（在 `lang: "zh"` 下自动显示“定理 / 引理 / 证明”）与 4 套高颜值主题（`cosmos.simple`、`fancy`、`rainbow`、`clouds`），三行导入即可获得带标题条与配色卡片的定理环境：

#code(al: top, ```typ
#import "@preview/theorion:0.6.0": *
#import cosmos.fancy: *
#show: show-theorion

#theorem(title: "无穷多素数")[
  素数的个数是无穷多的。
] <thm-prime>

#proof[
  假设仅有有限个素数 $p_1, dots, p_k$，令 $N = p_1 dots.c p_k + 1$，则 $N$ 的任意素因子均不在原集合中，矛盾。
]

#lemma[由 @thm-prime 可知，对任意正整数 $M$，总存在大于 $M$ 的素数。]
```)

- 调用 `#set-inherited-levels(1)` 即可让编号自动跟随一级章节变成 `1.1`、`1.2`；
- 还支持 `#theorion-restate(...)` 在引言或附录中复述已有定理，并原生兼容 `touying` 幻灯片动画。

== 推荐方案二：`@preview/ctheorems`（经典 AMS 论文风）

如果偏好纯学术论文的经典 `amsthm` 风格，或需要把证明延迟到附录集中展示，可使用 `@preview/ctheorems:2.0.0` 并直接导入内置的 `thm-themes.ams` 预设：

#code(al: top, ```typ
#import "@preview/ctheorems:2.0.0": *
#import thm-themes.ams: *
#show: thm-rules.with(qed-symbol: $square$)

#theorem[Markov][
  Let $X >= 0$. For all $a > 0$, $PP(X > a) <= EE[X] / a$.
] <thm-markov>

#proof([of @thm-markov])[
  Note that $a bold(1)_{X > a} <= X$. Taking expectations on both sides completes the proof.
]
```)

- 在 `ctheorems:2.0.0` 中，给 `#proof([of @thm], defer: true)[...]` 加上 `defer: true`，就能在文末调用 `#thm-restate()` 集中排版所有延迟证明；中文场景可用 `thm.with(supplement: "定理", ...)` 定制前缀。

== 理解原理：原生 `figure` 零依赖写法

如果不愿引入任何外部包，只需新建一个自定义 `kind: "theorem"` 的 `figure`，就能直接复用 Typst 原生计数器与 `@label` 引用机制（通过 `counter(figure.where(kind: "theorem"))` 读取当前定理序号）：

#code(al: top, ```typ
#let theorem-box(title: none, body) = figure(
  kind: "theorem",
  supplement: [定理],
  outlined: false,
  block(
    width: 100%,
    fill: rgb("#f4f8ff"),
    stroke: (left: 2.5pt + rgb("#2b6cb0")),
    inset: 8pt,
    align(left)[
      #context [*定理 #counter(figure.where(kind: "theorem")).display("1")*]
      #if title != none [（#title）] [。 ] #body
    ],
  ),
)

#theorem-box(title: [勾股定理])[直角三角形三边满足 $a^2 + b^2 = c^2$。] <thm-pythagoras>
由 @thm-pythagoras 立即可得单位圆方程。
```)

#pro-tip[
  选型建议：写中文讲义/笔记优先用 `@preview/theorion:0.6.0`（主题美观、免配中文）；写英文数学论文且需要延迟证明/AMS 风格时选 `@preview/ctheorems:2.0.0`（注意 2.0 将旧版 `thmrules` 改名为 `thm-rules`）。
]
