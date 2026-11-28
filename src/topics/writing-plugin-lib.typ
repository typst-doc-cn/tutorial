#import "mod.typ": *
#import "../mod.typ": pro-tip

#show: book.page.with(title: [制作一个外部插件])

当纯 Typst 脚本难以胜任重度计算（如代码解析、图形布局、密码学计算、二维码生成或嵌入其他语言解释器）时，可以用 Rust、C、Zig、Go、Haskell 或 MoonBit 等语言编译为 WebAssembly（`.wasm`），再通过 Typst 的 `plugin(...)` 函数在编译期调用。

== 插件运行模型与协议

Typst 的 WASM 插件运行在无网络、无文件系统、不允许任意外部导入的纯计算沙箱中，遵循极简的字节流协议：

+ 所有导出函数的参数与返回值类型固定为字节序列 `bytes`（在 Rust 中对应 `&[u8]` 与 `Vec<u8>`，或返回 `Result<Vec<u8>, String>` 将错误上报给 Typst 编译器）。
+ 复杂结构数据推荐在两端用 CBOR（Typst 内置 `cbor` / `cbor.encode`，比 JSON 更紧凑且原生支持二进制）或 UTF-8 JSON 编解码。
+ 导出函数必须是确定性纯函数，同一输入始终返回同一输出，以便 Typst 增量缓存编译结果。

== 用 Rust 与 `wasm-minimal-protocol` 编写插件

社区标准协议库为 `typst-community/wasm-minimal-protocol`（同时提供 Rust 过程宏 `wasm-minimal-protocol` 与 WASI 裁剪工具 `wasi-stub`）。新建一个 Rust `cdylib` crate：

```toml
# Cargo.toml
[package]
name = "my-typst-plugin"
version = "0.1.0"
edition = "2021"

[lib]
crate-type = ["cdylib"]

[dependencies]
wasm-minimal-protocol = "0.1"
```

在 `src/lib.rs` 中用 `initiate_protocol!()` 注册协议胶水，并用 `#[wasm_func]` 导出函数：

```rust
use wasm_minimal_protocol::*;

initiate_protocol!();

#[wasm_func]
pub fn word_stats(input: &[u8]) -> Result<Vec<u8>, String> {
    let text = std::str::from_utf8(input).map_err(|e| e.to_string())?;
    let words = text.split_whitespace().count();
    let chars = text.chars().count();
    Ok(format!(r#"{{"words":{words},"chars":{chars}}}"#).into_bytes())
}
```

编译为 `wasm32-unknown-unknown` 目标，并在 Typst 侧封装一层类型友好的包装函数隐藏 `bytes` 转换细节：

```bash
rustup target add wasm32-unknown-unknown
cargo build --release --target wasm32-unknown-unknown
```

```typ
#let _mod = plugin("my_typst_plugin.wasm")

#let word-stats(text) = json(_mod.word_stats(bytes(text)))

#let res = word-stats("Hello Typst WASM plugin")
词数：#res.words，字符数：#res.chars
```

== 处理 WASI 依赖：`wasi-stub`

Typst 运行时拒绝加载包含协议之外任何导入函数（例如 WASI 的 `fd_write`、`clock_time_get`）的 `.wasm` 模块。如果用 C（`emcc`）、Go、Haskell 或引入了带 WASI 依赖的 Rust crate 编译插件，可使用 `wasm-minimal-protocol` 仓库附带的 `wasi-stub` 工具把所有 WASI 导入替换为空实现（stub）：

```bash
wasi-stub target/wasm32-wasip1/release/my_plugin.wasm -o my_plugin.wasm
```

== 有状态调用实战：`plugin.transition`

如果插件需要先装载重量级只读资源（如字体文件或虚拟机快照），再被反复调用，Typst 提供了纯函数式的状态转移原语 `plugin.transition(fn, ..args)`：它会克隆当前插件实例、执行初始化函数，并返回一个携带新状态快照的插件句柄，而不污染原句柄。

本教程仓库自带了一个嵌入式 Typst 编译器插件 `embedded-typst`：它的用途是在教程文档编译期间，隔离地编译一段独立的 Typst 子文档并输出每一页的 SVG，从而在正文中实时展示带独立页眉、页码与分页效果的排版预览。由于每次编译子文档都需要十余个字体文件，若每次渲染都重复传入字体字节开销很大，因此它正是用 `plugin.transition` 来预装字体的：

+ *Rust 侧（`crates/embedded-typst/src/lib.rs`）*：把字体和虚拟文件存入模块内 `static DATA: Mutex<Context>`，通过 `#[wasm_func]` 导出 `allocate_data(kind: &[u8], data: &[u8])` 和 `resolve_world()` 两个初始化函数，以及最终的 `svg(code: &[u8])` 渲染函数。
+ *Typst 侧（`typ/embedded-typst/lib.typ`）*：用 `array.fold` 配合 `plugin.transition` 逐个注入字体，再调用 `resolve_world` 固化编译环境：

```typ
#let create-world(fonts) = {
  let base = plugin("/assets/artifacts/embedded_typst.wasm")
  let with-fonts = fonts.fold(
    base,
    (pre, path) => {
      let data = read(path, encoding: none)
      plugin.transition(pre.allocate_data, bytes("font"), data)
    },
  )
  plugin.transition(with-fonts.resolve_world)
}
```

这种“折叠式 `plugin.transition` + 最终不可变句柄求值”的模式既避免了每次调用重复传字体字节，又严格保持了 Typst 的声明式纯函数语义。

#pro-tip[
  发布包含 `.wasm` 插件的 Typst 包时，建议在 `Cargo.toml` 的 `[profile.release]` 中开启 `strip = true`、`panic = "abort"`（并按需设置 `opt-level = "z"` / `lto = true`）以及用 `wasm-opt -Oz` 裁剪体积，显著降低包下载和实例化开销。
]
