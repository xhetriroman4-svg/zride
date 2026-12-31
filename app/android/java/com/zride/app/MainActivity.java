package com.zride.app;

import android.app.Activity;
import android.Manifest;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.Bundle;
import android.speech.RecognizerIntent;
import android.speech.tts.TextToSpeech;
import android.webkit.GeolocationPermissions;
import android.webkit.JavascriptInterface;
import android.webkit.WebChromeClient;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import java.util.ArrayList;
import java.util.Locale;
import org.json.JSONObject;

/**
 * Zride — WebView shell around the self-contained index.html app.
 * All app logic, maps (OpenStreetMap), search (Nominatim) and routing (OSRM)
 * run inside the WebView; this activity only provides the native container,
 * storage, location permissions and (v6.0) the Z-Brain speech bridge —
 * Android WebView has no Web Speech API, so "ears" and the TTS fallback live here.
 */
public class MainActivity extends Activity {

    private WebView webView;
    private TextToSpeech tts;

    /** Native bridge exposed to JS as window.ZAndroid (Z-BRAIN ears + voice fallback). */
    private final class Bridge {
        @JavascriptInterface
        public void speech() {
            runOnUiThread(new Runnable() { public void run() {
                Intent i = new Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH);
                i.putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM);
                i.putExtra(RecognizerIntent.EXTRA_LANGUAGE, "ne-NP");
                i.putExtra(RecognizerIntent.EXTRA_PROMPT, "Zride is listening — bhanus");
                try { startActivityForResult(i, 77); }
                catch (Exception e) { js("ZB&&ZB._nativeSpeech&&ZB._nativeSpeech('')"); }
            }});
        }
        @JavascriptInterface
        public void tts(String text) { speakNative(text); }
        @JavascriptInterface
        public void ttsStop() { if (tts != null) { try { tts.stop(); } catch (Exception e) {} } }
        @JavascriptInterface
        public String version() { return "6.4.0"; }
    }

    private void js(final String code) {
        if (webView == null) return;
        webView.post(new Runnable() { public void run() { webView.evaluateJavascript(code, null); } });
    }

    private void speakNative(String text) {
        if (text == null || tts == null) return;
        boolean devanagari = false;
        for (int k = 0; k < text.length(); k++) { char c = text.charAt(k); if (c >= 0x0900 && c <= 0x097F) { devanagari = true; break; } }
        Locale loc = devanagari ? new Locale("ne", "NP") : new Locale("hi", "IN");
        int r = tts.setLanguage(loc);
        if (r == TextToSpeech.LANG_MISSING_DATA || r == TextToSpeech.LANG_NOT_SUPPORTED) {
            r = tts.setLanguage(devanagari ? new Locale("hi", "IN") : Locale.US);
            if (r == TextToSpeech.LANG_MISSING_DATA || r == TextToSpeech.LANG_NOT_SUPPORTED) {
                tts.setLanguage(Locale.US);
            }
        }
        try {
            tts.setOnUtteranceProgressListener(new android.speech.tts.UtteranceProgressListener() {
                @Override public void onStart(String id) {}
                @Override public void onDone(String id) { js("window.ZARA&&ZARA._spoken&&ZARA._spoken()"); }
                @Override public void onError(String id) { js("window.ZARA&&ZARA._spoken&&ZARA._spoken()"); }
            });
        } catch (Exception e) {}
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
        s.setUserAgentString("Zride/6.2 (Android " + Build.VERSION.RELEASE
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
        // Keep the app alive (state preserved); the in-app UI handles navigation.
        moveTaskToBack(true);
    }

    @Override
    protected void onDestroy() {
        if (tts != null) { try { tts.stop(); tts.shutdown(); } catch (Exception e) {} }
        if (webView != null) webView.destroy();
        super.onDestroy();
    }
}
