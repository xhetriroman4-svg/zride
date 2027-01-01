#!/usr/bin/env python3
"""Assemble the single-file Zride app from parts + vendored libs (Leaflet, MQTT, PeerJS, QR)."""
import pathlib, sys, re

# Portable: resolve the app/ directory relative to THIS script's location
# (works both at /home/z/my-project and in any clone of the repo).
APP = pathlib.Path(__file__).resolve().parent.parent / 'app'
P = APP / 'parts'
V = APP / 'vendor'
order = ['p01_head.html','p01b_css.html','p02_body1.html','p03_body2.html','p03b_super.html','__LEAFLET__',
         'p04_core.html','p05_ui.html','p06_rider.html','p07_screens.html',
         'p08_driver.html','p09_boot.html','p10_jobs.html','p11_commerce.html',
         'p12_services.html','p13_explore.html',
         'p14_haggle_pool.html','p15_bus.html','p16_tours.html','p17_perks.html',
         'p18_trust.html','p19_versat.html','p20_glue.html','p21_airport.html','p22_rentals.html','p23_smart.html',
         # v2.0.0+
         'p24_livemap.html','p25_citylife.html',
         # v2.5.0 — vendored realtime libs then modules
         '__MQTT__','__PEERJS__','p26_connect.html','p27_fun.html','p28_browser.html','p29_feed.html',
         # v3.0.0
         '__QR__','__JSQR__','p30_bazaar.html','p31_community.html','p32_khata.html','p33_health.html','p34_tools.html',
         # v3.5.0
         'p35_stay.html','p36_academy.html','p37_sports.html','p38_market.html','p39_vault.html','p40_gov.html','p41_hub3.html',
         # v4.0.0 — SageX edition
         'p42_npc.html','p43_date.html','p44_ktmlive.html','p45_social.html','p46_aistudio.html','p47_sagex.html','p48_hub4.html','p49_beauty.html','p50_roles.html','p51_responder.html','p52_bizrole.html','p53_rolewire.html',
         # v4.2.0 — AURA AI, FX, Arcade, Apps, Discover, Hub5
         'p54_aura.html','p55_fx.html','p55b_fx2.html','p56_arcade.html','p57_apps.html','p58_discover.html','p59_hub5.html',
         # v4.3.0
         'p60_brain.html','p61_navfix.html',
         # v4.4.0
         'p62_icons3d.html',
         # v4.5.0 — Command Hub (palette, workspaces, timeline)
         'p63_superhub.html',
         # v4.6.0 — Account Galaxy (8 account types, scoped dashboards) + Infinity Lab
         'p64_onboard.html','p65_infinity.html',
        # v4.7.0 — Soul engine v2, KTM Live v2, NPC voice/video/screen-share calls
        'p66_calls.html','p67_soul.html',
        # v4.8.0 — Aurora FX engine + WORLD platform core
        'p68_platform.html',
        # v4.9.0 — Everything Hub (all-modules icons homepage, brand-chip FX)
        'p69_everything.html',
        # v5.0.0 — ZRv5 backbone + ZARA voice guide + Z-OS pack
        'p70_zr5.html','p71_os.html',
        # v5.2.0 — beauty pass 2
        'p72_beauty2.html',
        # v6.x — Z-Brain + ZARA Live
        'p73_zbrain.html','p74_zbrain_ui.html','p75_zbrain_tools.html','p76_zaralive.html',
        # v6.4.0 — Zride Cupid + Live
        'p77_cupid.html','p78_zlive.html',
        # v6.4.0 — ZARA AWAAZ (voice + toolbox 2)
        # v6.5.0 — ZGUIDE (Nepali girl guide + realtime camera tools)
        'p79_awaaz.html',
        'p80_zguide.html']

def vendor(name):
    return (V/name).read_text()

leaflet_css = vendor('leaflet.css')
leaflet_js  = vendor('leaflet.js')
mqtt_js     = vendor('mqtt.min.js')
peerjs_js   = vendor('peerjs.min.js')
qrcode_js   = vendor('qrcode.min.js')
jsqr_js     = vendor('jsQR.js')

out=[]
for name in order:
    if name=='__LEAFLET__':
        out.append('<script>\n'+leaflet_js+'\n</script>')
        continue
    if name=='__MQTT__':
        out.append('<script>\n'+mqtt_js+'\n</script>')
        continue
    if name=='__PEERJS__':
        out.append('<script>\n'+peerjs_js+'\n</script>')
        continue
    if name=='__QR__':
        out.append('<script>\n'+qrcode_js+'\n</script>')
        continue
    if name=='__JSQR__':
        out.append('<script>\n'+jsqr_js+'\n</script>')
        continue
    txt=(P/name).read_text()
    if name=='p01_head.html':
        if '{{LEAFLET_CSS}}' not in txt:
            sys.exit('placeholder missing in p01')
        txt=txt.replace('{{LEAFLET_CSS}}', leaflet_css)
    out.append(txt)

