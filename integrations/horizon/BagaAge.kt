package game.bagaboo.horizon

import android.content.pm.PackageManager
import horizon.core.android.driver.coroutines.HorizonServiceConnection
import horizon.platform.useragecategory.UserAgeCategory
import kotlinx.coroutines.*
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.SignalInfo
import org.godotengine.godot.plugin.UsedByGodot
import org.json.JSONObject

/** Optional Godot Android v2 plugin. No login, identifiers, audio or telemetry here. */
class BagaAge(godot: Godot) : GodotPlugin(godot) {
    private val worker = CoroutineScope(SupervisorJob() + Dispatchers.Main.immediate)
    private var current: Job? = null
    private var connected = false

    override fun getPluginName() = "BagaAge"
    override fun getPluginSignals() = setOf(
        SignalInfo("age_result", Integer::class.java, String::class.java, String::class.java)
    )

    @UsedByGodot
    fun request_age(serial: Int) {
        worker.launch {
            current?.cancel()
            current = worker.launch {
                val data = try {
                    withTimeoutOrNull(5000L) {
                        val ctx = activity?.applicationContext ?: return@withTimeoutOrNull null
                        val info = ctx.packageManager.getApplicationInfo(ctx.packageName, PackageManager.GET_META_DATA)
                        val appId = info.metaData?.getString("bagaboo.horizon.application") ?: return@withTimeoutOrNull null
                        if (!appId.matches(Regex("[0-9]{5,32}"))) return@withTimeoutOrNull null
                        if (!connected) {
                            HorizonServiceConnection.connect(appId, ctx)
                            connected = true
                        }
                        val response = UserAgeCategory().get()
                        val detail = JSONObject(response.json).optString("detailed_age_category", "")
                        Pair(response.ageCategory.name, detail)
                    }
                } catch (e: CancellationException) {
                    throw e
                } catch (_: Exception) {
                    connected = false
                    null
                }
                ensureActive()
                emitSignal("age_result", serial, data?.first ?: "UNKNOWN", data?.second ?: "")
            }
        }
    }

    override fun onMainPause() {
        current?.cancel()
        super.onMainPause()
    }
    override fun onMainDestroy() {
        worker.cancel()
        super.onMainDestroy()
    }
}
