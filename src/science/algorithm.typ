#import "mod.typ": *

#show: book.page.with(title: [伪算法])

学术论文与计算机讲义常以“三线表 + 带行号缩进代码块”的形式排版伪代码。Typst 既可以用社区包 `@preview/lovelace:0.3.1` 一键生成，也可以用原生 `grid` / `table` 按需定制。

== 使用 `@preview/lovelace`

`@preview/lovelace:0.3.1` 提供 `pseudocode-list` 函数，直接用 Typst 的有序列表（`+`）书写带行号的伪代码，层级缩进即代码块嵌套，支持 `booktabs: true` 三线表样式与标题栏：

#code(```typ
#import "@preview/lovelace:0.3.1": *

#pseudocode-list(
  booktabs: true,
  title: smallcaps[二分查找 BinarySearch],
)[
  + *输入：* 有序数组 $A[0..n-1]$，目标值 $x$
  + *输出：* $x$ 的下标，不存在则返回 $-1$
  + $l <- 0, quad r <- n - 1$
  + *while* $l <= r$ *do*
    + $m <- floor((l + r) / 2)$
    + *if* $A[m] = x$ *then*
      + *return* $m$
    + *else if* $A[m] < x$ *then*
      + $l <- m + 1$
    + *else*
      + $r <- m - 1$
    + *end*
  + *end*
  + *return* $-1$
]
```)

== 隐藏行号、缩进参考线与行引用

在 `pseudocode-list` 中：
- 使用无序列表 `-`（或 `no-number[...]`）可让输入/输出说明不占行号；
- 设置 `stroke: 0.6pt + luma(190)` 可绘制缩进参考竖线，`hooks: .4em` 在块尾加折钩；
- 用 `line-label(<label>)` 标记某一行后，可在正文用 `@label` 引用行号。

#code(```typ
#import "@preview/lovelace:0.3.1": *

#pseudocode-list(
  booktabs: true,
  stroke: 0.6pt + luma(190),
  hooks: .4em,
)[
  - *输入：* 非负整数 $n$
  + *if* $n <= 1$ *then* #line-label(<base-case>)
    + *return* $n$
  + *return* $"Fib"(n - 1) + "Fib"(n - 2)$
]

递归终止条件位于第 @base-case 行。
```)

== 配合 `figure` 编号与交叉引用

把 `pseudocode-list` 放进自定义 `kind: "algorithm"` 的 `figure` 中，即可自动编号并在正文用 `@alg-euclid` 引用：

#code(```typ
#import "@preview/lovelace:0.3.1": *

#figure(
  kind: "algorithm",
  supplement: [算法],
  caption: [欧几里得最大公约数],
  pseudocode-list(booktabs: true)[
    - *输入：* 正整数 $a, b$
    + *while* $b != 0$ *do*
      + $(a, b) <- (b, a mod b)$
    + *return* $a$
  ],
) <alg-euclid>

如 @alg-euclid 所示，时间复杂度为 $O(log min(a, b))$。
```)
