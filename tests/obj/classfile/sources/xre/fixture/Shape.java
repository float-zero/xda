package xre.fixture;
public sealed interface Shape permits Circle {}
final class Circle implements Shape {}
