#import "mod.typ": *
#import "../mod.typ": pro-tip

#show: book.page.with(title: [编写一篇数学文档])

写数学作业、讲义或论文时，不需要从零手写几十行计数器与排版脚本。Typst 社区已经有分工明确的成熟包，几行导入就能把*记号宏、公式按需编号、定理卡片与按章编号*组装成赏心悦目的数学文档（基础公式语法见#(refs.writing-math)[《数学排版》]）。

== 1. 用 `@preview/physica` 替代手写常用算符

微分、偏导、梯度、向量粗体等高频记号，无需逐个手写 `#let` 宏——直接导入 `@preview/physica:0.9.8` 即可获得标准、紧凑的数学排版，再按需补充一两个个人习惯简写（如数集 `RR`）：

#code(al: top, ```typ
#import "@preview/physica:0.9.8": dd, pdv, grad, vb
#let RR = $bb(R)$

设标量场 $f: RR^3 -> RR$，其梯度与偏导满足
$ integral_Omega grad f dot.c dd(vb(r)) = integral_Omega (pdv(f, x) dd(x) + pdv(f, y) dd(y) + pdv(f, z) dd(z)). $
```)

- `vb(r)` 输出直立粗体向量，`dd(x)` 自动处理微分符号前的微间距，`pdv(f, x)` 排版偏导分式。
- 如果习惯把 `+-`、`|=` 等按键序列自动替换为数学符号，还可搭配 `@preview/quick-maths:0.2.1`。

== 2. 用 `@preview/equate` 搞定公式按需编号与多行子编号

学术写作常要求“只给被引用的公式编号，且多行推导支持 `(1.1)`、`(1.2)` 逐行引用”。与其手写脆弱的 `show math.equation` 计数器回退逻辑，不如用 `@preview/equate:0.3.3` 三行搞定：

#code(al: top, ```typ
#import "@preview/equate:0.3.3": equate
#show: equate.with(number-mode: "label", sub-numbering: true)
#set math.equation(numbering: "(1.1)")

不带标签的推导过程自动隐藏编号：
$ sum_(k=1)^n k = (n(n+1)) / 2 $

带行标签的方程组自动获得子编号并支持精准引用：
$
  nabla dot.c bold(E) &= rho / epsilon_0 #<eq-gauss> \
  nabla times bold(E) &= -partial bold(B) / (partial t) #<eq-faraday>
$
由 @eq-gauss 与 @eq-faraday 可直接推导出电磁波方程。
```)

- `number-mode: "label"` 让未贴标签的行自动不编号；
- `sub-numbering: true` 配合 `numbering: "(1.1)"` 为多行方程分配子编号，在行末用 `#<标签>` 标记即可用 `@标签` 引用。

== 3. 用 `@preview/theorion` 呈现美观的定理与证明

定理、引理、定义与证明环境同样无需自己拼装样式框。`@preview/theorion:0.6.0` 内置中文支持和多套开箱即用的视觉主题（`cosmos.simple` / `fancy` / `rainbow` / `clouds`），三行配置就能得到清晰的卡片排版：

#code(al: top, ```typ
#import "@preview/theorion:0.6.0": *
#import cosmos.fancy: *
#show: show-theorion

#theorem(title: "柯西-施瓦茨不等式")[
  对任意 $x, y in bb(R)^n$，内积满足 $|chevron.l x, y chevron.r|^2 <= norm(x)^2 norm(y)^2$。
] <thm-cs>

#proof[
  对任意 $t in bb(R)$ 有 $norm(x - t y)^2 >= 0$，展开为关于 $t$ 的二次式并取判别式非正，即得 @thm-cs。
]
```)

- `set-inherited-levels(1)` 可让定理编号跟随一级标题变成 `1.1`、`1.2`（更多定理包对比见《定理环境》专题）。

#pro-tip[
  常见组合清单：
  - *按章编号图表与公式*：搭配 `@preview/i-figured:0.2.4`（两行 `show` 规则即可统一按章重置编号）；
  - *复用旧 LaTeX 公式*：导入 `@preview/mitex:0.2.7` 直接渲染现成 LaTeX 片段；
  - *长篇数学讲义*：把上述几行 `#import` 与 `#show` 放进公共 `preamble.typ`，正文只写公式与证明，保持源码清爽。
]
