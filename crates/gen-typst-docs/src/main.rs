use std::collections::BTreeMap;
use std::env;
use std::fs;
use std::path::PathBuf;

use serde::Serialize;
use typst::LibraryExt;
use typst_library::foundations::{CastInfo, Func, NativeParamInfo, Scope, Type, Value};
use typst_library::Library;

#[derive(Serialize)]
struct DocsMeta {
    version: String,
    funcs: BTreeMap<String, FuncMeta>,
    types: BTreeMap<String, TypeMeta>,
    #[serde(rename = "scoped-items")]
    scoped_items: BTreeMap<String, FuncMeta>,
}

#[derive(Serialize)]
struct TypeMeta {
    name: String,
    title: String,
    oneliner: String,
    constructor: Option<FuncMeta>,
}

#[derive(Serialize)]
struct FuncMeta {
    name: String,
    path: Vec<String>,
    title: String,
    oneliner: String,
    element: bool,
    contextual: bool,
    #[serde(skip_serializing_if = "Option::is_none")]
    deprecation: Option<String>,
    params: Vec<ParamMeta>,
    returns: Vec<String>,
}

#[derive(Serialize)]
struct ParamMeta {
    name: String,
    types: Vec<String>,
    positional: bool,
    named: bool,
    variadic: bool,
    required: bool,
    settable: bool,
}

fn extract_oneliner(docs: &str) -> String {
    let mut lines = Vec::new();
    for line in docs.lines() {
        let trimmed = line.trim();
        if trimmed.is_empty() {
            if !lines.is_empty() {
                break;
            }
            continue;
        }
        if !lines.is_empty()
            && (trimmed.starts_with("- ")
                || trimmed.starts_with("+ ")
                || trimmed.starts_with("= ")
                || trimmed.starts_with("```"))
        {
            break;
        }
        lines.push(trimmed);
    }
    let raw = lines.join(" ");
    clean_doc_links(&raw)
}

/// Convert Typst doc comment internal links `[label]($target$)` into plain Markdown `label`,
/// and strip Typst-doc-only `{...}` braces inside inline code spans like `` `{"a"}` ``.
fn clean_doc_links(s: &str) -> String {
    let bytes = s.as_bytes();
    let mut out = String::with_capacity(s.len());
    let mut i = 0;
    while i < bytes.len() {
        if bytes[i] == b'[' {
            if let Some(rel_close) = s[i + 1..].find(']') {
                let close = i + 1 + rel_close;
                if close + 1 < bytes.len() && bytes[close + 1] == b'(' {
                    if let Some(rel_paren) = s[close + 2..].find(')') {
                        let paren_end = close + 2 + rel_paren;
                        let url = &s[close + 2..paren_end];
                        let label = &s[i + 1..close];
                        if url.starts_with('$') {
                            out.push_str(label);
                            i = paren_end + 1;
                            continue;
                        }
                    }
                }
            }
        }
        let ch = s[i..].chars().next().unwrap();
        out.push(ch);
        i += ch.len_utf8();
    }
    out.replace("`{", "`").replace("}`", "`")
}

fn collect_cast_types(info: &CastInfo, out: &mut Vec<String>) {
    match info {
        CastInfo::Any => {
            if !out.iter().any(|t| t == "any") {
                out.push("any".to_string());
            }
        }
        CastInfo::Type(ty) => {
            let name = ty.short_name().to_string();
            if !out.iter().any(|t| t == &name) {
                out.push(name);
            }
        }
        CastInfo::Value(val, _) => {
            let name = val.ty().short_name().to_string();
            if !out.iter().any(|t| t == &name) {
                out.push(name);
            }
        }
        CastInfo::Union(infos) => {
            for sub in infos {
                collect_cast_types(sub, out);
            }
        }
    }
}

fn describe_param(param: &NativeParamInfo) -> ParamMeta {
    let mut types = Vec::new();
    collect_cast_types(&param.input, &mut types);
    ParamMeta {
        name: param.name.to_string(),
        types,
        positional: param.positional,
        named: param.named,
        variadic: param.variadic,
        required: param.required,
        settable: param.settable,
    }
}

