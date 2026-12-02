#import "mod.typ": *

#show: book.page.with(title: [自定义代码高亮规则])

Typst 内置的语法高亮基于 `syntect`（Rust 实现的 Sublime 语法高亮引擎），覆盖了绝大多数常见语言。如果要高亮领域专用语言（DSL）、自定义日志格式或尚未内置的新语言，可以通过 `#set raw(syntaxes: ...)` 传入 Sublime Text 的 `.sublime-syntax` 文件。

完整的语法规范与现成范例可查阅以下官方站点：

- 语法定义规范：#link("https://www.sublimetext.com/docs/syntax.html")[Sublime Text Syntax Definitions]
- 作用域（`scope`）命名参考：#link("https://www.sublimetext.com/docs/scope_naming.html")[Sublime Text Scope Naming]
- 官方开源默认语法库（可直接下载复用）：#link("https://github.com/sublimehq/Packages")[sublimehq/Packages]

== 加载自定义 `.sublime-syntax`

`raw` 元素的 `syntaxes` 参数接受文件路径、`bytes` 或它们的数组。先准备一份最小自定义日志语法（如 `mylog.sublime-syntax`）：

```yaml
%YAML 1.2
---
name: MyLog
file_extensions: [mylog]
scope: source.mylog
contexts:
  main:
    - match: '\b(ERROR|FATAL)\b'
      scope: invalid.illegal
    - match: '\b(WARN|INFO)\b'
      scope: keyword.control
    - match: '"[^"]*"'
      scope: string.quoted.double
```

#let mylog-syntax = bytes(```yaml
%YAML 1.2
---
name: MyLog
file_extensions: [mylog]
scope: source.mylog
contexts:
  main:
    - match: '\b(ERROR|FATAL)\b'
      scope: invalid.illegal
    - match: '\b(WARN|INFO)\b'
      scope: keyword.control
    - match: '"[^"]*"'
      scope: string.quoted.double
```.text)

将上述内容存为文件（或用 `bytes(...)` 读入变量 `mylog-syntax`）并传给 `#set raw(syntaxes: ...)`，后续 `mylog` 代码块即可按规则高亮：

#code(
  al: top,
  ````typ
  #set raw(syntaxes: mylog-syntax)

  ```mylog
  INFO  server started on "0.0.0.0:8080"
  WARN  cache miss for "index.html"
  ERROR failed to open "missing.typ"
  ```
  ````,
  scope: (mylog-syntax: mylog-syntax),
)

实际项目中，通常把语法定义保存为独立文件（如 `syntaxes/mylog.sublime-syntax`），再按路径加载：

```typ
#set raw(syntaxes: (
  "/syntaxes/mylog.sublime-syntax",
  "/syntaxes/custom-dsl.sublime-syntax",
))
```

== `.sublime-syntax` 核心字段

一份最小可用的 `.sublime-syntax` 只需四个顶层字段：

- `name`：语法显示名，也可作为代码块的语言标识。
- `file_extensions`：扩展名列表，Typst 会将代码块反引号后的语言标签与该列表及 `name` 匹配（大小写不敏感）。
- `scope`：顶层作用域名称（如 `source.mylog`）。
- `contexts`：状态机规则表，入口固定为 `main`。每条规则用 Oniguruma 正则 `match` 匹配文本，并赋予标准作用域名（如 `keyword.control`、`string.quoted`、`comment.line`、`entity.name.function`），最终由代码主题决定颜色。

若语法包含多行注释或嵌套字符串，可用 `push` / `pop` 在不同 `context` 间切换：

```yaml
contexts:
  main:
    - match: '/\*'
      push: block-comment
  block-comment:
    - meta_scope: comment.block
    - match: '\*/'
      pop: true
```

== 方便的编辑器配置

手写 `.sublime-syntax` 时如果只有纯文本高亮很容易写错缩进或字段名，推荐按常用编辑器做一下简单配置：

+ *VS Code（推荐，可与 Tinymist 同屏实时预览）*：
  安装 Red Hat 的 `YAML` 扩展（`redhat.vscode-yaml`），在工作区 `.vscode/settings.json` 中把 `*.sublime-syntax` 关联为 YAML：
  ```json
  {
    "files.associations": {
      "*.sublime-syntax": "yaml"
    }
  }
  ```
  该扩展内置接入了 SchemaStore（已收录 #link("https://www.schemastore.org/sublime-syntax.json")[`sublime-syntax.json`]），保存后即可自动获得字段补全、语法校验与悬停文档；配合 Tinymist 预览或 `typst watch`，一边改语法文件、一边就能在 `.typ` 文档里实时看高亮效果。
+ *Sublime Text（原生调试体验最佳）*：
  通过 Package Control 安装 `PackageDev` 插件，即可用命令面板的 `PackageDev: New Syntax Definition` 生成标准 `%YAML 1.2` 模板并获得 `match` / `scope` / `push` / `pop` 补全；调试规则时，在示例文件里按 `Ctrl+Alt+Shift+P`（macOS 为 `Ctrl+Shift+P`）还能直接查看光标所在词元的完整 `scope` 栈。

== 常见排查

+ *高亮完全未生效*：优先检查代码块标签是否与 `file_extensions` 一致，以及首行 `%YAML 1.2` 与 `---` 分隔符是否完整。
+ *颜色没有变化*：对照官方 #link("https://www.sublimetext.com/docs/scope_naming.html")[Scope Naming] 确认 `scope` 属于标准作用域前缀（如 `keyword`、`string`、`comment`、`constant.numeric`），以便代码主题匹配。
