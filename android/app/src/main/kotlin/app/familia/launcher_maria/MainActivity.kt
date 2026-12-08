package app.familia.launcher_maria

import android.content.Intent
import android.content.pm.ResolveInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "launcher_maria/apps"
    private val worker = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // Icon decoding is slow on this box: do it off the UI thread.
                    "listApps" -> worker.execute {
                        val apps = try { listApps() } catch (e: Exception) { null }
                        runOnUiThread {
                            if (apps != null) result.success(apps)
                            else result.error("LIST_FAILED", "Could not list apps", null)
                        }
                    }
                    "launchApp" -> {
                        val pkg = call.argument<String>("package")
                        result.success(pkg != null && launchApp(pkg))
                    }
                    "openSettings" -> {
                        result.success(startSafely(Intent(android.provider.Settings.ACTION_SETTINGS)))
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * Every launchable app except this launcher. TV apps (LEANBACK_LAUNCHER) come
     * with their 16:9 banner and `tv = true`; phone-style apps (LAUNCHER only) with
     * just their icon and `tv = false`.
     */
    private fun listApps(): List<Map<String, Any?>> {
        val pm = packageManager
        fun query(category: String) = pm.queryIntentActivities(
            Intent(Intent.ACTION_MAIN).addCategory(category), 0,
        ).filter { it.activityInfo.packageName != packageName }

        val tv = query(Intent.CATEGORY_LEANBACK_LAUNCHER).distinctBy { it.activityInfo.packageName }
        val tvPackages = tv.map { it.activityInfo.packageName }.toSet()
        val other = query(Intent.CATEGORY_LAUNCHER)
            .filter { it.activityInfo.packageName !in tvPackages }
            .distinctBy { it.activityInfo.packageName }

        fun describe(info: ResolveInfo, isTv: Boolean): Map<String, Any?> {
            val ai = info.activityInfo
            val banner: Drawable? =
                if (isTv) ai.loadBanner(pm) ?: ai.applicationInfo.loadBanner(pm) else null
            return mapOf(
                "package" to ai.packageName,
                "label" to info.loadLabel(pm).toString(),
                "tv" to isTv,
                "banner" to banner?.let { toPng(it, 320, 180) },
                "icon" to toPng(info.loadIcon(pm), 192, 192),
            )
        }

        return (tv.map { describe(it, true) } + other.map { describe(it, false) })
            .sortedBy { (it["label"] as String).lowercase() }
    }

    private fun launchApp(pkg: String): Boolean {
        val pm = packageManager
        val intent = pm.getLeanbackLaunchIntentForPackage(pkg) ?: pm.getLaunchIntentForPackage(pkg)
        return intent != null && startSafely(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }

    private fun startSafely(intent: Intent): Boolean = try {
        startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        true
    } catch (e: Exception) {
        false
    }

    private fun toPng(drawable: Drawable, width: Int, height: Int): ByteArray {
        val bitmap = if (drawable is BitmapDrawable && drawable.bitmap != null) {
            Bitmap.createScaledBitmap(drawable.bitmap, width, height, true)
        } else {
            Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888).also {
                val canvas = Canvas(it)
                drawable.setBounds(0, 0, width, height)
                drawable.draw(canvas)
            }
        }
        return ByteArrayOutputStream().use { out ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
            out.toByteArray()
        }
    }

    // Home screen must never close: Back does nothing here.
    @Deprecated("Deprecated in Java")
    override fun onBackPressed() {}

    override fun onDestroy() {
        worker.shutdown()
        super.onDestroy()
    }

}
