#import "mod.typ": *

#show: book.page.with(title: [书籍模板])

编写技术书、课程讲义或文档手册时，常见有“印刷/PDF 电子书”和“静态网站 + PDF 双形态”两种发布需求。模板内部版式实现细节可参考《制作一个书籍模板》，本专题侧重选型与工程化组织。

== 两种典型书籍形态

+ *纯 PDF 印刷 / 电子书*：适合纸质出版、讲义与离线阅读，可直接使用 Typst Universe 的现成书籍模板（如 `typst init @preview/wonderous-book:0.1.2`），或按《制作一个书籍模板》自定义封面、奇偶页边距与动态页眉。
+ *在线网页书 + PDF 双形态（`shiroa`）*：本教程（`typst-doc-cn/tutorial`）即采用 `shiroa` 构建——同一份 `.typ` 章节源码既能用 `shiroa build` 导出带目录侧边栏、暗黑主题与矢量渲染的静态网站，也能用 `typst compile src/ebook.typ` 生成整本 PDF。

== 多文件书籍项目结构

中大型书籍建议按“入口配置 + 公共模板 + 分章正文 + 共享资产”拆分目录，每章既能独立编译预览，又能被主文件统一收编：

```text
my-book/
├── assets/          # 字体、图片与数据文件
├── typ/
│   └── templates/
│       └── page.typ # 公共页面模板（区分 web 与 pdf 目标）
└── src/
    ├── book.typ     # 书籍元数据与目录树（shiroa summary）
    ├── ebook.typ    # 整本 PDF 入口
    ├── mod.typ      # 共享术语表、交叉引用与代码演示宏
    └── chapters/
        ├── ch01.typ
        └── ch02.typ
```

== 同一份源码适配网页与 PDF

使用 `@preview/shiroa:0.4.0` 时，模板可通过 `is-web-target()`、`is-pdf-target()`、`is-html-target()` 和 `get-page-width()` 对不同输出载体做差异化排版（这也是本教程 `typ/templates/page.typ` 的实际写法——网页端放大字号与行距、PDF 端启用装订边距和双面页眉）：

```typ
#import "@preview/shiroa:0.4.0": is-web-target, is-pdf-target

#let web = is-web-target()
#set text(size: if web { 16pt } else { 10.5pt })
#set par(leading: if web { 0.8em } else { 0.65em })
#if is-pdf-target() [
  #set page(margin: (inside: 2.4cm, outside: 2cm))
]
```
