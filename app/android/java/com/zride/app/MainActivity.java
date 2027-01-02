package com.zride.app;

import android.app.Activity;
import android.Manifest;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.graphics.Bitmap;
import android.graphics.PixelFormat;
import android.hardware.display.DisplayManager;
import android.hardware.display.VirtualDisplay;
import android.media.Image;
import android.media.ImageReader;
import android.media.projection.MediaProjection;
import android.media.projection.MediaProjectionManager;
import android.os.Build;
import android.os.Bundle;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.IBinder;
import android.speech.RecognizerIntent;
import android.speech.SpeechRecognizer;
import android.speech.tts.TextToSpeech;
import android.speech.tts.Voice;
import android.util.Base64;
import android.util.DisplayMetrics;
import android.view.WindowManager;
import android.webkit.GeolocationPermissions;
import android.webkit.JavascriptInterface;
import android.webkit.PermissionRequest;
import android.webkit.WebChromeClient;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import java.io.ByteArrayOutputStream;
import java.nio.ByteBuffer;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Locale;
import java.util.Set;
import org.json.JSONObject;

/**
 * Zride — WebView shell around the self-contained index.html app.
 * All app logic, maps (OpenStreetMap), search (Nominatim) and routing (OSRM)
 * run inside the WebView; this activity only provides the native container,
 * storage, location permissions and the Z-BRAIN speech bridge —
 * Android WebView has no Web Speech API, so "ears" and the TTS voice live here.
 *
 * v6.6 REALTIME:
 *  1. WebChromeClient.onPermissionRequest now GRANTS camera + mic for getUserMedia —
 *     before, WebView's default was a silent DENY, so AI video calls could never open
 *     the camera. Runtime CAMERA/RECORD_AUDIO are requested at startup regardless of
 *     the location permission state (the old code skipped them when location was OK).
 *  2. SCREENSHARE BRIDGE: Android WebView has no getDisplayMedia at all. ZAndroid.screen()
 *     starts a MediaProjection foreground service that mirrors the screen, snapshots it
 *     every ~3s as a base64 JPEG and pushes it to ZARA._screenFrame(b64) — the JS side
 *     runs it through the same live-vision pipeline the web uses.
 *  3. speech()/tts() unchanged from v6.5 (invisible recognizer, partials, ttsStop).
 */
public class MainActivity extends Activity {

    private WebView webView;
    private TextToSpeech tts;
    private SpeechRecognizer recognizer;

