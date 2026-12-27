package game.bagaboo.itch;

import javax.crypto.KeyGenerator;
import javax.crypto.SecretKey;
import javax.crypto.AEADBadTagException;
import java.util.Base64;

public final class SessionVaultTest {
    public static void main(String[] args) throws Exception {
        KeyGenerator g=KeyGenerator.getInstance("AES");
        g.init(256);
        SecretKey key=g.generateKey();
        String test="synthetic-only-83";
        String box=SessionVault.transform("seal",test,key);
        assert !box.contains(test);
        assert !SessionVault.transform("seal",test,key).equals(box);
        assert SessionVault.transform("open",box,key).equals(test);
        byte[] raw=Base64.getDecoder().decode(box);
        raw[raw.length-2]^=1;
        try {
            SessionVault.transform("open",Base64.getEncoder().encodeToString(raw),key);
            throw new AssertionError();
        } catch(AEADBadTagException expected) {}
        try {
            SessionVault.transform("open",box,g.generateKey());
            throw new AssertionError();
        } catch(AEADBadTagException expected) {}
        System.out.println("Vault83 JVM 5/5");
    }
}
