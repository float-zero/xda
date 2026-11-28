import java.io.BufferedOutputStream;
import java.io.FileInputStream;
import java.io.PrintWriter;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.StringJoiner;
import org.jf.dexlib2.dexbacked.*;
import org.jf.dexlib2.dexbacked.instruction.DexBackedInstruction;
import org.jf.dexlib2.dexbacked.reference.*;
import org.jf.dexlib2.iface.ExceptionHandler;
import org.jf.dexlib2.iface.TryBlock;
import org.jf.dexlib2.iface.instruction.*;
import org.jf.dexlib2.iface.instruction.formats.ArrayPayload;
import org.jf.dexlib2.iface.reference.Reference;

/** Independent reference output from dexlib2's DEX parser and typed instruction accessors. */
class DexOracle {
    private final PrintWriter out = new PrintWriter(
        new BufferedOutputStream(System.out), false, StandardCharsets.UTF_8);
    private final DexBackedDexFile file;
    private final Map<Reference, String> references = new HashMap<>();
    private final byte[] bytes;

    DexOracle(DexBackedDexFile file, byte[] bytes) {
        this.file = file;
        this.bytes = bytes;
        registerReferences(file.getFieldSection(), "field");
        registerReferences(file.getMethodSection(), "method");
        registerReferences(file.getProtoSection(), "proto");
    }

    private void registerReferences(List<? extends Reference> items, String name) {
        for (int i = 0; i < items.size(); i++) {
            references.put(items.get(i), name + "@" + i);
        }
    }

    private String reference(Reference value) {
        if (value instanceof DexBackedStringReference ref) return "string@" + ref.stringIndex;
        if (value instanceof DexBackedTypeReference ref) return "type@" + ref.typeIndex;
        if (value instanceof DexBackedCallSiteReference ref) return "callsite@" + ref.callSiteIndex;
        if (value instanceof DexBackedMethodHandleReference ref) return "methodhandle@" + ref.methodHandleIndex;
        String text = references.get(value);
        if (text == null) throw new IllegalArgumentException("Unmapped reference " + value);
        return text;
    }

    private void record(Object... fields) {
        StringJoiner line = new StringJoiner("\t");
        for (Object field : fields) {
            line.add(field == null ? "" : field.toString().replace("\\", "\\\\")
                .replace("\t", "\\t").replace("\n", "\\n").replace("\r", "\\r"));
        }
        out.println(line);
    }

    private void classes() {
        for (DexBackedClassDef cls : file.getClassSection()) {
            List<Object> definition = new ArrayList<>();
            definition.add("C");
            definition.add(cls.getType());
            definition.add(Integer.toUnsignedString(cls.getAccessFlags()));
            definition.add(cls.getSuperclass());
            definition.add(cls.getSourceFile());
            definition.addAll(cls.getInterfaces());
            record(definition.toArray());
            fields("static", cls.getStaticFields(false));
            fields("instance", cls.getInstanceFields(false));
            methods("direct", cls.getDirectMethods(false));
            methods("virtual", cls.getVirtualMethods(false));
        }
        out.flush();
        if (out.checkError()) throw new IllegalStateException("Could not write reference records");
    }

    private void fields(String category, Iterable<? extends DexBackedField> fields) {
        for (DexBackedField field : fields) {
            record("F", category, field.fieldIndex, Integer.toUnsignedString(field.getAccessFlags()),
                field.getDefiningClass(), field.getName(), field.getType());
        }
    }

    private void methods(String category, Iterable<? extends DexBackedMethod> methods) {
        for (DexBackedMethod method : methods) {
            String proto = "(" + String.join("", method.getParameterTypes()) + ")" + method.getReturnType();
            record("M", category, method.getMethodIndex(), Integer.toUnsignedString(method.getAccessFlags()),
                method.getDefiningClass(), method.getName(), proto);
            DexBackedMethodImplementation code = method.getImplementation();
            if (code != null) code(code);
        }
    }

