import input from "../../xda/stream";
import { ResourceIndex, ResourceValue, ResourceFormat, ResourceType, QualifierKind } from "../../xda/tools/ark/resources";
import { dis_u2s } from "../../xda/isa/common/instruction";
func num(n: USize) { write_str(dis_u2s(n)[..]); }
func quoted(text: Str) {
    let hex = "0123456789abcdef"; write_str("\""); let i = 0u; let start = 0u;
    while i < text.len do {
        let c = text[..][i] as USize;
        if c < 32u or c == 34u or c == 92u then {
            write_str(text[start..i]);
            if c == 34u then { write_str("\\\""); }
            else if c == 92u then { write_str("\\\\"); }
            else {
                write_str("\\u00"); let a = c >> 4u; let b = c & 15u;
                write_str(hex[a..a + 1u]); write_str(hex[b..b + 1u]);
            }; start = i + 1u;
        } else { }; i = i + 1u;
    }; write_str(text[start..text.len]); write_str("\"");
}
func comma(index: USize) { if index > 0u then { write_str(","); } else { }; }
func type_name(ty: ResourceType): StrView {
    match ty do {
        ResourceType.Values => { "values" }, ResourceType.Animation => { "animation" }, ResourceType.Drawable => { "drawable" },
        ResourceType.Layout => { "layout" }, ResourceType.Menu => { "menu" }, ResourceType.Mipmap => { "mipmap" },
        ResourceType.Raw => { "raw" }, ResourceType.Xml => { "xml" }, ResourceType.Integer => { "integer" },
        ResourceType.String => { "string" }, ResourceType.StringArray => { "string-array" }, ResourceType.IntegerArray => { "integer-array" },
        ResourceType.Boolean => { "boolean" }, ResourceType.Dimension => { "dimen" }, ResourceType.Color => { "color" },
        ResourceType.Id => { "id" }, ResourceType.Theme => { "theme" }, ResourceType.Plural => { "plural" },
        ResourceType.Float => { "float" }, ResourceType.Media => { "media" }, ResourceType.Profile => { "profile" },
        ResourceType.Svg => { "svg" }, ResourceType.Pattern => { "pattern" }, ResourceType.Symbol => { "symbol" },
    }
}
func qualifier_name(kind: QualifierKind): StrView {
    match kind do {
        QualifierKind.Language => { "language" }, QualifierKind.Region => { "region" }, QualifierKind.Density => { "density" }, QualifierKind.Direction => { "direction" },
        QualifierKind.Device => { "device" }, QualifierKind.Script => { "script" }, QualifierKind.ColorMode => { "color-mode" }, QualifierKind.Mcc => { "mcc" },
        QualifierKind.Mnc => { "mnc" }, QualifierKind.InputDevice => { "input-device" }, QualifierKind.Unknown => { "unknown" },
    }
}
func main(): USize {
    let buf = input.read_all(); let b = Dsa[UByte; buf.used]; let i = 0u;
    while i < b.len do { b[i] = buf.data[i]; i = i + 1u; };
    let out = ResourceIndex.parse(b);
    if not out.valid then { return 1u; } else { };
    write_str("{\"format\":"); num(if out.format == ResourceFormat.Restool then { 1u } else { 2u });
    write_str(",\"version\":"); quoted(out.version); write_str(",\"configurations\":["); i = 0u;
    while i < out.configs.len do {
        comma(i); let c = out.configs[i]; write_str("{\"id\":"); num(c.id); write_str(",\"qualifiers\":["); let j = 0u;
        while j < c.qualifiers.len do {
            comma(j); let q = c.qualifiers[j]; write_str("{\"kind\":"); quoted(Str(qualifier_name(q.kind)));
            write_str(",\"code\":"); num(q.type_id); write_str(",\"value\":"); num(q.value); write_str("}"); j = j + 1u;
        }; write_str("]}"); i = i + 1u;
    }; write_str("],\"resources\":["); i = 0u;
    while i < out.entries.len do {
        comma(i); let e = out.entries[i]; write_str("{\"id\":"); num(e.id); write_str(",\"name\":"); quoted(e.name);
        write_str(",\"type\":"); quoted(Str(type_name(e.type))); write_str(",\"variants\":["); let j = 0u;
        while j < e.variants.len do {
            comma(j); let v = e.variants[j]; write_str("{\"configId\":"); num(v.config_id); write_str(",\"value\":");
            match v.value do {
                ResourceValue.Scalar(s) => { write_str("{\"kind\":\"scalar\",\"value\":"); quoted(s); write_str("}"); },
                ResourceValue.Array(a) => {
                    write_str("{\"kind\":\"array\",\"values\":["); let k = 0u;
                    while k < a.len do { comma(k); quoted(a[k]); k = k + 1u; }; write_str("]}");
                },
            }; write_str("}"); j = j + 1u;
        }; write_str("]}"); i = i + 1u;
    }; write_str("]}\n"); 0u
}
