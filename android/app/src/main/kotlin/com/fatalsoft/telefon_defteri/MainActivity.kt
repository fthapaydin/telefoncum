package com.fatalsoft.telefon_defteri

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.provider.DocumentsContract
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import kotlin.concurrent.thread

/** Yedek dosyasını kullanıcının seçtiği yere yazar veya oradan okur (O-2, O-3). */
class MainActivity : FlutterActivity() {
    private var sonuc: MethodChannel.Result? = null
    private var yol: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "telraf/dosya")
            .setMethodCallHandler { cagri, s ->
                val niyet = when (cagri.method) {
                    "kaydet" -> Intent(Intent.ACTION_CREATE_DOCUMENT)
                        .putExtra(Intent.EXTRA_TITLE, cagri.argument<String>("ad"))
                    "sec" -> Intent(Intent.ACTION_OPEN_DOCUMENT)
                    else -> return@setMethodCallHandler s.notImplemented()
                }
                // Önceki istek cevapsız kaldıysa vazgeçilmiş sayılır.
                sonuc?.success(false)
                sonuc = s
                yol = cagri.argument("yol")
                niyet.addCategory(Intent.CATEGORY_OPENABLE).type = "application/octet-stream"
                if (cagri.method == "sec") niyet.type = "*/*"
                try {
                    @Suppress("DEPRECATION")
                    startActivityForResult(niyet, if (cagri.method == "kaydet") KAYDET else SEC)
                } catch (e: ActivityNotFoundException) {
                    sonuc = null
                    s.error("dosya", "Dosya ekranı açılamadı", null)
                }
            }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(istek: Int, kod: Int, veri: Intent?) {
        if (istek != KAYDET && istek != SEC) {
            @Suppress("DEPRECATION")
            return super.onActivityResult(istek, kod, veri)
        }
        val s = sonuc ?: return
        sonuc = null
        val uri = veri?.data
        val dosya = yol?.let(::File)
        if (kod != Activity.RESULT_OK || uri == null || dosya == null) return s.success(false)
        thread {
            val hata = try {
                if (istek == KAYDET) yaz(dosya, uri) else oku(uri, dosya)
                null
            } catch (e: IOException) {
                e
            } catch (e: SecurityException) {
                e
            }
            runOnUiThread {
                if (hata == null) s.success(true) else s.error("dosya", hata.message, null)
            }
        }
    }

    private fun yaz(kaynak: File, uri: Uri) {
        try {
            (contentResolver.openOutputStream(uri, "wt") ?: throw IOException("Yer açılamadı"))
                .use { c -> kaynak.inputStream().use { it.copyTo(c) } }
        } catch (e: IOException) {
            // Yarım dosya sağlam yedek sanılmasın.
            try {
                DocumentsContract.deleteDocument(contentResolver, uri)
            } catch (_: Exception) {
            }
            throw e
        }
    }

    private fun oku(uri: Uri, hedef: File) {
        (contentResolver.openInputStream(uri) ?: throw IOException("Dosya açılamadı"))
            .use { g -> hedef.outputStream().use { g.copyTo(it) } }
    }

    private companion object {
        const val KAYDET = 7101
        const val SEC = 7102
    }
}
