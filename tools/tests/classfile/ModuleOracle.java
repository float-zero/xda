import java.io.*;
import java.lang.module.ModuleDescriptor;
import java.lang.reflect.AccessFlag;
import java.util.Set;
import com.sun.tools.classfile.ClassFile;

public class ModuleOracle {
    private static int flags(Set<AccessFlag> flags) {
        return flags.stream().mapToInt(AccessFlag::mask).reduce(0, (a, b) -> a | b);
    }
    private static void row(Object... columns) {
        for (int i = 0; i < columns.length; i++) {
            if (i > 0) System.out.print("\t");
            System.out.print(columns[i]);
        }
        System.out.println();
    }
    private static String internal(String name) { return name.replace('.', '/'); }

    public static void main(String[] args) throws Exception {
        File file = new File(args[0]);
        ModuleDescriptor d;
        try (var in = new FileInputStream(file)) { d = ModuleDescriptor.read(in); }
        row("module", d.name(), flags(d.accessFlags()), d.rawVersion().orElse(""));
        for (var r : d.requires()) row("requires", r.name(), flags(r.accessFlags()), r.rawCompiledVersion().orElse(""));
        for (var e : d.exports()) {
            row("exports", internal(e.source()), flags(e.accessFlags()));
            for (var target : e.targets()) row("exports-to", internal(e.source()), target);
        }
        for (var e : d.opens()) {
            row("opens", internal(e.source()), flags(e.accessFlags()));
            for (var target : e.targets()) row("opens-to", internal(e.source()), target);
        }
        for (var s : d.uses()) row("uses", internal(s));
        for (var p : d.provides()) {
            row("provides", internal(p.service()));
            for (int i = 0; i < p.providers().size(); i++)
                row("provides-to", internal(p.service()), i, internal(p.providers().get(i)));
        }
        d.mainClass().ifPresent(name -> row("main", internal(name)));
        if (ClassFile.read(file).attributes.get("ModulePackages") != null)
            d.packages().forEach(name -> row("package", internal(name)));
    }
}
