# Ark 资源索引

XS 库位于 `xs/xda/tools/ark/resources.xs`。传入完整的 `resources.index` 字节即可读取结构化对象。支持 Restool V1（按配置组织）和 RestoolV2（按资源组织）。

```xs
import { ResourceIndex, ResourceValue } from "xda/tools/ark/resources";

let catalog = ResourceIndex.parse(bytes);
if catalog.valid then {
    let i = 0u;
    while i < catalog.entries.len do {
        let entry = catalog.entries[i];
        # entry.id、entry.type、entry.name 标识资源。
        # entry.variants 中的 config_id 对应 catalog.configs 中的 id。
        i = i + 1u;
    };
} else { };
```

每个配置保留全部限定符的类型编号和值。每个资源变体的值是 `ResourceValue.Scalar(Str)` 或 `ResourceValue.Array(Dsa[Str])`。字符串、数组元素及其顺序按索引保存。例如 plural 的数组保留数量类别和对应文本，media 的值保留包内路径。读取失败时 `valid` 为 false，此时不要消费部分结果。

直接运行 XS 命令可以从标准输入读取索引并输出 JSON。HAP 是 ZIP 容器，Stage 模型的模块索引位于根目录，FA 模型通常位于 `assets/<模块名>/resources.index`。

```sh
XS_BIN="${XS_BIN:-$HOME/projs/xs/target-xda/release/xs}"
"$XS_BIN" xs/tools/ark/resources.xs < resources.index
unzip -p app.hap resources.index | "$XS_BIN" xs/tools/ark/resources.xs
```

`node tools/ark/inspect.mjs app.hap` 提供文件入口，支持独立索引、HAP 和 HSP。该入口用系统 unzip 读取归档成员，再调用同一个 XS 解析器。`XS_BIN` 可指定编译器。程序内使用 `ResourceIndex.parse` 无需 Node、unzip 或 DevEco。

运行 `node tools/tests/ark_resources.mjs` 检查两种布局、Unicode 文本、截断和越界引用。设置 `ARK_RESOURCE_UPSTREAM` 为固定上游源码目录时，还会用两份真实索引检查配置数、资源数、变体数和默认复数资源的值。[OpenHarmony 参考数据](https://github.com/openharmony/global_resource_management/tree/beb1acd7f0368f7884d19c1a0e97d16975ea4fb7/test/resource)
