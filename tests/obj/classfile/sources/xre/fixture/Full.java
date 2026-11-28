package xre.fixture;
import java.lang.annotation.*;
import java.util.*;
@Retention(RetentionPolicy.RUNTIME)
@Target({ElementType.TYPE, ElementType.FIELD, ElementType.METHOD, ElementType.PARAMETER, ElementType.TYPE_USE, ElementType.RECORD_COMPONENT})
@interface Mark { String value() default "default"; int[] numbers() default {1,2}; Class<?> type() default String.class; }
@Retention(RetentionPolicy.CLASS)
@Target({ElementType.TYPE, ElementType.FIELD, ElementType.METHOD, ElementType.PARAMETER, ElementType.TYPE_USE})
@interface Hidden { int value() default 42; }
@Mark("class") @Hidden
public class Full<T extends @Mark("bound") Number> {
    @Deprecated @Mark("field") public static final String TEXT = "zero\u0000pair\ud83d\ude00";
    public static final long LONG = Long.MIN_VALUE;
    @Mark("method") @Hidden
    public <U> List<@Mark("element") String> work(@Mark("parameter") @Hidden List<String> values) throws Exception {
        List<String> local = new ArrayList<>(values);
        try { if (local.isEmpty()) throw new Exception("empty"); }
        catch (RuntimeException ex) { local.add(ex.toString()); }
        Runnable task = () -> local.add("lambda"); task.run();
        return local;
    }
    public Runnable anonymous() { return new Runnable() { public void run() {} }; }
    public class Inner { public T get() { return null; } }
    public record Point(@Mark("component") String name, int x) {}
}
