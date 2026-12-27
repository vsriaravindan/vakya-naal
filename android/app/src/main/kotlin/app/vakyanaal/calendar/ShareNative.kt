package app.vakyanaal.calendar

import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.pdf.PdfDocument
import androidx.core.content.FileProvider
import java.io.File
import java.io.FileOutputStream
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/** Shares rendered cards/backups through Android's share sheet. */
object ShareNative {
    private fun shareFile(ctx: Context, file: File, mime: String, title: String): String {
        val uri = FileProvider.getUriForFile(ctx, "${ctx.packageName}.fileprovider", file)
        val send = Intent(Intent.ACTION_SEND).apply {
            type = mime
            putExtra(Intent.EXTRA_STREAM, uri)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        val chooser = Intent.createChooser(send, title).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        ctx.startActivity(chooser)
        return if (mime == "application/pdf") "Shared PDF" else "Shared"
    }

    fun shareCard(ctx: Context, path: String, asPdf: Boolean): String {
        return try {
            val src = File(path)
            if (!src.exists()) return "Could not open card"
            if (!asPdf) return shareFile(ctx, src, "image/png", "Share Vakya Naal card")
            val bmp: Bitmap = BitmapFactory.decodeFile(src.absolutePath) ?: return "Could not read card"
            val doc = PdfDocument()
            val pageW = 595
            val pageH = 842
            val page = doc.startPage(PdfDocument.PageInfo.Builder(pageW, pageH, 1).create())
            val canvas: Canvas = page.canvas
            canvas.drawColor(Color.WHITE)
            val margin = 24f
            val availW = pageW - margin * 2
            val availH = pageH - margin * 2
            val scale = minOf(availW / bmp.width, availH / bmp.height)
            val w = bmp.width * scale
            val h = bmp.height * scale
            val left = (pageW - w) / 2f
            val top = margin
            canvas.drawBitmap(bmp, null, android.graphics.RectF(left, top, left + w, top + h), Paint(Paint.FILTER_BITMAP_FLAG))
            doc.finishPage(page)
            val dir = File(ctx.filesDir, "share").apply { mkdirs() }
            val name = src.nameWithoutExtension + ".pdf"
            val out = File(dir, name)
            FileOutputStream(out).use { doc.writeTo(it) }
            doc.close()
            shareFile(ctx, out, "application/pdf", "Share PDF")
        } catch (t: Throwable) {
            "Could not share: ${t.message}"
        }
    }

    fun exportBackup(ctx: Context, json: String): String {
        return try {
            val dir = File(ctx.filesDir, "backup").apply { mkdirs() }
            val stamp = SimpleDateFormat("yyyyMMdd-HHmm", Locale.US).format(Date())
            val f = File(dir, "vakyanaal-backup-$stamp.json")
            f.writeText(json)
            shareFile(ctx, f, "application/json", "Back up Vakya Naal data")
        } catch (t: Throwable) {
            "Could not export backup: ${t.message}"
        }
    }
}
