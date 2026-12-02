package com.example.wall_o_pay

import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.drawable.Icon
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.InputStream
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicLong
import java.util.concurrent.atomic.AtomicReference

class MainActivity : FlutterFragmentActivity() {
    companion object {
        private const val MAX_SHARED_IMAGE_BYTES = 10L * 1024L * 1024L // 10 MB
        private const val MAX_SHARED_TEXT_CHARS = 4096
        private const val MAX_PENDING_STAGED_FILES = 3
        private const val SHARE_READ_TIMEOUT_MS = 5_000L
        private const val PENDING_STAGED_DIR_NAME = "pending_shared_receipts"
    }

    private val CHANNEL = "com.example.wall_o_pay/notifications"
    private val SHARE_CHANNEL = "com.example.wall_o_pay/share"

    private val mainHandler = Handler(Looper.getMainLooper())
    private val shareExecutor = Executors.newSingleThreadExecutor()
    private val timeoutExecutor = Executors.newSingleThreadScheduledExecutor()
    private val shareSeq = AtomicLong(0)

    private var latestSharedData: Map<String, Any?>? = null
    private var shareChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setupQuickShortcuts()
        if (savedInstanceState == null) {
            handleSendIntent(intent, deliverToFlutter = false)
        }
    }

    override fun onDestroy() {
        shareExecutor.shutdownNow()
        timeoutExecutor.shutdownNow()
        super.onDestroy()
    }

    private fun setupQuickShortcuts() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N_MR1) return
        try {
            val shortcutManager = getSystemService(ShortcutManager::class.java) ?: return
            val icon = Icon.createWithResource(this, R.mipmap.ic_launcher)

            val expenseShortcut = ShortcutInfo.Builder(this, "add_expense")
                .setShortLabel(getString(R.string.shortcut_expense_short))
                .setLongLabel(getString(R.string.shortcut_expense_long))
                .setIcon(icon)
                .setRank(0)
                .setIntent(
                    Intent(this, MainActivity::class.java).apply {
                        action = "com.example.wall_o_pay.SHORTCUT_EXPENSE"
                        addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                    }
                )
                .build()

            val incomeShortcut = ShortcutInfo.Builder(this, "add_income")
                .setShortLabel(getString(R.string.shortcut_income_short))
                .setLongLabel(getString(R.string.shortcut_income_long))
                .setIcon(icon)
                .setRank(1)
                .setIntent(
                    Intent(this, MainActivity::class.java).apply {
                        action = "com.example.wall_o_pay.SHORTCUT_INCOME"
                        addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                    }
                )
                .build()

            val transferShortcut = ShortcutInfo.Builder(this, "transfer_funds")
                .setShortLabel(getString(R.string.shortcut_transfer_short))
                .setLongLabel(getString(R.string.shortcut_transfer_long))
                .setIcon(icon)
                .setRank(2)
                .setIntent(
                    Intent(this, MainActivity::class.java).apply {
                        action = "com.example.wall_o_pay.SHORTCUT_TRANSFER"
                        addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP)
                    }
                )
                .build()

            shortcutManager.dynamicShortcuts = listOf(expenseShortcut, incomeShortcut, transferShortcut)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleSendIntent(intent, deliverToFlutter = true)
    }

    private fun deliverPayloadToFlutter(payload: Map<String, Any?>) {
        val channel = shareChannel ?: return
        channel.invokeMethod("onShareReceived", payload, object : MethodChannel.Result {
            override fun success(result: Any?) {
                if (result == true && latestSharedData === payload) {
                    latestSharedData = null
                }
            }

            override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {}

            override fun notImplemented() {}
        })
    }

    private fun replaceLatestSharedData(payload: Map<String, Any?>, deliverToFlutter: Boolean) {
        val previousPath = latestSharedData?.get("imagePath") as? String
        val nextPath = payload["imagePath"] as? String
        if (previousPath != null && previousPath != nextPath) {
            deleteStagedFileIfManaged(previousPath)
        }
        latestSharedData = payload
        if (deliverToFlutter) {
            deliverPayloadToFlutter(payload)
        }
    }

    private fun deleteStagedFileIfManaged(path: String) {
        try {
            val stagedDir = File(cacheDir, PENDING_STAGED_DIR_NAME).canonicalFile
            val target = File(path).canonicalFile
            if (target.parentFile == stagedDir && target.exists()) {
                target.delete()
            }
        } catch (_: Exception) {}
    }

    private fun prunePendingStagedDir(stagedDir: File) {
        try {
            val files = stagedDir.listFiles()?.filter { it.isFile }?.sortedBy { it.lastModified() } ?: return
            val excess = files.size - MAX_PENDING_STAGED_FILES
            if (excess > 0) {
                for (i in 0 until excess) {
                    files[i].delete()
                }
            }
        } catch (_: Exception) {}
    }

    private fun isValidImageMagicBytes(header: ByteArray, length: Int): Boolean {
        if (length < 3) return false
        // JPEG: FF D8 FF
        if (header[0] == 0xFF.toByte() && header[1] == 0xD8.toByte() && header[2] == 0xFF.toByte()) {
            return true
        }
        // PNG: 89 50 4E 47 0D 0A 1A 0A
        if (length >= 8 &&
            header[0] == 0x89.toByte() &&
            header[1] == 0x50.toByte() &&
            header[2] == 0x4E.toByte() &&
            header[3] == 0x47.toByte() &&
            header[4] == 0x0D.toByte() &&
            header[5] == 0x0A.toByte() &&
            header[6] == 0x1A.toByte() &&
            header[7] == 0x0A.toByte()
        ) {
            return true
        }
        // GIF: GIF87a / GIF89a
        if (length >= 6 &&
            header[0] == 'G'.code.toByte() &&
            header[1] == 'I'.code.toByte() &&
            header[2] == 'F'.code.toByte() &&
            header[3] == '8'.code.toByte() &&
            (header[4] == '7'.code.toByte() || header[4] == '9'.code.toByte()) &&
            header[5] == 'a'.code.toByte()
        ) {
            return true
        }
        // WebP: RIFF....WEBP
        if (length >= 12 &&
            header[0] == 'R'.code.toByte() &&
            header[1] == 'I'.code.toByte() &&
            header[2] == 'F'.code.toByte() &&
            header[3] == 'F'.code.toByte() &&
            header[8] == 'W'.code.toByte() &&
            header[9] == 'E'.code.toByte() &&
            header[10] == 'B'.code.toByte() &&
            header[11] == 'P'.code.toByte()
        ) {
            return true
        }
        // BMP: BM
        if (header[0] == 'B'.code.toByte() && header[1] == 'M'.code.toByte()) {
            return true
        }
        // HEIF / HEIC / AVIF: ....ftyp
        if (length >= 12 &&
            header[4] == 'f'.code.toByte() &&
            header[5] == 't'.code.toByte() &&
            header[6] == 'y'.code.toByte() &&
            header[7] == 'p'.code.toByte()
        ) {
            return true
        }
        return false
    }

    private fun copySharedImageOffUiThread(uri: Uri, seq: Long): String? {
        val stagedDir = File(cacheDir, PENDING_STAGED_DIR_NAME).apply { mkdirs() }
        prunePendingStagedDir(stagedDir)
        val file = File(stagedDir, "pending_receipt_${System.currentTimeMillis()}_$seq.jpg")
        val activeStream = AtomicReference<InputStream?>(null)
        var timedOut = false

        val timeoutTask = timeoutExecutor.schedule({
            timedOut = true
            try {
                activeStream.get()?.close()
            } catch (_: Exception) {}
        }, SHARE_READ_TIMEOUT_MS, TimeUnit.MILLISECONDS)

        try {
            val stream = contentResolver.openInputStream(uri) ?: return null
            activeStream.set(stream)
            val deadline = SystemClock.elapsedRealtime() + SHARE_READ_TIMEOUT_MS
            var totalCopied = 0L
            var exceeded = false
            var invalidMagic = false
            val header = ByteArray(12)
            var headerLen = 0
            var magicChecked = false

            stream.use { input ->
                file.outputStream().use { output ->
                    val buffer = ByteArray(8192)
                    var read: Int
                    while (input.read(buffer).also { read = it } != -1) {
                        if (timedOut || SystemClock.elapsedRealtime() > deadline) {
                            exceeded = true
                            break
                        }
                        if (headerLen < header.size) {
                            val toCopy = minOf(read, header.size - headerLen)
                            System.arraycopy(buffer, 0, header, headerLen, toCopy)
                            headerLen += toCopy
                            if (!magicChecked && headerLen >= 12) {
                                magicChecked = true
                                if (!isValidImageMagicBytes(header, headerLen)) {
                                    invalidMagic = true
                                    break
                                }
                            }
                        }
                        totalCopied += read
                        if (totalCopied > MAX_SHARED_IMAGE_BYTES) {
                            exceeded = true
                            break
                        }
                        output.write(buffer, 0, read)
                    }
                }
            }

            if (!magicChecked && !exceeded && !timedOut) {
                invalidMagic = !isValidImageMagicBytes(header, headerLen)
            }

            if (exceeded || timedOut || invalidMagic || !file.exists() || file.length() <= 0L) {
                file.delete()
                return null
            }

            prunePendingStagedDir(stagedDir)
            return file.absolutePath
        } catch (_: Exception) {
            file.delete()
            return null
        } finally {
            timeoutTask.cancel(false)
            activeStream.set(null)
        }
    }

    private fun handleSendIntent(intent: Intent?, deliverToFlutter: Boolean): Boolean {
        if (intent == null) return false
        if ((intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY) != 0) {
            return false
        }
        when (intent.action) {
            "com.example.wall_o_pay.SHORTCUT_EXPENSE" -> {
                shareSeq.incrementAndGet()
                replaceLatestSharedData(mapOf("shortcutType" to "expense"), deliverToFlutter)
                intent.action = null
                return true
            }
            "com.example.wall_o_pay.SHORTCUT_INCOME" -> {
                shareSeq.incrementAndGet()
                replaceLatestSharedData(mapOf("shortcutType" to "income"), deliverToFlutter)
                intent.action = null
                return true
            }
            "com.example.wall_o_pay.SHORTCUT_TRANSFER" -> {
                shareSeq.incrementAndGet()
                replaceLatestSharedData(mapOf("shortcutType" to "transfer"), deliverToFlutter)
                intent.action = null
                return true
            }
        }
        if (intent.action != Intent.ACTION_SEND) return false

        val type = intent.type ?: return false
        val rawText = intent.getStringExtra(Intent.EXTRA_TEXT)
            ?: intent.getStringExtra(Intent.EXTRA_SUBJECT)
        val boundedText = rawText
            ?.takeIf { it.isNotBlank() }
            ?.let { if (it.length > MAX_SHARED_TEXT_CHARS) it.substring(0, MAX_SHARED_TEXT_CHARS) else it }

        val uri = if (type.startsWith("image/")) {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
            } else {
                @Suppress("DEPRECATION")
                intent.getParcelableExtra<Uri>(Intent.EXTRA_STREAM)
            }
        } else {
            null
        }

        if (uri != null && isSafeExternalImageUri(uri)) {
            val seq = shareSeq.incrementAndGet()
            intent.action = null
            shareExecutor.execute {
                val stagedPath = copySharedImageOffUiThread(uri, seq)
                val map = mutableMapOf<String, Any?>()
                if (stagedPath != null) {
                    map["imagePath"] = stagedPath
                }
                if (boundedText != null) {
                    map["text"] = boundedText
                }
                mainHandler.post {
                    if (isDestroyed || isFinishing || seq != shareSeq.get()) {
                        if (stagedPath != null) deleteStagedFileIfManaged(stagedPath)
                        return@post
                    }
                    if (map.isNotEmpty()) {
                        replaceLatestSharedData(map, deliverToFlutter)
                    }
                }
            }
            return true
        }

        if (boundedText != null) {
            shareSeq.incrementAndGet()
            replaceLatestSharedData(mapOf("text" to boundedText), deliverToFlutter)
            intent.action = null
            return true
        }
        return false
    }

    private fun isSafeExternalImageUri(uri: Uri): Boolean {
        val scheme = uri.scheme?.lowercase() ?: return false
        // Only allow external content:// providers; reject file:// and all other schemes.
        if (scheme != "content") return false
        val authority = uri.authority?.lowercase()?.takeIf { it.isNotBlank() } ?: return false
        val selfPkg = packageName.lowercase()
        if (authority == selfPkg || authority.startsWith("$selfPkg.")) {
            return false
        }
        return try {
            val provider = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                packageManager.resolveContentProvider(
                    authority,
                    PackageManager.ComponentInfoFlags.of(0)
                )
            } else {
                @Suppress("DEPRECATION")
                packageManager.resolveContentProvider(authority, 0)
            }
            provider == null || !provider.packageName.equals(packageName, ignoreCase = true)
        } catch (_: Exception) {
            false
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Channel untuk Share Intent (Struk / Transaksi dari aplikasi lain)
        shareChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SHARE_CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "consumeSharedData" -> {
                        val data = latestSharedData
                        latestSharedData = null
                        result.success(data)
                    }
                    "getSharedData" -> {
                        result.success(latestSharedData)
                    }
                    "clearSharedData" -> {
                        val previousPath = latestSharedData?.get("imagePath") as? String
                        if (previousPath != null) {
                            deleteStagedFileIfManaged(previousPath)
                        }
                        latestSharedData = null
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
        }

        // Channel untuk Sistem / Utilitas Aplikasi
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "openAppSettings" -> {
                    val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                        data = Uri.fromParts("package", packageName, null)
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    startActivity(intent)
                    result.success(true)
                }
                "openUrl" -> {
                    val url = call.argument<String>("url")?.trim()
                    val parsed = if (!url.isNullOrEmpty()) Uri.parse(url) else null
                    if (parsed != null &&
                        parsed.scheme?.lowercase() == "https" &&
                        !parsed.host.isNullOrBlank()
                    ) {
                        try {
                            val intent = Intent(Intent.ACTION_VIEW, parsed).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("OPEN_URL_FAILED", e.message, null)
                        }
                    } else {
                        result.error("INVALID_URL", "URL must be a valid HTTPS URL", null)
                    }
                }
                "setSecureScreen" -> {
                    val secure = call.argument<Boolean>("secure") ?: false
                    if (secure) {
                        window.setFlags(
                            WindowManager.LayoutParams.FLAG_SECURE,
                            WindowManager.LayoutParams.FLAG_SECURE
                        )
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    }
                    result.success(true)
                }
                "getAppVersion" -> {
                    try {
                        val pInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            packageManager.getPackageInfo(packageName, android.content.pm.PackageManager.PackageInfoFlags.of(0))
                        } else {
                            @Suppress("DEPRECATION")
                            packageManager.getPackageInfo(packageName, 0)
                        }
                        result.success(pInfo.versionName)
                    } catch (e: Exception) {
                        result.error("VERSION_ERROR", e.message, null)
                    }
                }
                "getSupportedAbis" -> {
                    result.success(Build.SUPPORTED_ABIS.toList())
                }
                "getElapsedRealtimeMs" -> {
                    result.success(android.os.SystemClock.elapsedRealtime())
                }
                else -> result.notImplemented()
            }
        }
    }
}
