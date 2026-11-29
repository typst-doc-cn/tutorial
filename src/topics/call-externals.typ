#import "mod.typ": *
#import "../mod.typ": pro-tip

#show: book.page.with(title: [在Typst内执行Js、Python、Typst等])

只要一门语言的解释器或编译器本身能编译为 `wasm32-unknown-unknown`（或经 `wasi-stub` 裁剪后的 WASM 模块），就可以封装为 Typst 插件，在文档编译期直接求值并将结果或矢量图嵌回文档。

== 执行原理与边界

- *原理*：将语言运行时（如 QuickJS、RustPython 或嵌入式 Typst 编译器）打包为 `.wasm` 插件；Typst 传入源码与参数 `bytes`（通常经 CBOR 或 JSON 编码），插件执行后返回结构化数据或 SVG 字节流。
- *沙箱边界*：WASM 插件内无法访问网络、本地进程或磁盘文件；所有需要的数据文件都必须由 Typst 先用 `read(..., encoding: none)` 读入再显式传入。

== 在 Typst 内执行 Typst（本仓 `embedded-typst`）

本教程仓库内置了嵌入式 Typst 插件（源码在 `crates/embedded-typst`，编译产物位于 `/assets/artifacts/embedded_typst.wasm`，封装在 `/typ/embedded-typst/lib.typ`）。它通过 `plugin.transition` 注入字体后隔离编译子文档，并把结果按分隔符切分为元数据头和逐页 SVG。

下面直接调用仓库内的 `svg-doc`，实时编译一份带独立页码的双页文档并排嵌入：

#code(````typ
#import "/typ/embedded-typst/lib.typ": svg-doc

#let doc = svg-doc(```
#set page(width: 140pt, height: 100pt, margin: 12pt)
#set text(size: 11pt)
= Page 1
Compiled by *embedded Typst* inside WASM.
#pagebreak()
= Page 2
Independent layout & page counter: #context counter(page).display().
```)

#grid(
  columns: (1fr, 1fr),
  column-gutter: 8pt,
  ..doc.pages.map(svg => rect(inset: 0pt, stroke: 0.6pt + luma(180), image(bytes(svg), width: 100%))),
)
````)

== 在 Typst 内执行 JavaScript（`@preview/jogs`）

社区包 `@preview/jogs:0.2.4` 内置 QuickJS 运行时，底层通过 `cbor` 在 Typst 与 JavaScript 类型间自动互转，提供 `eval-js`（直接求值）、`compile-js`（预编译为字节码）和 `call-js-function`（反复调用已编译函数）：

#code(````typ
#import "@preview/jogs:0.2.4": eval-js, compile-js, call-js-function

直接求值：`2 ** 10 = ` #eval-js("2 ** 10")

#let bytecode = compile-js(```js
function fib(n) {
  let a = 0, b = 1;
  for (let i = 0; i < n; i++) [a, b] = [b, a + b];
  return a;
}
```)

第 20 项斐波那契数：#call-js-function(bytecode, "fib", 20)
````)

== 在 Typst 内执行 Python（`@preview/pyrunner`）

社区包 `@preview/pyrunner:0.3.0` 基于 RustPython，提供 `py.compile` / `py.call`（预编译后多次传参调用）和 `py.block(code, globals: (...))`（直接执行代码块并返回最后一个表达式的值）：

````typ
#import "@preview/pyrunner:0.3.0" as py

#let compiled = py.compile(```python
def summarize(xs):
    return {"count": len(xs), "avg": sum(xs) / len(xs)}
```)

#let res = py.call(compiled, "summarize", (10, 20, 30, 40))
共 #res.count 项，均值 #res.avg

// 也可以用 py.block 直接传入局部变量字典求值
#py.block("f'{a + b = }'", globals: (a: 12, b: 30))
````

根据 `pyrunner` 官方文档，受限于 Typst 插件沙箱与 RustPython：
+ 文件与网络 IO 会直接抛出异常；
+ `datetime.now()` 恒返回 `1970-01-01`（确定性编译要求）；
+ 仅支持内置 Python 标准库，无法加载 NumPy 等 C 扩展模块。

#pro-tip[
  如果文档依赖 NumPy、SciPy、Matplotlib 或数据库查询，不要硬塞进 WASM 沙箱；更稳妥的工程工作流是用外部脚本生成 `.json` / `.csv` / `.svg` 产物，再在 Typst 中通过 `json()`、`csv()` 或 `image()` 读入（见《读取外部文件和文本处理》）。
]
