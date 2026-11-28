package xre.fixture;
import java.lang.annotation.*;
enum Mode { A, B }
@interface Nested { int value() default 1; }
@Retention(RetentionPolicy.RUNTIME)
public @interface AllValues {
 byte b() default -2; short s() default -3; int i() default 4;
 long l() default Long.MIN_VALUE; float f() default 1.25f; double d() default -2.5;
 char c() default 'x'; boolean z() default true; String text() default "value";
 Class<?> type() default String.class; Mode mode() default Mode.B;
 Nested nested() default @Nested(3); Nested[] list() default {@Nested(1), @Nested(2)};
}
