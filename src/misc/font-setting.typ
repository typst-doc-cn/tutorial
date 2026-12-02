#import "mod.typ": *
#import "../mod.typ": pro-tip, refs, typst-func

#show: book.page.with(title: [字体设置])

本专题总结 Typst 中字体回退链、按字符集分流、代码与数学字体以及外部字体加载的实用做法；中文排版相关的细节可配合#(refs.writing-chinese)[《中文排版》]阅读。

== 字体回退链与按字符集分流

#typst-func("text") 的 `font` 参数接受单个字体名或字体列表。渲染每个字形时，Typst 会按列表顺序依次查找，找不到则向后回退。

中西混排时，推荐给西文字体加上 `covers: "latin-in-cjk"`，避免中文引号、破折号、省略号等共用标点落到西文字体里：

#code(```typ
#set text(
  font: (
    (name: "New Computer Modern", covers: "latin-in-cjk"),
    "Source Han Serif SC",
  ),
  lang: "zh",
  region: "cn",
)
Typst 0.15 支持按 `covers` 分流字符：“中文标点”与 English 各自使用对应字体。
```)

`covers` 除 `"latin-in-cjk"` 外，还可以传入正则表达式，对指定字符范围单独指定字体（例如仅让数字走等宽字体）：

#code(```typ
#set text(
  font: (
    (name: "DejaVu Sans Mono", covers: regex("[0-9]")),
    "Source Han Serif SC",
  ),
)
订单编号 20261128，共 42 件。
```)

== 切换字族、字重与 OpenType 特性

通过 `font`、`weight`、`style` 可以组合不同字族和字重。下面以开源常见的思源宋体（`Source Han Serif SC`）、思源黑体（`Noto Sans CJK SC`）和 Fandol 系列中文字体为例：

#code(```typ
#text(font: "Source Han Serif SC")[思源宋体（常规）] /
#text(font: "Source Han Serif SC", weight: "bold")[思源宋体（粗体）] \
#text(font: "Noto Sans CJK SC")[思源黑体] /
#text(font: "FandolKai")[Fandol 楷体] /
#text(font: "FandolHei")[Fandol 黑体]
```)

若字体本身提供 OpenType 特性（如等宽数字 `tnum`、连字 `liga`、小型大写字母 `smcp`），可通过 `features` 开关控制：

#code(```typ
#set text(font: "Libertinus Serif")
普通数字：111111 / 888888 \
#text(features: ("tnum": 1))[等宽数字：111111 / 888888] \
#text(features: ("smcp": 1))[Small Caps Typography]
```)

#pro-tip[
  许多中文字体（例如宋体、楷体、仿宋）没有独立的粗体或斜体字重，直接写 `*粗体*` 或 `_斜体_` 不会生效。此时可改用有粗体变体的字体，或在文档开头通过 `#import "@preview/cuti:0.4.0": show-cn-fakebold` 与 `#show: show-cn-fakebold` 启用伪粗体（0.4.0 亦支持伪斜体与描边粗细调节，详见#(refs.writing-chinese)[《中文排版》]）。
]

== 代码字体与数学字体

正文、代码块和数学公式通常需要分别配置字体，互不干扰：

#code(```typ
#show raw: set text(font: (
  (name: "DejaVu Sans Mono", covers: "latin-in-cjk"),
  "Noto Sans CJK SC",
))
#show math.equation: set text(font: "New Computer Modern Math")

行内代码 `let x = 1 // 注释` 与公式 $integral_0^infinity e^(-x^2) dif x = sqrt(pi) / 2$。
```)

== 查看与加载外部字体

Typst 默认会扫描系统字体和内置字体；如果要保证在不同机器或 CI 上排版结果完全一致，应显式携带字体文件：

+ *查看当前可用字体名与变体*：
  ```bash
  typst fonts
  typst fonts --variants
  ```
+ *命令行加载自定义字体目录*（可多次指定，或使用环境变量 `TYPST_FONT_PATHS`）：
  ```bash
  typst compile --font-path ./assets/fonts main.typ
  ```
+ *排查环境字体差异*：附加 `--ignore-system-fonts` 可屏蔽系统字体，仅使用指定目录与编译器内置字体：
  ```bash
  typst compile --ignore-system-fonts --font-path ./assets/fonts main.typ
  ```
+ *VS Code（Tinymist）*：在设置中配置 `tinymist.fontPaths`，或通过命令面板打开字体视图查看已识别的字体族名。
+ *Typst Web App*：将 `.ttf` / `.otf` 字体文件上传到项目根目录或 `fonts/` 子目录即可自动识别。