fn describe_func(func: &Func, path: Vec<String>, deprecation: Option<String>) -> FuncMeta {
    let params = func
        .params()
        .filter_map(|p| p.to_native().map(describe_param))
        .collect();
    let mut returns = Vec::new();
    if let Some(ret) = func.returns() {
        collect_cast_types(ret, &mut returns);
    }
    FuncMeta {
        name: func.name().unwrap_or_default().to_string(),
        path,
        title: func
            .title()
            .unwrap_or_else(|| func.name().unwrap_or_default())
            .to_string(),
        oneliner: extract_oneliner(func.docs().unwrap_or_default()),
        element: func.to_element().is_some(),
        contextual: func.contextual().unwrap_or(false),
        deprecation,
        params,
        returns,
    }
}

fn walk_scope(scope: &Scope, prefix: &[String], is_top_global: bool, meta: &mut DocsMeta) {
    for (name, binding) in scope.iter() {
        let dep = binding.deprecation().map(|d| d.message().to_string());
        if dep.is_some() {
            continue;
        }
        match binding.read() {
            Value::Func(func) => {
                let fmeta = describe_func(func, prefix.to_vec(), dep);
                if is_top_global {
                    meta.funcs.insert(name.to_string(), fmeta);
                } else {
                    let key = if prefix.is_empty() {
                        name.to_string()
                    } else {
                        format!("{}.{}", prefix.join("."), name)
                    };
                    meta.scoped_items.insert(key, fmeta);
                }
                if let Some(sub) = func.scope() {
                    let mut next_prefix = prefix.to_vec();
                    next_prefix.push(name.to_string());
                    walk_scope(sub, &next_prefix, false, meta);
                }
            }
            Value::Type(ty) => {
                let short = ty.short_name().to_string();
                let cons = ty.constructor().ok().map(|c| describe_func(&c, vec![], None));
                meta.types.insert(
                    short.clone(),
                    TypeMeta {
                        name: short.clone(),
                        title: ty.title().to_string(),
                        oneliner: extract_oneliner(ty.docs()),
                        constructor: cons,
                    },
                );
                let next_prefix = vec![short];
                walk_scope(ty.scope(), &next_prefix, false, meta);
            }
            Value::Module(module) => {
                let mod_name = name.to_string();
                if mod_name == "sym" || mod_name == "emoji" {
                    continue;
                }
                let mut next_prefix = prefix.to_vec();
                next_prefix.push(mod_name);
                walk_scope(module.scope(), &next_prefix, false, meta);
            }
            _ => {}
        }
    }
}

fn main() {
    let out_path: PathBuf = env::args()
        .nth(1)
        .map(PathBuf::from)
        .expect("usage: gen-typst-docs <out-json-path>");

    let lib = Library::default();
    let mut meta = DocsMeta {
        version: "0.15.1".to_string(),
        funcs: BTreeMap::new(),
        types: BTreeMap::new(),
        scoped_items: BTreeMap::new(),
    };

    walk_scope(lib.global.scope(), &[], true, &mut meta);

    for ty in [
        Type::of::<typst_library::foundations::NoneValue>(),
        Type::of::<typst_library::foundations::AutoValue>(),
    ] {
        let short = ty.short_name().to_string();
        meta.types.entry(short.clone()).or_insert_with(|| TypeMeta {
            name: short,
            title: ty.title().to_string(),
            oneliner: extract_oneliner(ty.docs()),
            constructor: ty.constructor().ok().map(|c| describe_func(&c, vec![], None)),
        });
    }

    let json = serde_json::to_string(&meta).expect("serialize");
    fs::write(&out_path, json).expect("write output");
    eprintln!(
        "Wrote {} (funcs={}, types={}, scoped-items={})",
        out_path.display(),
        meta.funcs.len(),
        meta.types.len(),
        meta.scoped_items.len()
    );
}