    /** Native bridge exposed to JS as window.ZAndroid (Z-BRAIN ears + voice + screen). */
    private final class Bridge {
        @JavascriptInterface
        public void speech() {
            runOnUiThread(new Runnable() { public void run() {
                if (SpeechRecognizer.isRecognitionAvailable(MainActivity.this)) { startRecognizer(); }
                else {
                    /* very old devices: the dialog-based intent, result via onActivityResult */
                    Intent i = new Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH);
                    i.putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM);
                    i.putExtra(RecognizerIntent.EXTRA_LANGUAGE, "ne-NP");
                    i.putExtra(RecognizerIntent.EXTRA_PROMPT, "Zride is listening — bhanus");
                    try { startActivityForResult(i, 77); }
                    catch (Exception e) { js("ZB&&ZB._nativeSpeech&&ZB._nativeSpeech('')"); }
                }
            }});
        }
        @JavascriptInterface
        public void speechStop() {
            runOnUiThread(new Runnable() { public void run() {
                if (recognizer != null) { try { recognizer.stopListening(); } catch (Exception e) {} }
            }});
        }
        @JavascriptInterface
        public void tts(String text) { speakNative(text); }
        @JavascriptInterface
        public void ttsStop() { if (tts != null) { try { tts.stop(); } catch (Exception e) {} } }
        /** v6.6: start the MediaProjection screenshare (frames -> ZARA._screenFrame every ~3s). */
        @JavascriptInterface
        public void screen() {
            runOnUiThread(new Runnable() { public void run() {
                try {
                    MediaProjectionManager mpm = (MediaProjectionManager) getSystemService(Context.MEDIA_PROJECTION_SERVICE);
                    Intent i = mpm.createScreenCaptureIntent();
                    startActivityForResult(i, 100);
                } catch (Exception e) { js("window.ZARA&&ZARA._screenFail&&ZARA._screenFail()"); }
            }});
        }
        /** v6.6: stop the screenshare capture. */
        @JavascriptInterface
        public void screenStop() {
            runOnUiThread(new Runnable() { public void run() {
                try { stopService(new Intent(MainActivity.this, ScreenService.class)); } catch (Exception e) {}
            }});
        }
        @JavascriptInterface
        public String version() { return "6.7.0"; }
    }

    private void js(final String code) {
        if (webView == null) return;
        webView.post(new Runnable() { public void run() { webView.evaluateJavascript(code, null); } });
    }

    /* ---------- v6.5 invisible continuous recognizer (the AI-call ears) ---------- */
    private void startRecognizer() {
        try {
            if (recognizer != null) { try { recognizer.destroy(); } catch (Exception e) {} }
            recognizer = SpeechRecognizer.createSpeechRecognizer(this);
            final Intent i = new Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH);
            i.putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM);
            i.putExtra(RecognizerIntent.EXTRA_LANGUAGE, "ne-NP");
            i.putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true);
            recognizer.setRecognitionListener(new android.speech.RecognitionListener() {
                public void onReadyForSpeech(Bundle params) {}
                public void onBeginningOfSpeech() {}
                public void onRmsChanged(float rmsdB) {}
                public void onBufferReceived(byte[] buffer) {}
                public void onEndOfSpeech() {}
                public void onError(int error) { js("window.ZB&&ZB._earsEnd&&ZB._earsEnd()"); }
                public void onResults(Bundle results) {
                    ArrayList<String> r = results.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION);
                    String t = (r != null && !r.isEmpty()) ? r.get(0) : "";
                    if (t != null && t.trim().length() > 0)
                        js("ZB&&ZB._nativeSpeech&&ZB._nativeSpeech(" + JSONObject.quote(t) + ")");
                    else js("window.ZB&&ZB._earsEnd&&ZB._earsEnd()");
                }
                public void onPartialResults(Bundle partialResults) {
                    ArrayList<String> r = partialResults.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION);
                    if (r != null && !r.isEmpty() && r.get(0) != null && r.get(0).trim().length() > 0)
                        js("window.ZB&&ZB._partial&&ZB._partial(" + JSONObject.quote(r.get(0)) + ")");
                }
                public void onEvent(int eventType, Bundle params) {}
            });
            recognizer.startListening(i);
        } catch (Exception e) {
            js("ZB&&ZB._nativeSpeech&&ZB._nativeSpeech('')");
        }
    }

    /* ---------- the girl voice: female ne-NP → hi-IN (Devanagari) / English (US) ---------- */
    private void speakNative(String text) {
        if (text == null || tts == null) return;
        boolean devanagari = false;
        for (int k = 0; k < text.length(); k++) { char c = text.charAt(k); if (c >= 0x0900 && c <= 0x097F) { devanagari = true; break; } }
        Locale loc = devanagari ? new Locale("ne", "NP") : Locale.US;   /* v6.5: English lines speak English, not Hindi-accented */
        int r = tts.setLanguage(loc);
        if (r == TextToSpeech.LANG_MISSING_DATA || r == TextToSpeech.LANG_NOT_SUPPORTED) {
            r = tts.setLanguage(devanagari ? new Locale("hi", "IN") : new Locale("en", "IN"));
            if (r == TextToSpeech.LANG_MISSING_DATA || r == TextToSpeech.LANG_NOT_SUPPORTED) {
                tts.setLanguage(devanagari ? new Locale("hi", "IN") : Locale.US);
            }
        }
        /* prefer a female voice for the girl guide / ZARA */
        try {
            String want = devanagari ? "ne" : "en";
            Voice best = null;
            for (Voice v : tts.getVoices()) {
                String tag = v.getLocale().toLanguageTag();
                if (!tag.toLowerCase().startsWith(want)) continue;
                String n = v.getName() == null ? "" : v.getName().toLowerCase();
                if (n.contains("female") || n.contains("swara") || n.contains("kalpana") || n.contains("asha") || n.contains("aditi") || n.contains("neerja") || n.contains("priya")) { best = v; break; }
                if (best == null) best = v;
            }
            if (best != null) { try { tts.setVoice(best); } catch (Exception e) {} }
        } catch (Exception e) {}
        try {
            tts.setOnUtteranceProgressListener(new android.speech.tts.UtteranceProgressListener() {
                @Override public void onStart(String id) {}
                @Override public void onDone(String id) { js("window.ZARA&&ZARA._spoken&&ZARA._spoken()"); }
                @Override public void onError(String id) { js("window.ZARA&&ZARA._spoken&&ZARA._spoken()"); }
            });
        } catch (Exception e) {}
        tts.setPitch(1.06f);   /* a touch higher = warmer girl voice when the engine has no named female voice */
        tts.speak(text.length() > 500 ? text.substring(0, 500) : text, TextToSpeech.QUEUE_FLUSH, null, "zbrain");
    }

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        tts = new TextToSpeech(this, new TextToSpeech.OnInitListener() {
            public void onInit(int status) { /* ready when status == SUCCESS; speakNative guards null */ }
        });

        webView = new WebView(this);
        WebSettings s = webView.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true);      // localStorage for rides/wallet/settings
        s.setDatabaseEnabled(true);
        s.setGeolocationEnabled(true);
        s.setAllowFileAccess(true);
        s.setAllowContentAccess(true);
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setTextZoom(100);
        s.setCacheMode(WebSettings.LOAD_DEFAULT);
        // OSM/Nominatim usage policy requires apps to identify themselves with a
        // descriptive User-Agent; the stock WebView UA is 403-blocked (osm.wiki/Blocked).
        s.setUserAgentString("Zride/6.6 (Android " + Build.VERSION.RELEASE
                + "; Mobile; contact: zride@example.org)");

        webView.addJavascriptInterface(new Bridge(), "ZAndroid");
        ZrideWebView.holder = webView;   /* lets the ScreenService push frames back into JS */
        webView.setWebViewClient(new WebViewClient());

        /* v6.6 REALTIME PERMISSIONS:
           1. WebChromeClient.onPermissionRequest — WebView's default is a silent DENY,
              which killed every getUserMedia (AI video calls never got the camera).
              Now camera + mic requests from our own page are granted (Android runtime
              permissions permitting; if they are missing we request them — the user
              can tap the camera again).
           2. CAMERA/RECORD_AUDIO are requested at startup whenever missing — the old
              code only asked for them together with location, so upgraders with
              location already granted NEVER got the camera/mic prompt.               */
        webView.setWebChromeClient(new WebChromeClient() {
            @Override
            public void onGeolocationPermissionsShowPrompt(String origin,
                    GeolocationPermissions.Callback callback) {
                // The app asks for the Android permission below; grant JS geolocation.
                callback.invoke(origin, true, false);
            }
            @Override
            public void onPermissionRequest(final PermissionRequest request) {
                runOnUiThread(new Runnable() { public void run() {
                    try {
                        Set<String> want = new HashSet<>(Arrays.asList(request.getResources()));
                        boolean cam = want.contains(PermissionRequest.RESOURCE_VIDEO_CAPTURE);
                        boolean mic = want.contains(PermissionRequest.RESOURCE_AUDIO_CAPTURE);
                        boolean camOk = !cam || checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED;
                        boolean micOk = !mic || checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED;
                        if (camOk && micOk) {
                            request.grant(request.getResources());
                        } else {
                            /* ask for the missing Android permissions now; this request is
                               denied but the user's next tap succeeds */
                            ArrayList<String> need = new ArrayList<>();
                            if (!camOk) need.add(Manifest.permission.CAMERA);
                            if (!micOk) need.add(Manifest.permission.RECORD_AUDIO);
                            if (!need.isEmpty()) requestPermissions(need.toArray(new String[0]), 2);
                            request.deny();
                        }
                    } catch (Exception e) { try { request.deny(); } catch (Exception e2) {} }
                }});
            }
        });

        setContentView(webView);

        if (Build.VERSION.SDK_INT >= 23) {
            ArrayList<String> need = new ArrayList<>();
            if (checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) != PackageManager.PERMISSION_GRANTED)
                need.add(Manifest.permission.ACCESS_FINE_LOCATION);
            if (checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) != PackageManager.PERMISSION_GRANTED)
                need.add(Manifest.permission.ACCESS_COARSE_LOCATION);
            if (checkSelfPermission(Manifest.permission.CAMERA) != PackageManager.PERMISSION_GRANTED)
                need.add(Manifest.permission.CAMERA);
            if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED)
                need.add(Manifest.permission.RECORD_AUDIO);
            if (!need.isEmpty()) requestPermissions(need.toArray(new String[0]), 1);
        }

        webView.loadUrl("file:///android_asset/index.html");
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        super.onActivityResult(requestCode, resultCode, data);
        if (requestCode == 77) {
            String t = "";
            if (resultCode == RESULT_OK && data != null) {
                ArrayList<String> r = data.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS);
                if (r != null && !r.isEmpty()) t = r.get(0);
            }
            js("ZB&&ZB._nativeSpeech&&ZB._nativeSpeech(" + JSONObject.quote(t) + ")");
            return;
        }
        /* v6.6: MediaProjection consent → start the capture service */
        if (requestCode == 100) {
            if (resultCode == RESULT_OK && data != null) {
                Intent svc = new Intent(this, ScreenService.class);
                svc.putExtra("code", resultCode);
                svc.putExtra("data", data);
                if (Build.VERSION.SDK_INT >= 26) startForegroundService(svc);
                else startService(svc);
                js("window.ZARA&&ZARA._screenOn&&ZARA._screenOn()");
            } else {
                js("window.ZARA&&ZARA._screenFail&&ZARA._screenFail()");
            }
        }
    }

    @Override
    public void onBackPressed() {
        /* v6.5.2 escape hatch for the stuck-screen class of bugs: if the AURA AI
           chat overlay (or the Z-Brain console) is open, BACK closes it instead of
           backgrounding the app — the user can never feel trapped. Anything else:
           keep the app alive (state preserved); the in-app UI handles navigation. */
        if (webView != null) {
            webView.evaluateJavascript(
                "(function(){try{" +
                "var c=document.getElementById('auraChat');" +
                "if(c&&c.classList.contains('on')){if(typeof ZARA!=='undefined'){ZARA.close();}else{c.classList.remove('on','fs','min');if(document.body)document.body.classList.remove('auraFsLock');}return 'closed';}" +
                "var b=document.querySelector('#scr-brain.show');" +
                "if(b){try{UI.show('scr-search');}catch(e){}return 'closed';}" +
                "}catch(e){}return 'none'})()",
                new android.webkit.ValueCallback<String>() {
                    @Override public void onReceiveValue(String v) {
                        if (v == null || !v.contains("closed")) moveTaskToBack(true);
                    }
                });
            return;
        }
        moveTaskToBack(true);
    }

    @Override
    protected void onDestroy() {
        if (tts != null) { try { tts.stop(); tts.shutdown(); } catch (Exception e) {} }
        if (recognizer != null) { try { recognizer.destroy(); } catch (Exception e) {} }
        try { stopService(new Intent(this, ScreenService.class)); } catch (Exception e) {}
        if (webView != null) webView.destroy();
        super.onDestroy();
    }
}

