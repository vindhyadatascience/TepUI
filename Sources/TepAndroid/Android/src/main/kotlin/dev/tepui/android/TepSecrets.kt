package dev.tepui.android

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.AtomicFile
import java.io.File
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * Keeps one secret of the app for the `Security` module: in a file, encrypted with a key that Android's Keystore makes and
 * never gives out. The file stays out of backups, as no other device has the key. Called from any thread, one call at a time.
 */
internal object TepSecrets {
    private const val ALIAS = "dev.tepui.secrets"
    private const val CIPHER = "AES/GCM/NoPadding"

    private fun file(context: Context) = AtomicFile(File(context.noBackupFilesDir, "dev.tepui.secrets"))
    private fun key(): SecretKey? = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }.getKey(ALIAS, null) as SecretKey?

    private fun newKey(): SecretKey = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, "AndroidKeyStore").run {
        init(
            KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                .setBlockModes(KeyProperties.BLOCK_MODE_GCM).setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE).build(),
        )
        generateKey()
    }

    /** `null` if there is none. Throws if there is one that can't be read now. */
    fun read(context: Context): ByteArray? {
        val file = file(context)
        if (!file.baseFile.exists()) return null
        val key = key() ?: return null // Nobody can read it any more.
        val bytes = file.readFully()
        val cipher = Cipher.getInstance(CIPHER)
        cipher.init(Cipher.DECRYPT_MODE, key, GCMParameterSpec(128, bytes, 1, bytes[0].toInt()))
        val start = 1 + bytes[0]
        return cipher.doFinal(bytes, start, bytes.size - start)
    }

    fun write(context: Context, secret: ByteArray?) {
        val file = file(context)
        if (secret == null) return file.delete()
        val cipher = Cipher.getInstance(CIPHER)
        cipher.init(Cipher.ENCRYPT_MODE, key() ?: newKey())
        val bytes = byteArrayOf(cipher.iv.size.toByte()) + cipher.iv + cipher.doFinal(secret)
        val stream = file.startWrite()
        try {
            stream.write(bytes)
            file.finishWrite(stream)
        } catch (error: java.io.IOException) {
            file.failWrite(stream)
            throw error
        }
    }
}
