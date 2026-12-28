import java.io.*;
import java.nio.file.*;
import java.security.*;
import java.util.*;
import javax.swing.*;

// Requires JDK 17+ (Android Studio JBR). Only the Android SDK tools handle passwords.
class Podpisz {
    static final String HASH="c000c7bd4454763f94fc6d80208c3b7d6fad28eafa5002506e7aca16f03489f8";
    static final Path INPUT=Path.of("BagaBoo-Ultimate-166-itch-unsigned.apk").toAbsolutePath();
    static final String NAME="BagaBoo-Ultimate-166-Quest.apk";
    static final boolean WIN=File.separatorChar=='\\';
    static final String EXE=WIN?".exe":"";
    static final Path JAVA=Path.of(System.getProperty("java.home"),"bin","java"+EXE);
    static String hash(Path p) throws Exception {
        MessageDigest h=MessageDigest.getInstance("SHA-256");
        try(InputStream in=Files.newInputStream(p)) {
            byte[] buf=new byte[65536];
            for(int n;(n=in.read(buf))!=-1;) h.update(buf,0,n);
        }
        return HexFormat.of().formatHex(h.digest());
    }
    static Path picker(boolean dir, String title) {
        JFileChooser f=new JFileChooser();
        f.setDialogTitle(title);
        if(dir) f.setFileSelectionMode(JFileChooser.DIRECTORIES_ONLY);
        if(f.showOpenDialog(null)!=JFileChooser.APPROVE_OPTION) throw new IllegalStateException("Anulowano");
        return f.getSelectedFile().toPath().toAbsolutePath();
    }
    static Path locate() throws Exception {
        List<Path> paths=new ArrayList<>();
        for(String env:List.of("ANDROID_HOME","ANDROID_SDK_ROOT")) {
            String s=System.getenv(env);
            if(s!=null&&!s.isBlank()) paths.add(Path.of(s));
        }
        if(WIN && System.getenv("LOCALAPPDATA")!=null) paths.add(Path.of(System.getenv("LOCALAPPDATA"),"Android","Sdk"));
        paths.add(Path.of(System.getProperty("user.home"),"Android","Sdk"));
        for(Path sdk:paths) {
            Path root=sdk.resolve("build-tools");
            if(!Files.isDirectory(root)) continue;
            try(var list=Files.list(root)) {
                var tools=list.filter(d->d.getFileName().toString().matches("(3[56]|[4-9][0-9]|3[789])\\.[0-9]+\\.[0-9]+"))
                    .filter(d->Files.isRegularFile(d.resolve("lib/apksigner.jar")) && Files.isRegularFile(d.resolve("zipalign"+EXE)))
                    .max(Comparator.comparing(d->Runtime.Version.parse(d.getFileName().toString().replaceAll("(\\.0)+$",""))));
                if(tools.isPresent()) return tools.get();
            }
        }
        return picker(true,"Wskaż katalog Android SDK / build-tools / 36.1.0 lub nowszy");
    }
    static void run(String... command) throws Exception {
        if(new ProcessBuilder(command).inheritIO().start().waitFor()!=0)
            throw new IOException("Narzędzie Android SDK zgłosiło błąd. Sprawdź komunikat wyżej.");
    }
    public static void main(String[] args) throws Exception {
        if(!hash(INPUT).equals(HASH)) throw new IOException("Nieprawidłowa suma APK. Pobierz paczkę ponownie.");
        Path dir=INPUT.getParent().resolve("DO_ITCH"), out=dir.resolve(NAME);
        if(Files.exists(out)) throw new FileAlreadyExistsException("Przenieś poprzedni plik z DO_ITCH przed ponownym podpisaniem.");
        Path tools=locate();
        String jar=tools.resolve("lib/apksigner.jar").toString();
        String align=tools.resolve("zipalign"+EXE).toString();
        run(align,"-c","-P","16","4",INPUT.toString());
        Path ks=args.length>0?Path.of(args[0]).toAbsolutePath():picker(false,"Wybierz własny plik klucza .jks / .keystore / .p12");
        if(!Files.isRegularFile(ks)) throw new IOException("Brak pliku klucza.");
        String alias=args.length>1?args[1]:JOptionPane.showInputDialog(null,"Alias klucza (zostaw puste, jeśli w pliku jest jeden klucz)","Podpis APK",JOptionPane.QUESTION_MESSAGE);
        if(alias==null) throw new IllegalStateException("Anulowano");
        Path tmp=Files.createTempDirectory(INPUT.getParent(),".podpis-");
        Path apk=tmp.resolve(NAME);
        try {
            var cmd=new ArrayList<>(List.of(JAVA.toString(),"-jar",jar,"sign","--ks",ks.toString()));
            if(!alias.isBlank()) cmd.addAll(List.of("--ks-key-alias",alias.strip()));
            cmd.addAll(List.of("--v2-signing-enabled","true","--v3-signing-enabled","true","--v4-signing-enabled","false","--out",apk.toString(),INPUT.toString()));
            System.out.println("Wpisz hasło w tym oknie i naciśnij Enter. Podczas pisania znaki mogą być niewidoczne.");
            run(cmd.toArray(String[]::new));
            run(JAVA.toString(),"-jar",jar,"verify","--verbose","--print-certs",apk.toString());
            run(align,"-c","-P","16","4",apk.toString());
            String digest=hash(apk);
            Files.createDirectories(dir);
            Files.move(apk,out);
            System.out.println("Na itch.io wgraj wyłącznie "+out);
            System.out.println("SHA-256  "+digest);
        } finally {
            Files.deleteIfExists(apk);
            Files.deleteIfExists(tmp);
        }
    }
}