/**
 * v6.6 ScreenService — MediaProjection screenshare bridge for the WebView.
 * Android WebView does not implement getDisplayMedia, so the app cannot share its
 * screen with ZARA the way the web app does. This service:
 *   1. holds the MediaProjection (granted via the system consent dialog),
 *   2. mirrors the screen into an ImageReader (max width 720),
 *   3. every ~3s converts the latest frame to a 40%-quality JPEG, base64-encodes it
 *      and pushes it to the WebView: ZARA._screenFrame(b64) — the JS side runs it
 *      through the regular vision pipeline (AICALL live comments / ZARA live vision).
 * Runs as a foreground service (required on API 29+ for mediaProjection type).
 */
class ScreenService extends Service {

    private MediaProjection projection;
    private VirtualDisplay display;
    private ImageReader reader;
    private HandlerThread thread;
    private Handler handler;
    private boolean running;
    private int captureCount;

    private static final String CH_ID = "zride_screen";

    @Override
    public IBinder onBind(Intent i) { return null; }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        startFg();
        if (intent != null && intent.hasExtra("code") && !running) {
            try {
                int code = intent.getIntExtra("code", 0);
                Intent data = (Intent) intent.getParcelableExtra("data");
                MediaProjectionManager mpm = (MediaProjectionManager) getSystemService(Context.MEDIA_PROJECTION_SERVICE);
                projection = mpm.getMediaProjection(code, data);
                if (projection == null) { stopSelf(); return START_NOT_STICKY; }

                DisplayMetrics dm = new DisplayMetrics();
                WindowManager wm = (WindowManager) getSystemService(Context.WINDOW_SERVICE);
                try { wm.getDefaultDisplay().getRealMetrics(dm); } catch (Exception e) { dm = getResources().getDisplayMetrics(); }
                int w = Math.min(720, dm.widthPixels);
                int h = Math.round(w * (float) dm.heightPixels / (float) dm.widthPixels);
                reader = ImageReader.newInstance(w, h, PixelFormat.RGBA_8888, 2);
                projection.createVirtualDisplay("zride-share", w, h, dm.densityDpi,
                        DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR, reader.getSurface(), null, null);

                thread = new HandlerThread("zride-screen");
                thread.start();
                handler = new Handler(thread.getLooper());
                running = true;
                final int fw = w, fh = h;
                handler.postDelayed(new Runnable() {
                    public void run() {
                        if (!running) return;
                        pushFrame(fw, fh);
                        if (handler != null) handler.postDelayed(this, 3000);
                    }
                }, 900);
            } catch (Exception e) {
                notifyJs("window.ZARA&&ZARA._screenFail&&ZARA._screenFail()");
                stopSelf();
            }
        }
        return START_NOT_STICKY;
    }

    private void startFg() {
        try {
            NotificationManager nm = (NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE);
            if (Build.VERSION.SDK_INT >= 26) {
                NotificationChannel ch = new NotificationChannel(CH_ID, "Screen share", NotificationManager.IMPORTANCE_LOW);
                ch.setDescription("ZARA is watching your screen");
                nm.createNotificationChannel(ch);
            }
            Notification.Builder b = Build.VERSION.SDK_INT >= 26
                    ? new Notification.Builder(this, CH_ID)
                    : new Notification.Builder(this);
            b.setContentTitle("Zride — screen share on")
             .setContentText("ZARA can see your screen. Tap the app to stop sharing.")
             .setSmallIcon(android.R.drawable.ic_menu_view)
             .setOngoing(true);
            Notification n = b.build();
            if (Build.VERSION.SDK_INT >= 29) {
                startForeground(41, n, android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION);
            } else {
                startForeground(41, n);
            }
        } catch (Exception e) {}
    }

    private void notifyJs(final String code) {
        try {
            android.webkit.WebView wv = ZrideWebView.holder;
            if (wv != null) wv.post(new Runnable() { public void run() { wv.evaluateJavascript(code, null); } });
        } catch (Exception e) {}
    }

    /** latest frame → scaled JPEG (40%) → base64 → ZARA._screenFrame() */
    private void pushFrame(int w, int h) {
        if (reader == null) return;
        Image img = null;
        try {
            img = reader.acquireLatestImage();
            if (img == null) return;   // screen unchanged / nothing new
            Image.Plane p = img.getPlanes()[0];
            ByteBuffer buf = p.getBuffer();
            int pixStride = p.getPixelStride(), rowStride = p.getRowStride();
            int rowPadding = Math.max(0, rowStride - pixStride * w);
            Bitmap bmp = Bitmap.createBitmap(w + rowPadding / pixStride, h, Bitmap.Config.ARGB_8888);
            bmp.copyPixelsFromBuffer(buf);
            if (bmp.getWidth() != w) { Bitmap c = Bitmap.createBitmap(bmp, 0, 0, w, h); bmp.recycle(); bmp = c; }
            captureCount++;
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            bmp.compress(Bitmap.CompressFormat.JPEG, 40, out);
            bmp.recycle();
            String b64 = Base64.encodeToString(out.toByteArray(), Base64.NO_WRAP);
            notifyJs("window.ZARA&&ZARA._screenFrame&&ZARA._screenFrame('" + b64 + "')");
            /* heartbeat so JS knows capture is alive (stops itself after 2 misses) */
            notifyJs("window.ZARA&&ZARA._screenPing&&ZARA._screenPing()");
        } catch (Exception e) {
            /* ignore a bad frame — the next one comes in 3s */
        } finally {
            if (img != null) { try { img.close(); } catch (Exception e) {} }
        }
    }

    @Override
    public void onDestroy() {
        running = false;
        if (handler != null) { try { handler.removeCallbacksAndMessages(null); } catch (Exception e) {} handler = null; }
        if (thread != null) { try { thread.quitSafely(); } catch (Exception e) {} thread = null; }
        if (display != null) { try { display.release(); } catch (Exception e) {} display = null; }
        if (reader != null) { try { reader.close(); } catch (Exception e) {} reader = null; }
        if (projection != null) { try { projection.stop(); } catch (Exception e) {} projection = null; }
        super.onDestroy();
    }
}

/** tiny holder so ScreenService can reach the main WebView (same process). */
class ZrideWebView {
    static android.webkit.WebView holder;
}
