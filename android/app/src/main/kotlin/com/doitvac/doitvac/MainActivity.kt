package com.doitvac.doitvac

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    // Имена = activity-alias в манифесте, первый включён по умолчанию.
    private val icons = listOf(
        "sisyphus", "staircase", "mountain_path", "ball_track", "climber", "growth_circle"
    )
    private var pending: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "doitvac/icon")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "get" -> result.success(pending ?: current())
                    "set" -> {
                        val id = call.arguments as? String
                        if (id != null && id in icons) {
                            pending = id
                            result.success(null)
                        } else {
                            result.error("bad_icon", "Неизвестная иконка: $id", null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    // Меняем только когда приложение свёрнуто: отключение алиаса,
    // через который оно запущено, может закрыть открытое приложение.
    override fun onStop() {
        super.onStop()
        val id = pending ?: return
        pending = null
        if (id == current()) return
        // Сначала включаем новый, чтобы не остаться совсем без иконки.
        setEnabled(id, true)
        icons.filter { it != id }.forEach { setEnabled(it, false) }
    }

    private fun alias(id: String) = ComponentName(packageName, "$packageName.icon.$id")

    private fun current(): String = icons.firstOrNull {
        when (packageManager.getComponentEnabledSetting(alias(it))) {
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED -> true
            PackageManager.COMPONENT_ENABLED_STATE_DEFAULT -> it == icons.first()
            else -> false
        }
    } ?: icons.first()

    private fun setEnabled(id: String, enabled: Boolean) {
        packageManager.setComponentEnabledSetting(
            alias(id),
            if (enabled) PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
            PackageManager.DONT_KILL_APP
        )
    }
}
