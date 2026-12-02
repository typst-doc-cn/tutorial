#import "mod.typ": *

#show: book.page.with(title: [读取外部文件和文本处理])

Typst 内置了纯文本读取和多种结构化数据解析函数，可以直接在编译期把外部数据转换成表格、图表或文档内容，无需额外的预处理脚本。

== 读取纯文本与结构化数据

Typst 提供了以下读取函数，全部既接受文件路径字符串，也接受内存中的 `bytes`（在 Typst 0.13+ 中，统一传 `bytes` 即可直接解析字符串内容）：

- `read(path, encoding: "utf8" | none)`：读取纯文本或原始字节流（`encoding: none`）。
- `csv(source, delimiter: ",", row-type: array | dictionary)`：解析 CSV 表格。
- `json(source)` / `toml(source)` / `yaml(source)`：解析配置与嵌套结构化数据。
- `xml(source)`：解析 XML 为节点树字典。

下面演示解析 JSON 数据并直接排版：

#code(````typ
#let data = json(bytes(```json
{
  "project": "typst-tutorial-cn",
  "version": "0.15.1",
  "topics": ["字体", "表格", "定理"]
}
```.text))

项目：*#data.project*（v#data.version）\
包含专题：#data.topics.join("、")
````)

== 用 CSV 自动生成表格

将实验数据或成绩单存为 `.csv`，在文档中用 `csv()` 读取并拆分表头与数据行，修改数据后重新编译即可同步更新表格；若首行是字段名，也可传 `row-type: dictionary` 按列名访问：

#code(```typ
#let raw-csv = bytes("语言,类型系统,编译速度\nTypst,动态,毫秒级\nLaTeX,宏展开,秒级\nRust,静态,较慢")
#let rows = csv(raw-csv, row-type: dictionary)

#table(
  columns: (auto, auto, auto),
  stroke: none,
  table.hline(),
  table.header([*语言*], [*类型系统*], [*编译速度*]),
  table.hline(stroke: 0.5pt),
  ..rows.map(row => (row.语言, row.类型系统, row.编译速度)).flatten(),
  table.hline(),
)
```)

== 文本清洗与正则处理

对于非标准格式的外部文本，可以按“按行切分 → 过滤空行与 `#` 注释 → 正则提取字段”三步清洗数据：

#code(al: top, ```typ
#let log = "alice: 95\n# skip\nbob: 88\ncharlie: 92"
#let lines = log.split("\n").filter(line => not line.starts-with("#"))
#let records = lines.map(line => {
  let matched = line.match(regex("^(\\w+):\\s*(\\d+)$"))
  (name: matched.captures.at(0), score: int(matched.captures.at(1)))
})

平均分：#(records.map(item => item.score).sum() / records.len()) 分
#for item in records [ - #item.name：#item.score 分 ]
```)

== 路径规则与安全边界

+ *相对路径与根路径*：不以 `/` 开头的路径相对于*当前 `.typ` 文件所在目录*解析；以 `/` 开头的路径相对于项目根目录（`--root`）解析。
+ *沙箱限制*：Typst 编译器不允许读取 `--root` 目录之外的文件，也不允许执行网络请求或写入外部文件，以保证编译的纯函数特性与可复现性。
+ *二进制文件*：图片或 WASM 插件的原始字节需通过 `read("file.bin", encoding: none)` 读取，返回 `bytes` 类型。
