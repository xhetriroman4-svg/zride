package com.zride.app;

import android.app.Activity;
import android.Manifest;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.Bundle;
import android.speech.RecognizerIntent;
import android.speech.SpeechRecognizer;
import android.speech.tts.TextToSpeech;
import android.speech.tts.Voice;
import android.webkit.GeolocationPermissions;
import android.webkit.JavascriptInterface;
import android.webkit.WebChromeClient;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import java.util.ArrayList;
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
 * v6.5 REALTIME: speech() now uses the INVISIBLE SpeechRecognizer (no popup dialog)
 * so AI calls feel like real phone calls — partial results stream to the app
 * (ZB._partial), finals arrive as ZB._nativeSpeech, and _earsEnd tells the app the
 * recognizer stopped (it re-arms itself). ttsStop() interrupts her mid-sentence.
 * The Nepali girl voice prefers a female ne-NP / hi-IN voice; English lines get a
 * natural English voice (they are no longer forced through Hindi).
 */
public class MainActivity extends Activity {

    private WebView webView;
    private TextToSpeech tts;
    private SpeechRecognizer recognizer;

    /** Native bridge exposed to JS as window.ZAndroid (Z-BRAIN ears + voice). */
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
        @JavascriptInterface
        public String version() { return "6.5.2"; }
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
        s.setUserAgentString("Zride/6.5 (Android " + Build.VERSION.RELEASE
                + "; Mobile; contact: zride@example.org)");

        webView.addJavascriptInterface(new Bridge(), "ZAndroid");
        webView.setWebViewClient(new WebViewClient());
        webView.setWebChromeClient(new WebChromeClient() {
            @Override
            public void onGeolocationPermissionsShowPrompt(String origin,
                    GeolocationPermissions.Callback callback) {
                // The app asks for the Android permission below; grant JS geolocation.
                callback.invoke(origin, true, false);
            }
        });

        setContentView(webView);

        if (Build.VERSION.SDK_INT >= 23) {
            if (checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION)
                    != PackageManager.PERMISSION_GRANTED) {
                requestPermissions(new String[]{
                        Manifest.permission.ACCESS_FINE_LOCATION,
                        Manifest.permission.ACCESS_COARSE_LOCATION,
                        Manifest.permission.CAMERA,
                        Manifest.permission.RECORD_AUDIO}, 1);
            }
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
        if (webView != null) webView.destroy();
        super.onDestroy();
    }
}
