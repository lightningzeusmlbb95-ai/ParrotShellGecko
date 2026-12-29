package com.parrotshell.gecko
import android.net.Uri
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.inputmethod.EditorInfo
import android.widget.Button
import android.widget.EditText
import android.widget.Toast
import androidx.appcompat.app.AppCompatActivity
import com.google.android.material.bottomsheet.BottomSheetDialog
import com.parrotshell.gecko.databinding.ActivityMainBinding
import com.parrotshell.gecko.metrics.SystemMetricsProvider
import com.parrotshell.gecko.profile.ProfileManager
import com.parrotshell.gecko.tools.DomToolsBridge
import com.parrotshell.gecko.tools.PixisetScraper
import com.parrotshell.gecko.tools.SmugMugEndpointTool
import org.json.JSONObject
import org.mozilla.geckoview.GeckoRuntime
import org.mozilla.geckoview.GeckoSession
import org.mozilla.geckoview.WebExtension
class MainActivity : AppCompatActivity() {
    private lateinit var binding: ActivityMainBinding
    private lateinit var runtime: GeckoRuntime
    private lateinit var session: GeckoSession
    private lateinit var metrics: SystemMetricsProvider
    private var chameleonPort: WebExtension.Port? = null
    private val handler = Handler(Looper.getMainLooper())
    private val telemetryRunnable = object : Runnable {
        override fun run() {
            val (rx, tx) = metrics.sampleNetSpeed()
            binding.tvNetSpeed.text = "↓$rx ↑$tx"
            val pct = metrics.batteryPercent()
            binding.tvBattery.text = if (pct >= 0) "$pct%" else "--%"
            handler.postDelayed(this, 1000L)
        }
    }
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)
        metrics = SystemMetricsProvider(this)
        runtime = GeckoRuntime.getDefault(this)
        session = GeckoSession().also { it.open(runtime); binding.geckoView.setSession(it) }
        installBuiltIns()
        setupNav()
        session.loadUri("https://lenso.ai/en")
    }
    private fun installBuiltIns() {
        runtime.webExtensionController.ensureBuiltIn("resource://android/assets/extensions/lenso_helper/", "lenso-helper@parrotshell.local").accept({}, {})
        runtime.webExtensionController.ensureBuiltIn("resource://android/assets/extensions/chameleon_bridge/", "chameleon-bridge@parrotshell.local").accept({ ext ->
            ext?.setMessageDelegate(object : WebExtension.MessageDelegate {
                override fun onConnect(port: WebExtension.Port) { chameleonPort = port; pushProfileUa() }
            }, "browser")
        }, {})
    }
    private fun pushProfileUa() {
        chameleonPort?.postMessage(JSONObject().apply { put("type", "SET_UA"); put("userAgent", ProfileManager.current().userAgent) })
    }
    private fun setupNav() {
        binding.etUrl.setOnEditorActionListener { v, actionId, _ ->
            if (actionId == EditorInfo.IME_ACTION_GO) {
                var url = v.text.toString().trim()
                if (!url.startsWith("http://") && !url.startsWith("https://")) url = "https://$url"
                session.loadUri(url); true
            } else false
        }
        binding.btnProfile.setOnClickListener {
            val next = ProfileManager.cycle(); pushProfileUa()
            Toast.makeText(this, "Profile: ${next.name}", Toast.LENGTH_SHORT).show()
        }
        binding.btnTools.setOnClickListener { openToolsSheet() }
    }
    private fun openToolsSheet() {
        val dialog = BottomSheetDialog(this)
        val view = layoutInflater.inflate(R.layout.sheet_tools, null)
        dialog.setContentView(view)
        val etBuffer = view.findViewById<EditText>(R.id.etHtmlBuffer)
        view.findViewById<Button>(R.id.btnInspectPick).setOnClickListener { session.loadUri("javascript:" + Uri.encode(DomToolsBridge.inspectPickJs)); dialog.dismiss() }
        view.findViewById<Button>(R.id.btnReadSource).setOnClickListener { session.loadUri("javascript:void(prompt('HTML',document.documentElement.outerHTML.slice(0,2000)))") }
        view.findViewById<Button>(R.id.btnPixisetScrape).setOnClickListener { session.loadUri("javascript:void(prompt('Pixiset',JSON.stringify((()=>{${PixisetScraper.collectorJs}})())))") }
        view.findViewById<Button>(R.id.btnInjectHtml).setOnClickListener { session.loadUri("javascript:" + Uri.encode(DomToolsBridge.buildInjectJs(etBuffer.text.toString()))) }
        view.findViewById<Button>(R.id.btnSmugMug).setOnClickListener { etBuffer.setText(SmugMugEndpointTool.normalizeAndExtract(etBuffer.text.toString())) }
        dialog.show()
    }
    override fun onStart() { super.onStart(); handler.post(telemetryRunnable) }
    override fun onStop() { handler.removeCallbacks(telemetryRunnable); super.onStop() }
}