    private void code(DexBackedMethodImplementation code) {
        List<Instruction> instructions = new ArrayList<>();
        int length = 0;
        for (Instruction item : code.getInstructions()) {
            instructions.add(item);
            length = Math.addExact(length, item.getCodeUnits());
        }
        record("K", code.getRegisterCount(), length);
        for (TryBlock<?> block : code.getTryBlocks()) {
            List<Object> fields = new ArrayList<>();
            fields.add("T");
            fields.add(block.getStartCodeAddress());
            fields.add(block.getCodeUnitCount());
            for (ExceptionHandler handler : block.getExceptionHandlers()) {
                fields.add(handler.getExceptionType() == null ? "-" : handler.getExceptionType());
                fields.add(handler.getHandlerCodeAddress());
            }
            record(fields.toArray());
        }
        int pc = 0;
        for (Instruction item : instructions) {
            instruction((DexBackedInstruction) item, pc);
            pc += item.getCodeUnits();
        }
    }

    private void instruction(DexBackedInstruction item, int pc) {
        if (item instanceof SwitchPayload payload) {
            StringBuilder args = new StringBuilder("size=").append(payload.getSwitchElements().size());
            for (SwitchElement element : payload.getSwitchElements()) {
                args.append(", ").append(element.getKey()).append(':').append(element.getOffset());
            }
            record("I", pc, item.getCodeUnits(), item.getOpcode().name, args);
            return;
        }
        if (item instanceof ArrayPayload payload) {
            StringBuilder args = new StringBuilder("width=").append(payload.getElementWidth())
                .append(", size=").append(payload.getArrayElements().size());
            for (Number element : payload.getArrayElements()) args.append(", ").append(element);
            record("I", pc, item.getCodeUnits(), "fill-array-data-payload", args);
            return;
        }
        List<String> args = new ArrayList<>();
        if (item instanceof FiveRegisterInstruction regs) {
            int[] all = { regs.getRegisterC(), regs.getRegisterD(), regs.getRegisterE(),
                regs.getRegisterF(), regs.getRegisterG() };
            StringJoiner list = new StringJoiner(", ", "{", "}");
            for (int i = 0; i < regs.getRegisterCount(); i++) list.add("v" + all[i]);
            args.add(list.toString());
        } else if (item instanceof RegisterRangeInstruction range) {
            int first = range.getStartRegister();
            int count = range.getRegisterCount();
            args.add(count == 0 ? "{}" : "{v" + first + "..v" + (first + count - 1) + "}");
        } else {
            if (item instanceof OneRegisterInstruction regs) args.add("v" + regs.getRegisterA());
            if (item instanceof TwoRegisterInstruction regs) args.add("v" + regs.getRegisterB());
            if (item instanceof ThreeRegisterInstruction regs) args.add("v" + regs.getRegisterC());
        }
        if (item instanceof WideLiteralInstruction literal) args.add("#" + literal.getWideLiteral());
        if (item instanceof OffsetInstruction target) args.add("target=" + (pc + target.getCodeOffset()));
        if (item instanceof ReferenceInstruction ref) args.add(reference(ref.getReference()));
        if (item instanceof DualReferenceInstruction ref) args.add(reference(ref.getReference2()));
        int start = item.instructionStart;
        int end = start + item.getCodeUnits() * 2;
        record("I", pc, item.getCodeUnits(), item.getOpcode().name, String.join(", ", args),
            java.util.HexFormat.of().formatHex(bytes, start, end));
    }

    public static void main(String[] args) throws Exception {
        if (args.length != 1) throw new IllegalArgumentException("Expected one extracted DEX path");
        byte[] bytes;
        try (FileInputStream input = new FileInputStream(args[0])) {
            bytes = input.readAllBytes();
        }
        new DexOracle(new DexBackedDexFile(null, bytes), bytes).classes();
    }
}