html='\n'.join(out)
(APP/'index.html').write_text(html)

# sanity checks
for token in ['{{','}}']:
    pass
assert '{{LEAFLET_CSS}}' not in html, 'css placeholder left'
assert html.count('<script>')>=5 and html.count('</script>')>=5
checks=['scr-auth','sh-home','sh-plan','sh-trip','sh-rate','sh-receipt','sh-dhome','sh-dorder','sh-dtrip',
        'scr-wallet','scr-hist','scr-promos','scr-safety','scr-settings','scr-profile','scr-saved',
        'scr-sched','scr-about','scr-dearn','scr-dprof','drawer','dlg-pay','dlg-chat','dlg-sos',
        'dlg-breakdown','dlg-cancel','dlg-topup','dlg-card','dlg-schedule','i-bolt',
        'scr-jobs','dlg-jobpost','sh-jobdet','scr-errands','sh-errdet','scr-food','scr-rest','dlg-cart',
        'sh-order','scr-shops','scr-shop','scr-services','scr-provider','scr-worker','scr-wprof',
        'scr-activity','scr-ach','scr-admin','scr-business','sh-poi','dlg-assist','dlg-dashedit',
        'dlg-withdraw','scr-pool','sh-poolcreate','sh-pooljoin','sh-haggle','scr-bus','sh-busseats','sh-busbook',
        'scr-tours','sh-tourpack','sh-planner','sh-tour','scr-plus','sh-batch','sh-merchant','scr-airport','scr-rentals','sh-rentlive','sh-rentbook','sh-fuel','sh-voice','i-cycle','i-spark','i-store','i-tools','areaChip','dashGrid',
        'dashNear','assistBtn','dashEditBtn','jobList','foodList','shopList','svcList','workerBody',
        # v2.0.0+
        'liveHud','sh-nearby','sh-anyshop','scr-citylife',
        # v2.5.0
        'scr-connect','scr-msgs','scr-chat','videoCall','scr-fun','dlg-game','browWrap','scr-feed',
        # v3.0.0
        'scr-bazaar','dlg-bzpost','scr-community','scr-khata','scr-health',
        # v3.5.0
        'scr-stay','scr-academy','scr-sports','scr-market','scr-vault','scr-gov','quickrowExtras',
        # v4.0.0
        'scr-date','dtCard','dtYes','klWrap','klLog','klInput','socWrap','socTabs','socBody',
        'aistWrap','aistTabs','aistBody','sxWrap','sxStrip',
        # v4.5.0
        'hubWrap','hubTabs','hubBody','hubSearch',
        # v4.6.0
        'authStep0','authRoles','galaxyDetail','scr-infinity','infTabs','infBody','infCount','wNext','wSkip',
        # v4.7.0
        'npcCall','ncEnd','ncMute','ncShareBtn','authWelcomeBack',
        # v4.9.0
        'evWrap','evBody','evSearch','evClose',
        # v6.4.0
        'scr-cupid','cpCard','cpYes','cpNo','cpSup','cpMsg','cpWall','cpMatchList','cpRadar','cpTab-swipe',
        'scr-roulette','rlRadar','rlGo','scr-lrooms','lrList','scr-lroom','lrStage','lrChat']
missing=[c for c in checks if f'id="{c}"' not in html]
if missing: sys.exit('MISSING IDS: '+', '.join(missing))
# v5.0 — duplicate DOM id guard (STATIC markup only — template-rendered ids live inside <script>)
static_html=re.sub(r'<script[\s\S]*?</script>','',html)
ids=re.findall(r'id="([A-Za-z][\w-]*)"',static_html)
from collections import Counter
dups=[k for k,v in Counter(ids).items() if v>1]
if dups: sys.exit('DUPLICATE DOM IDS: '+', '.join(dups[:10]))
# v5.0 — build manifest with SHA-256
import hashlib,json,time
sha=hashlib.sha256(html.encode('utf-8')).hexdigest()
man={'builtAt':int(time.time()),'bytes':len(html),'sha256':sha,'parts':len(order),
     'keyIds':len(checks),'domIds':len(set(ids))}
(APP/'build-manifest.json').write_text(json.dumps(man,indent=1))
print(f'OK index.html {len(html)/1024:.0f} KB, all {len(checks)} key ids present, {len(set(ids))} unique DOM ids, sha256 {sha[:12]}…')
