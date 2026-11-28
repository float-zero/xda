import com.sun.tools.classfile.Attribute;
import com.sun.tools.classfile.Attributes;
import com.sun.tools.classfile.ClassFile;
import com.sun.tools.classfile.Code_attribute;
import com.sun.tools.classfile.ConstantPool;
import com.sun.tools.classfile.Instruction;
import com.sun.tools.classfile.Instruction.TypeKind;
import com.sun.tools.classfile.LineNumberTable_attribute;
import com.sun.tools.classfile.LocalVariableTable_attribute;
import com.sun.tools.classfile.LocalVariableTypeTable_attribute;
import com.sun.tools.classfile.SourceFile_attribute;
import java.io.BufferedOutputStream;
import java.io.ByteArrayInputStream;
import java.io.DataOutputStream;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Locale;
import java.util.zip.ZipFile;

// Uses the JDK's javap ClassFile and Instruction implementations as the oracle.
public class ClassArchiveOracle {
    private static final Instruction.KindVisitor<String, Void> OPERANDS = new Instruction.KindVisitor<>() {
        public String visitNoOperands(Instruction i, Void p) { return ""; }
        public String visitArrayType(Instruction i, TypeKind type, Void p) {
            return "atype=" + type.value;
        }
        public String visitBranch(Instruction i, int delta, Void p) {
            return "target=" + (i.getPC() + delta);
        }
        public String visitConstantPoolRef(Instruction i, int index, Void p) {
            return "#" + index;
        }
        public String visitConstantPoolRefAndValue(Instruction i, int index, int value, Void p) {
            return switch (i.getOpcode()) {
                case INVOKEINTERFACE -> "#" + index + ", count=" + i.getUnsignedByte(3);
                case INVOKEDYNAMIC -> "#" + index;
                case MULTIANEWARRAY -> "#" + index + ", dimensions=" + value;
                default -> throw new IllegalArgumentException(i.getMnemonic());
            };
        }
        public String visitLocal(Instruction i, int index, Void p) { return "" + index; }
        public String visitLocalAndValue(Instruction i, int index, int value, Void p) {
            return index + ", " + value;
        }
        public String visitLookupSwitch(Instruction i, int delta, int count, int[] keys, int[] offsets, Void p) {
            var result = new StringBuilder("pairs=" + count + ", default=" + (i.getPC() + delta));
            for (int k = 0; k < count; k++) {
                result.append(", ").append(keys[k]).append(':').append(i.getPC() + offsets[k]);
            }
            return result.toString();
        }
        public String visitTableSwitch(Instruction i, int delta, int low, int high, int[] offsets, Void p) {
            var result = new StringBuilder("low=" + low + ", high=" + high + ", default=" + (i.getPC() + delta));
            for (int k = 0; k < offsets.length; k++) {
                result.append(", ").append(low + k).append(':').append(i.getPC() + offsets[k]);
            }
            return result.toString();
        }
        public String visitValue(Instruction i, int value, Void p) { return "" + value; }
        public String visitUnknown(Instruction i, Void p) {
            throw new IllegalArgumentException("Unknown opcode at PC " + i.getPC());
        }
    };

    private static void row(Object... fields) {
        var line = new StringBuilder();
        for (int i = 0; i < fields.length; i++) {
            if (i > 0) line.append('\t');
            line.append(fields[i]);
        }
        System.out.print(line.append('\n'));
    }

    private static void attributes(Attributes attrs, ConstantPool pool) throws Exception {
        for (Attribute attr : attrs) {
            row("A", attr.getName(pool), attr.attribute_length);
        }
    }

    private static void debug(Attributes attrs, ConstantPool pool) throws Exception {
        for (Attribute attr : attrs) {
            if (attr instanceof LineNumberTable_attribute lines) {
                for (var line : lines.line_number_table) row("L", line.start_pc, line.line_number);
            }
        }
        for (Attribute attr : attrs) {
            if (attr instanceof LocalVariableTable_attribute locals) {
                for (var local : locals.local_variable_table) {
                    row("V", local.start_pc, local.start_pc + local.length, local.index,
                        pool.getUTF8Value(local.name_index), pool.getUTF8Value(local.descriptor_index));
                }
            } else if (attr instanceof LocalVariableTypeTable_attribute signatures) {
                for (var local : signatures.local_variable_table) {
                    row("G", local.start_pc, local.start_pc + local.length, local.index,
                        pool.getUTF8Value(local.name_index), pool.getUTF8Value(local.signature_index));
                }
            }
        }
    }

    private static void inspect(ClassFile file) throws Exception {
        var pool = file.constant_pool;
        row("C", file.getName(), file.super_class == 0 ? "" : file.getSuperclassName(),
            file.major_version, file.minor_version, file.access_flags.flags, pool.size());
        var source = (SourceFile_attribute) file.getAttribute(Attribute.SourceFile);
        if (source != null) row("S", source.getSourceFile(pool));
        for (int i = 0; i < file.interfaces.length; i++) row("F", file.getInterfaceName(i));
        attributes(file.attributes, pool);
        for (var field : file.fields) {
            row("D", field.getName(pool), field.descriptor.getValue(pool), field.access_flags.flags);
            attributes(field.attributes, pool);
        }
        for (var method : file.methods) {
            row("M", method.getName(pool), method.descriptor.getValue(pool), method.access_flags.flags);
            attributes(method.attributes, pool);
            var code = (Code_attribute) method.attributes.get(Attribute.Code);
            if (code == null) {
                row("N");
                continue;
            }
            row("B", code.max_stack, code.max_locals, code.code_length);
            for (var entry : code.exception_table) {
                row("E", entry.start_pc, entry.end_pc, entry.handler_pc, entry.catch_type);
            }
            attributes(code.attributes, pool);
            debug(code.attributes, pool);
            for (var op : code.getInstructions()) {
                String name = op.getMnemonic().toLowerCase(Locale.ROOT);
                if (op.getUnsignedByte(0) == 196 && name.endsWith("_w")) {
                    name = "wide." + name.substring(0, name.length() - 2);
                }
                row("I", op.getPC(), op.length(), op.getUnsignedByte(0), name, op.accept(OPERANDS, null));
            }
        }
    }

    private static void inspectEntry(String name, byte[] bytes, DataOutputStream frames) throws IOException {
        frames.writeInt(bytes.length);
        frames.write(bytes);
        try {
            inspect(ClassFile.read(new ByteArrayInputStream(bytes)));
        } catch (Exception e) {
            throw new IOException("Failed at " + name, e);
        }
    }

    public static void main(String[] args) throws IOException {
        var input = Path.of(args[0]);
        try (var frames = new DataOutputStream(new BufferedOutputStream(Files.newOutputStream(Path.of(args[1]))))) {
            if (Files.isDirectory(input)) {
                try (var paths = Files.walk(input)) {
                    var classes = paths.filter(p -> Files.isRegularFile(p) && p.toString().endsWith(".class"));
                    for (var p : classes.sorted().toList()) {
                        inspectEntry(p.toString(), Files.readAllBytes(p), frames);
                    }
                }
            } else {
                try (var jar = new ZipFile(input.toFile())) {
                    var entries = jar.stream().filter(e -> !e.isDirectory() && e.getName().endsWith(".class"));
                    for (var entry : entries.toList()) {
                        try (var stream = jar.getInputStream(entry)) {
                            inspectEntry(entry.getName(), stream.readAllBytes(), frames);
                        }
                    }
                }
            }
        }
    }
}
