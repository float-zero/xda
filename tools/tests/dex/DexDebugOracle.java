import java.io.BufferedInputStream;
import java.io.FileInputStream;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.jf.dexlib2.dexbacked.DexBackedDexFile;
import org.jf.dexlib2.iface.debug.*;

public class DexDebugOracle {
    private static Map<String, Integer> index(List<String> table) {
        Map<String, Integer> result = new HashMap<>();
        for (int i = 0; i < table.size(); i++) result.put(table.get(i), i);
        return result;
    }

    private static long id(Map<String, Integer> table, String name) {
        return name == null ? 0xffffffffL : table.get(name).longValue();
    }

    public static void main(String[] args) throws Exception {
        DexBackedDexFile dex;
        try (var in = new BufferedInputStream(new FileInputStream(args[0]))) {
            dex = DexBackedDexFile.fromInputStream(null, in);
        }
        var strings = index(dex.getStringSection());
        var types = index(dex.getTypeSection());
        for (var cls : dex.getClasses()) {
            for (var method : cls.getMethods()) {
                var code = method.getImplementation();
                if (code == null) continue;
                int index = method.getMethodIndex();
                var params = method.getParameters();
                for (int i = 0; i < params.size(); i++) {
                    var name = params.get(i).getName();
                    if (name != null) System.out.println("P " + index + " " + i + " " + id(strings, name));
                }
                for (var event : code.getDebugItems()) {
                    String key = " " + index + " " + event.getCodeAddress();
                    if (event instanceof LineNumber e) System.out.println("L" + key + " " + e.getLineNumber());
                    else if (event instanceof StartLocal e) System.out.println("S" + key + " " + e.getRegister()
                        + " " + id(strings, e.getName()) + " " + id(types, e.getType()) + " " + id(strings, e.getSignature()));
                    else if (event instanceof EndLocal e) System.out.println("E" + key + " " + e.getRegister());
                    else if (event instanceof RestartLocal e) System.out.println("R" + key + " " + e.getRegister());
                    else if (event instanceof PrologueEnd) System.out.println("P+" + key);
                    else if (event instanceof EpilogueBegin) System.out.println("E+" + key);
                    else if (event instanceof SetSourceFile e) System.out.println("F" + key + " " + id(strings, e.getSourceFile()));
                    else throw new AssertionError(event.getDebugItemType());
                }
            }
        }
    }
}
