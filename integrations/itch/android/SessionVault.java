package game.bagaboo.itch;

import android.security.keystore.KeyGenParameterSpec;
import android.security.keystore.KeyProperties;
import java.nio.charset.StandardCharsets;
import java.security.KeyStore;
import java.util.Arrays;
import java.util.Base64;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import javax.crypto.Cipher;
import javax.crypto.KeyGenerator;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;

/** One running request. Only the authenticated ciphertext goes to user storage. */
public final class SessionVault {
    static final String ALIAS = "BagaBooUltimate.itch.session.v1";
    static final String PROVIDER = "AndroidKeyStore";
    private static final ExecutorService queue = Executors.newSingleThreadExecutor();
    private static long serial;
    private static String result = "";
    private SessionVault() {}

    public static synchronized void submit(String op, String value) {
        final long id = ++serial;
        result = "";
        queue.execute(() -> {
            String reply;
            try {
                KeyStore store = KeyStore.getInstance(PROVIDER);
                store.load(null);
                if (op.equals("forget")) {
                    store.deleteEntry(ALIAS);
                    reply = "+";
                } else {
                    SecretKey key = (SecretKey) store.getKey(ALIAS, null);
                    if (key == null && op.equals("seal")) {
                        KeyGenerator gen = KeyGenerator.getInstance("AES", PROVIDER);
                        gen.init(new KeyGenParameterSpec.Builder(ALIAS,
                                KeyProperties.PURPOSE_ENCRYPT | KeyProperties.PURPOSE_DECRYPT)
                                .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                                .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                                .setKeySize(256).build());
                        key = gen.generateKey();
                    }
                    reply = "+" + transform(op, value, key);
                }
            } catch (Exception e) {
                reply = "-";
            }
            synchronized (SessionVault.class) {
                if (serial == id) result = reply;
            }
        });
    }

    public static synchronized String poll() {
        String reply = result;
        result = "";
        return reply;
    }

    public static synchronized void cancel() {
        serial++;
        result = "";
    }

    static String transform(String op, String value, SecretKey key) throws Exception {
        if (value.isEmpty() || value.length() > 16384) throw new IllegalArgumentException();
        Cipher c = Cipher.getInstance("AES/GCM/NoPadding");
        byte[] aad = ALIAS.getBytes(StandardCharsets.UTF_8);
        if (op.equals("seal")) {
            c.init(Cipher.ENCRYPT_MODE, key);
            c.updateAAD(aad);
            byte[] iv = c.getIV();
            if (iv.length != 12) throw new IllegalArgumentException();
            byte[] data = c.doFinal(value.getBytes(StandardCharsets.UTF_8));
            byte[] joined = Arrays.copyOf(iv, 12 + data.length);
            System.arraycopy(data, 0, joined, 12, data.length);
            return Base64.getEncoder().encodeToString(joined);
        }
        if (!op.equals("open")) throw new IllegalArgumentException();
        byte[] data = Base64.getDecoder().decode(value);
        if (data.length < 29) throw new IllegalArgumentException();
        c.init(Cipher.DECRYPT_MODE, key, new GCMParameterSpec(128, data, 0, 12));
        c.updateAAD(aad);
        return new String(c.doFinal(data, 12, data.length - 12), StandardCharsets.UTF_8);
    }
}
