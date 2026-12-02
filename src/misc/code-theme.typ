#import "mod.typ": *

#show: book.page.with(title: [自定义代码主题])

美化代码块有两条路径：日常文档直接用 `@preview/zebraw` 或 `@preview/codly` 两行搞定行号、斑马纹和重点行高亮；需要定制配色方案时，再通过 `#set raw(theme: ...)` 切换或编写 TextMate `.tmTheme` 文件。

== 用 `@preview/zebraw` 快速美化代码块

`@preview/zebraw:0.6.3` 轻量且开箱即用，在文档开头加 `#show: zebraw` 即可为所有代码块加上行号与斑马纹；也可以单独调用 `#zebraw(highlight-lines: ...)` 高亮关键行并附加说明：

#code(al: top, ````typ
#import "@preview/zebraw:0.6.3": zebraw

#zebraw(
  highlight-lines: (
    (2, [Base case]),
  ),
  ```rs
  fn fib(n: u64) -> u64 {
      if n <= 1 { return n; }
      fib(n - 1) + fib(n - 2)
  }
  ```,
)
````)

如果需要更丰富的语言图标徽章与跨页标题栏，也可以选用 `@preview/codly:2.0.0`（配合 `@preview/codly-languages:0.1.8`）。

== 用 `show raw.line` 零依赖添加行号

如果不想引入外部包，Typst 会把代码块拆成逐行的 `raw.line` 元素——每一行自带 `it.number`（从 `1` 开始的行号）和 `it.body`（保留语法高亮的该行内容）。直接写一条 `show raw.line` 规则即可，无需重写外层容器或手写 `grid`：

#code(al: top, ````typ
#show raw.line: it => {
  box(width: 1.5em, align(right, text(fill: luma(145), str(it.number))))
  h(0.8em)
  it.body
}

```py
def greet(name: str) -> str:
    return f"Hello, {name}!"
```
````)

- `box(width: 1.5em, align(right, ...))` 给行号留出固定宽度并右对齐，防止两位数与一位数行号错位；`h(0.8em)` 控制行号与代码正文之间的间距。

== 切换内置或外部 `.tmTheme` 配色主题

Typst 底层的高亮引擎 `syntect` 使用 TextMate 的 `.tmTheme` 格式。通过 `#set raw(theme: ...)` 可以传入 `.tmTheme` 文件路径或 `bytes`，传 `none` 可关闭高亮（适合黑白打印），传 `auto` 恢复默认主题。

需要注意的是，*`raw(theme: ...)` 只根据主题给词元着色，不会自动铺设代码块背景色*。切换深色主题时（例如本教程随附的 Tokyo Night 主题 `/assets/files/tokyo-night.tmTheme`），必须同时把代码块容器的背景色改为深色、默认前景色改为浅色：

#code(al: top, ````typ
#set raw(theme: "/assets/files/tokyo-night.tmTheme")
#show raw.where(block: true): it => block(
  width: 100%, fill: rgb("#1a1b26"), inset: 8pt, radius: 4pt,
  {
    set text(fill: rgb("#c0caf5"))
    it.lines.map(line => line.body).join(linebreak())
  },
)

```rs
fn fib(n: u64) -> u64 {
    match n { 0 | 1 => n, _ => fib(n - 1) + fib(n - 2) }
}
```
````)

== 读懂与编写 `.tmTheme` 文件

`.tmTheme` 本质上是 Apple XML Property List（`.plist`）文件，顶层 `<dict>` 只需关注 `name` 与 `settings` 两个键。其中 `settings` 数组由两类 `<dict>` 组成：

+ *全局默认项（数组首项，不含 `scope` 键）*：在 `settings` 中定义 `background`、`foreground` 等整体配色。Typst 渲染 `raw` 时不会自动读取其中的 `background`，但如果你希望像本教程模板（`typ/templates/page.typ`）那样自动适配任意 `.tmTheme`，可以直接用 Typst 内置的 `xml("my.tmTheme")` 读取第一项里的 `background` 与 `foreground` 颜色值，再填给代码块容器。
+ *词元着色规则（带 `scope` 键）*：把标准 TextMate 作用域（详见上一节的 #link("https://www.sublimetext.com/docs/scope_naming.html")[Sublime Text Scope Naming]，多项可用逗号分隔）映射到 `foreground`（十六进制颜色）和可选的 `fontStyle`（`bold`、`italic`、`underline`）。

下面是一份最小 `.tmTheme` 文件（定义了默认前景色、紫色粗体关键字与绿色字符串）：

```xml
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
  <key>name</key><string>MiniTheme</string>
  <key>settings</key><array>
    <dict><key>settings</key><dict>
      <key>foreground</key><string>#1f2937</string>
    </dict></dict>
    <dict>
      <key>scope</key><string>keyword, storage.type</string>
      <key>settings</key><dict>
        <key>foreground</key><string>#7c3aed</string>
        <key>fontStyle</key><string>bold</string>
      </dict>
    </dict>
    <dict>
      <key>scope</key><string>string</string>
      <key>settings</key><dict>
        <key>foreground</key><string>#15803d</string>
      </dict>
    </dict>
  </array>
</dict></plist>
```

#let mini-theme = bytes(```xml
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
  <key>name</key><string>MiniTheme</string>
  <key>settings</key><array>
    <dict><key>settings</key><dict>
      <key>foreground</key><string>#1f2937</string>
    </dict></dict>
    <dict>
      <key>scope</key><string>keyword, storage.type</string>
      <key>settings</key><dict>
        <key>foreground</key><string>#7c3aed</string>
        <key>fontStyle</key><string>bold</string>
      </dict>
    </dict>
    <dict>
      <key>scope</key><string>string</string>
      <key>settings</key><dict>
        <key>foreground</key><string>#15803d</string>
      </dict>
    </dict>
  </array>
</dict></plist>
```.text)

将其存为文件（或经 `bytes(...)` 存入 `mini-theme`）并传给 `raw(theme: ...)`，即可看到自定义规则生效：

#code(
  al: top,
  ````typ
  #set raw(theme: mini-theme)

  ```rs
  fn greet() -> &'static str {
      "Hello, Typst!"
  }
  ```
  ````,
  scope: (mini-theme: mini-theme),
)

- 如果不想手写 XML，可以从 #link("https://github.com/sharkdp/bat/tree/master/assets/themes")[bat 主题库] 或 Sublime Text 配色包直接获取现成的 `.tmTheme` 文件，放入项目目录后按路径引用即可（注意 VS Code 的 `.json` 主题不能直接传给 `raw(theme: ...)`，需先转为 `.tmTheme`）。
