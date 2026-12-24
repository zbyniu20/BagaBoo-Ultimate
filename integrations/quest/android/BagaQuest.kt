package game.bagaboo.quest

import android.app.Activity
import android.media.AudioRecord
import android.media.AudioFormat
import android.media.MediaRecorder
import android.app.AlertDialog
import android.widget.EditText
import android.view.WindowManager
import android.text.InputType
import android.content.pm.PackageManager
import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.UsedByGodot
import org.json.JSONObject

/** All JNI state is serialized. No access tokens, config or provider IDs cross into Godot. */
class BagaQuest(godot: Godot) : GodotPlugin(godot) {
    private var loaded = false
    private var ticket = -1
    private var voiceProfile = false
    private var pending = false
    private external fun open(ctx: Activity, ticket: Int, path: String, config: Array<String>, inspect: Boolean): Boolean
    private external fun dispatch(ticket: Int, op: Int, peer: Int, data: ByteArray): Boolean
    private external fun pump(ticket: Int): String
    private external fun shutdown()
    private external fun readFrame(ticket: Int, sound: Boolean): ByteArray?
    private external fun localCode(ticket: Int): String
    private var recorder: AudioRecord? = null
    private var dialog: AlertDialog? = null
    // RAM only, cleared when leaving the session or refreshing identity.
    private val recent = ArrayList<ByteArray>()
    private fun forgetGuests() {
        inviteTarget?.fill(0)
        inviteTarget=null
        recent.forEach { it.fill(0) }
        recent.clear()
    }
    private var inviteTarget: ByteArray? = null
    private external fun connected(ticket: Int): Boolean

    @Synchronized @UsedByGodot
    fun private_session(generation: Int): Boolean = ticket>0 && ticket==generation && connected(ticket)
    private var written = 0
    private val frame = ByteArray(960)

    @Synchronized @UsedByGodot
    fun pull(generation: Int, sound: Boolean): ByteArray {
        if (generation != ticket || ticket < 0) return byteArrayOf()
        return readFrame(ticket,sound) ?: byteArrayOf()
    }

    // Private Android dialog. Do not copy identity values into the Godot scene.
    private var inspecting = false
    private var accountClosed = false
    private var permissionDeadline = 0L
    @Synchronized @UsedByGodot
    fun modal_open(generation: Int): Boolean = ticket>0 && generation==ticket &&
        (dialog!=null || android.os.SystemClock.elapsedRealtime()<permissionDeadline)
    @Synchronized @UsedByGodot
    fun pairing(generation: Int, host: Boolean) {
        val ctx=activity ?: return
        if (generation != ticket || ticket < 0) return
        val local=if (host) "" else localCode(ticket)
        ctx.runOnUiThread {
            synchronized(this) {
                if (ticket != generation || dialog != null || ctx.isFinishing) return@synchronized
                val builder=AlertDialog.Builder(ctx).setTitle(if (inspecting) "Private • Meta user ID" else if (host) "Invite by EOS player ID" else "Private • My EOS player ID")
                if (host) {
                    val field=EditText(ctx)
                    field.inputType=InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS or InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD
                    field.importantForAutofill=android.view.View.IMPORTANT_FOR_AUTOFILL_NO_EXCLUDE_DESCENDANTS
                    field.hint="32 characters"
                    field.isSaveEnabled=false
                    val box=android.widget.LinearLayout(ctx)
                    box.orientation=android.widget.LinearLayout.VERTICAL
                    box.addView(field)
                    if (recent.isNotEmpty()) {
                        val buttons=android.widget.LinearLayout(ctx)
                        for (i in recent.indices) {
                            val button=android.widget.Button(ctx)
                            button.text="Retry ${i+1}"
                            button.setOnClickListener {
                                synchronized(this) {
                                    if(generation==ticket && i<recent.size) field.setText(String(recent[i],Charsets.US_ASCII))
                                }
                            }
                            buttons.addView(button,android.widget.LinearLayout.LayoutParams(0,-2,1f))
                        }
                        box.addView(buttons)
                    }
                    builder.setView(box).setPositiveButton(android.R.string.ok) { _,_ ->
                        synchronized(this) {
                            if (generation==ticket && inviteTarget==null) inviteTarget=field.text.toString().trim().take(33).toByteArray()
                            field.text.clear()
                        }
                    }
                } else if (inspecting) {
                    builder.setMessage(local + "\n\nOnly share privately with the beta host.\nPrzekaż prywatnie tylko gospodarzowi bety.")
                } else builder.setMessage(local)
                dialog=builder.setNegativeButton(if (inspecting) android.R.string.ok else android.R.string.cancel,null).create()
                dialog?.window?.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                dialog?.setOnDismissListener { synchronized(this) { if (it===dialog) {
                    dialog=null
                    if (inspecting && ticket==generation) accountClosed=true
                } } }
                dialog?.show()
                dialog?.window?.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                val visible=dialog
                visible?.window?.decorView?.postDelayed({ if (dialog===visible) visible?.dismiss() },20000L)
            }
        }
    }

