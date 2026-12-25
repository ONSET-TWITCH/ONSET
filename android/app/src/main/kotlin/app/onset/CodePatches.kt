package app.onset

import android.content.Context
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayInputStream
import java.io.File
import java.security.cert.Certificate
import java.security.cert.CertificateFactory
import java.util.concurrent.Executors
import java.util.jar.JarFile

object CodePatches {
    private const val BUILD = "build"
    private const val READY = "ready"
    private const val REJECTED = "rejected"
    private const val ATTEMPTS = "attempts"
    private const val MAX_FAILED_STARTS = 2

    private var chosen = false
    private var running = 0

    fun load(context: Context): File? {
        if (!chosen) {
            chosen = true
            running = runCatching { choose(context) }.getOrDefault(0)
        }
        return if (running == 0) null else file(context, running)
    }

    private fun choose(context: Context): Int {
        val prefs = prefs(context)
        val ready = prefs.getInt(READY, 0)
        if (ready == 0 || !file(context, ready).isFile) return 0
        if (prefs.getInt(ATTEMPTS, 0) < MAX_FAILED_STARTS) return ready
        prefs.edit().putInt(REJECTED, ready).remove(READY).remove(ATTEMPTS).commit()
        return 0
    }

    fun beginLaunch(context: Context) {
        load(context)
        val prefs = prefs(context)
        if (running == 0 || running != prefs.getInt(READY, 0)) return
        prefs.edit().putInt(ATTEMPTS, prefs.getInt(ATTEMPTS, 0) + 1).commit()
    }

    fun started(context: Context) {
        prefs(context).edit().remove(ATTEMPTS).apply()
    }

    fun state(context: Context): Map<String, Int> {
        val prefs = prefs(context)
        val ready = prefs.getInt(READY, 0)
        val kept = setOf(file(context, ready), file(context, running))
        directory(context).listFiles()?.filterNot(kept::contains)?.forEach(File::delete)
        return mapOf(READY to ready, REJECTED to prefs.getInt(REJECTED, 0))
    }

    fun clear(context: Context) {
        prefs(context).edit().remove(READY).remove(ATTEMPTS).commit()
    }

    fun install(context: Context, jar: File, number: Int) {
        val target = file(context, number)
        val part = File("${target.path}.part")
        try {
            directory(context).mkdirs()
            JarFile(jar, true).use { signed ->
                val entry = signed.getJarEntry("${build(context)}-$number/libapp.so")
                requireNotNull(entry) { "not a patch of this build" }
                signed.getInputStream(entry).use { source ->
                    part.outputStream().use { copy ->
                        source.copyTo(copy)
                        copy.fd.sync()
                    }
                }
                val signer = entry.codeSigners?.singleOrNull()
                    ?.signerCertPath?.certificates?.firstOrNull()
                require(signer != null && signer in ownCertificates(context)) {
                    "not signed by the key of this app"
                }
            }
            check(part.setReadOnly() && part.renameTo(target)) { "patch not saved" }
            prefs(context).edit().putInt(READY, number).remove(ATTEMPTS).commit()
        } finally {
            part.delete()
            jar.delete()
        }
    }

    private fun directory(context: Context) = File(context.filesDir, "patches")

    private fun file(context: Context, number: Int) =
        File(directory(context), "${build(context)}-$number.so")

    private fun prefs(context: Context): SharedPreferences {
        val prefs = context.getSharedPreferences("onset_patches", Context.MODE_PRIVATE)
        val build = build(context)
        if (prefs.getInt(BUILD, 0) != build) {
            prefs.edit().clear().putInt(BUILD, build).commit()
        }
        return prefs
    }

    @Suppress("DEPRECATION")
    private fun build(context: Context): Int =
        context.packageManager.getPackageInfo(context.packageName, 0).versionCode

    @Suppress("DEPRECATION")
    private fun ownCertificates(context: Context): List<Certificate> {
        val signatures = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            context.packageManager
                .getPackageInfo(context.packageName, PackageManager.GET_SIGNING_CERTIFICATES)
                .signingInfo?.apkContentsSigners
        } else {
            context.packageManager
                .getPackageInfo(context.packageName, PackageManager.GET_SIGNATURES)
                .signatures
        }
        val x509 = CertificateFactory.getInstance("X.509")
        return signatures.orEmpty().map {
            x509.generateCertificate(ByteArrayInputStream(it.toByteArray()))
        }
    }
}

class PatchBridge(private val context: Context, messenger: BinaryMessenger) {
    private val io = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    init {
        MethodChannel(messenger, "onset/patches").setMethodCallHandler { call, result ->
            val work: () -> Any? = when (call.method) {
                "state" -> { -> CodePatches.state(context) }
                "started" -> { -> CodePatches.started(context) }
                "clear" -> { -> CodePatches.clear(context) }
                "install" -> {
                    val path = call.argument<String>("path")
                    val number = call.argument<Int>("number")
                    if (path == null || number == null) {
                        return@setMethodCallHandler result.error("patch_refused", null, null)
                    }
                    { -> CodePatches.install(context, File(path), number) }
                }
                else -> return@setMethodCallHandler result.notImplemented()
            }
            io.execute {
                val outcome = runCatching(work)
                main.post {
                    outcome.fold(
                        { result.success(it.takeUnless { value -> value == Unit }) },
                        { result.error("patch_refused", it.message, null) },
                    )
                }
            }
        }
    }
}
