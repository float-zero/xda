module xre.fixture.module {
 exports xre.modulefixture;
 opens xre.modulefixture;
 uses java.lang.Runnable;
 provides java.lang.Runnable with xre.modulefixture.Main;
}