    @Synchronized @UsedByGodot
    fun request_mic(generation: Int): Boolean {
        val ctx=activity ?: return false
        if (!voiceProfile || generation!=ticket || ticket<0) return false
        if (allowed()) return true
        permissionDeadline=android.os.SystemClock.elapsedRealtime()+20000
        ctx.runOnUiThread {
            synchronized(this) {
                if (generation==ticket && voiceProfile && !ctx.isFinishing)
                    ctx.requestPermissions(arrayOf("android.permission.RECORD_AUDIO"),9231)
            }
        }
        return false // another explicit action is required after Android approval
    }

    @Synchronized @UsedByGodot
    fun voice_available(generation: Int): Boolean = ticket>0 && generation==ticket && voiceProfile

    private var peak=0
    private var probeUntil=0L
    @Synchronized @UsedByGodot
    fun level(generation:Int):Int = if(ticket==generation && allowed()) peak else 0
    @Synchronized @UsedByGodot
    fun probe_mic(generation:Int):Boolean {
        if (generation!=ticket || ticket<=0 || pending || !allowed() || inspecting) return false
        if (probeUntil!=0L) { releaseMic(); return false }
        probeUntil=android.os.SystemClock.elapsedRealtime()+5000L
        val deadline=probeUntil
        val opened=press(true)
        if(opened) android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
            synchronized(this) {
                if(generation==ticket && probeUntil==deadline) releaseMic()
            }
        },5000L)
        return opened
    }
    private fun releaseMic() {
        peak=0
        probeUntil=0L
        val active=recorder
        recorder=null
        pending=false
        written=0
        frame.fill(0)
        if (active!=null) {
            try { active.stop() } catch (_: IllegalStateException) {} finally { active.release() }
        }
        if (loaded && ticket>=0) dispatch(ticket,8,0,byteArrayOf())
    }

    private fun press(local:Boolean=false): Boolean {
        if(!local && probeUntil!=0L) return false
        if (!allowed()) return false
        if (pending) return true
        if (!local && !dispatch(ticket,7,0,byteArrayOf())) return false
        try {
            val mono=AudioFormat.CHANNEL_IN_MONO
            val pcm=AudioFormat.ENCODING_PCM_16BIT
            val size=AudioRecord.getMinBufferSize(48000,mono,pcm)
            if (size>0) {
                recorder=AudioRecord(MediaRecorder.AudioSource.VOICE_COMMUNICATION,48000,mono,pcm,maxOf(size,5760))
                recorder?.startRecording()
                pending=!local && recorder?.recordingState==AudioRecord.RECORDSTATE_RECORDING
            }
        } catch (_: RuntimeException) { pending=false }
        if (recorder?.recordingState!=AudioRecord.RECORDSTATE_RECORDING || (!local && !pending)) releaseMic()
        return pending || probeUntil!=0L
    }

    private fun drain() {
        val active=recorder ?: return
        if (!allowed() || (probeUntil!=0L && android.os.SystemClock.elapsedRealtime()>=probeUntil)) { releaseMic(); return }
        try {
            repeat(3) {
                val n=active.read(frame,written,frame.size-written,AudioRecord.READ_NON_BLOCKING)
                if (n<0) { releaseMic(); return }
                written+=n
                if (written<frame.size) return
                written=0
                var loud=0
                for(i in 0 until frame.size step 2) {
                    val sample=(frame[i].toInt() and 255) or (frame[i+1].toInt() shl 8)
                    loud=maxOf(loud,kotlin.math.abs(sample))
                }
                peak=maxOf(peak*4/5,loud*100/32768)
                if (!allowed() || (probeUntil==0L && (!pending || !dispatch(ticket,13,0,frame)))) { releaseMic(); return }
                frame.fill(0)
            }
        } catch (_: RuntimeException) { releaseMic() }
    }

    @Synchronized @UsedByGodot
    fun talking(): Boolean = pending && allowed()

    override fun getPluginName() = "BagaQuest"

    @Synchronized @UsedByGodot
    fun begin(generation: Int): Boolean = beginMode(generation,false)

    @Synchronized @UsedByGodot
    fun inspect_account(generation: Int): Boolean = beginMode(generation,true)

    private external fun startStorage(generation: Int, data: ByteArray): Boolean
    private external fun takeStorage(generation: Int): ByteArray?

    @Synchronized @UsedByGodot
    fun cloud_available(): Boolean = try {
        activity?.assets?.open("quest.json")?.bufferedReader()?.use {
            JSONObject(it.readText()).has("PDS_KEY")
        } == true
    } catch (_: Exception) { false }

    @Synchronized @UsedByGodot
    fun cloud_begin(generation: Int): Boolean = cloud_available() && beginMode(generation,false,true)

    @Synchronized @UsedByGodot
    fun cloud_tag(generation: Int): String {
        if (!private_session(generation)) return ""
        val id=localCode(generation)
        if (id.isEmpty()) return ""
        return java.security.MessageDigest.getInstance("SHA-256")
            .digest(("station30:"+id).toByteArray()).joinToString("") { "%02x".format(it) }
    }

    @Synchronized @UsedByGodot
    fun cloud_transfer(generation: Int, data: ByteArray): Boolean =
        private_session(generation) && startStorage(generation,data)

    @Synchronized @UsedByGodot
    fun cloud_result(generation: Int): ByteArray =
        if (private_session(generation)) takeStorage(generation) ?: byteArrayOf() else byteArrayOf()

    private fun beginMode(generation: Int, inspect: Boolean, storage: Boolean=false): Boolean {
        val ctx = activity ?: return false
        if (generation <= 0 || ticket != -1) return false
        return try {
            val cfg = ctx.assets.open("quest.json").bufferedReader().use { JSONObject(it.readText()) }
            if (!loaded) {
                System.loadLibrary("EOSSDK")
                // Staging discovers the class name in the exact, operator-provided AAR.
                val sdk = Class.forName(cfg.getString("EOS_JAVA_CLASS"))
                val init = sdk.methods.single { it.name == "init" && it.parameterCount == 1 && it.parameterTypes[0].isInstance(ctx) }
                init.invoke(null, ctx)
                System.loadLibrary("ovrplatformloader")
                System.loadLibrary("bagaquest")
                loaded = true
            }
            voiceProfile = !storage && cfg.getBoolean("VOICE")
            var params = arrayOf("META_APP_ID","EOS_PRODUCT_ID","EOS_SANDBOX_ID","EOS_DEPLOYMENT_ID","EOS_CLIENT_ID","EOS_CLIENT_SECRET").map { cfg.getString(it) }.toTypedArray()
            if (storage) params += cfg.getString("PDS_KEY")
            ticket = generation
            inspecting=inspect
            if (open(ctx,generation,ctx.filesDir.path,params,inspect)) true else { stop_session(); false }
        } catch (_: Exception) {
            stop_session()
            false
        } catch (_: LinkageError) {
            ticket = -1
            loaded = false
            false
        }
    }

    @Synchronized @UsedByGodot
    fun step(generation: Int): String {
        if (ticket < 0 || generation != ticket) return "denied"
        if (inspecting && accountClosed) return "account_closed"
        inviteTarget?.let {
            inviteTarget=null
            val sent=dispatch(ticket,10,0,it)
            if(sent && recent.none { entry -> entry.contentEquals(it) } && recent.size<5) recent.add(it.copyOf())
            it.fill(0)
            if (!sent) return "invite_error"
        }
        if (voiceProfile && !allowed() && pending) releaseMic()
        val event=pump(ticket)
        if (event=="denied" || event=="renew") forgetGuests()
        if (event=="account") pairing(ticket,false)
        if (event=="denied" || event=="renew" || event=="voice_error" || event.startsWith("roster:")) releaseMic()
        else if (pending || probeUntil!=0L) drain()
        return event
    }

    @UsedByGodot
    fun allowed(): Boolean = voiceProfile && activity?.checkSelfPermission("android.permission.RECORD_AUDIO") == PackageManager.PERMISSION_GRANTED

    @Synchronized @UsedByGodot
    fun command(generation: Int, op: Int, peer: Int, data: ByteArray): Boolean {
        if (ticket < 0 || generation != ticket || data.size>1100 || (op !in 1..12 && op!=14) || op==10 || peer !in 0..6) return false
        if (op==11 && probeUntil!=0L) releaseMic()
        if (op==11 && !allowed()) return false
        if (op==7) return press()
        if (op==8 || op==4 || op==9 || op==12) releaseMic()
        if (op==8) return true
        return dispatch(ticket,op,peer,data)
    }

    @Synchronized @UsedByGodot
    fun stop_session() {
        accountClosed=false
        inspecting=false
        forgetGuests()
        val old=dialog
        dialog=null
        if (old!=null) activity?.runOnUiThread { old.dismiss() }
        if (loaded && ticket >= 0) { releaseMic(); shutdown() }
        ticket = -1
        permissionDeadline=0L
        pending = false
        voiceProfile = false
    }

    override fun onMainPause() {
        synchronized(this) { if (modal_open(ticket)) releaseMic() else stop_session() }
        super.onMainPause()
    }
    override fun onMainResume() {
        super.onMainResume()
        synchronized(this) { permissionDeadline=0L }
    }
    override fun onMainDestroy() { stop_session(); super.onMainDestroy() }
}
