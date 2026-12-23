package game.bagaboo.quest

import android.app.Activity
import android.view.WindowManager
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.UsedByGodot

class BagaProbe(godot: Godot) : GodotPlugin(godot) {
    private var loaded=false
    private var ticket=-1
    private external fun start(ctx: Activity,generation: Int,app: String): Boolean
    private external fun next(generation: Int): String
    private external fun clear()
    override fun getPluginName()="BagaProbe"
    override fun onMainResume() {
        super.onMainResume()
        activity?.window?.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
    }
    @Synchronized @UsedByGodot
    fun show_id(generation: Int): Boolean {
        val ctx=activity ?: return false
        if (generation<1 || ticket!=-1) return false
        return try {
            val app=ctx.assets.open("probe.txt").bufferedReader().use { it.readText() }
            if (!app.matches(Regex("[1-9][0-9]{4,31}"))) return false
            if (!loaded) {
                System.loadLibrary("ovrplatformloader")
                System.loadLibrary("bagaprobe")
                loaded=true
            }
            if (!start(ctx,generation,app)) { hide_id(); false }
            else { ticket=generation; true }
        } catch (_: Exception) { hide_id(); false }
          catch (_: LinkageError) { loaded=false; ticket=-1; false }
    }
    @Synchronized @UsedByGodot
    fun poll_id(generation: Int): String {
        if (ticket<1 || generation!=ticket) return "off"
        return next(generation)
    }
    @Synchronized @UsedByGodot
    fun hide_id() {
        ticket=-1
        if (loaded) clear()
    }
    override fun onMainPause() { hide_id(); super.onMainPause() }
    override fun onMainDestroy() { hide_id(); super.onMainDestroy() }
}
