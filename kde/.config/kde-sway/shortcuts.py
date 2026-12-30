"""sway keys on KDE. Usage: shortcuts.py apply|check|undo"""
import dbus, json, sys, os
# What each key did before the first apply, so undo can put it back.
SAVE=os.path.expanduser("~/.local/state/kde-sway/shortcuts-before.json")
ga=dbus.Interface(dbus.SessionBus().get_object("org.kde.kglobalaccel","/kglobalaccel"),"org.kde.KGlobalAccel")
MOD={"Meta":0x10000000,"Shift":0x02000000,"Ctrl":0x04000000,"Alt":0x08000000}
N={"Left":0x01000012,"Up":0x01000013,"Right":0x01000014,"Down":0x01000015,"Return":0x01000004,
   "Space":0x20,"Tab":0x01000001,"Esc":0x01000000,"DeadCirc":0x01001252}
def key(s):
    *mods,k=s.split("+"); v=N[k] if k in N else ord(k.upper())
    for m in mods: v|=MOD[m]
    return v
def aid(c,a): return dbus.Array([c,a,"",""],signature="s")
def get(c,a): return [int(k[0][0]) for k in ga.shortcutKeys(aid(c,a)) if int(k[0][0])]
def put(c,a,ks): ga.setForeignShortcutKeys(aid(c,a),dbus.Array([dbus.Struct([dbus.Array([k,0,0,0],signature="i")],signature="ai") for k in ks],signature="(ai)"))
mode=sys.argv[1] if len(sys.argv)==2 else ""
if mode not in("apply","check","undo"): sys.exit(__doc__)
old={(c,a):ks for c,a,ks in json.load(open(SAVE))} if os.path.exists(SAVE) else {}
base=lambda c,a: old[(c,a)] if (c,a) in old else get(c,a)
K="kwin"; want={}
def w(c,a,*keys): want[(c,a)]=[key(k) for k in keys]
def add(c,a,*keys): want[(c,a)]=base(c,a)+[key(k) for k in keys if key(k) not in base(c,a)]
def drop(c,a,*keys): want[(c,a)]=[k for k in base(c,a) if k not in [key(x) for x in keys]]
for i in range(1,10): drop("plasmashell",f"activate task manager entry {i}",f"Meta+{i}")
drop(K,"view_actual_size","Meta+0"); w(K,"Overview","Meta+Tab")
for d in("Left","Right","Top","Bottom"): w(K,"Window Quick Tile "+d)
w(K,"Window to Next Screen"); w(K,"Window to Previous Screen")
drop("ksmserver","Lock Session","Meta+L"); want[("ksmserver","Lock Session")].append(key("Ctrl+Alt+L"))
w("org.kde.dolphin.desktop","_launch","Meta+N")
drop("org.kde.plasma-systemmonitor.desktop","_launch","Meta+Esc")
add("org.kde.konsole.desktop","_launch","Meta+Return"); add("org.kde.krunner.desktop","_launch","Meta+Space")
add(K,"Window Close","Meta+Shift+Q"); w(K,"Window Fullscreen","Meta+F")
add("ksmserver","Log Out","Meta+Esc","Meta+Shift+E")
add("org.kde.spectacle.desktop","RectangularRegionScreenShot","Meta+Shift+T")
add("org_kde_powerdevil","powerProfile","Meta+Shift+P")
for i in range(1,11):
    n=str(i%10); w(K,f"Switch to Desktop {i}","Meta+"+n)
    w(K,f"Window to Desktop {i}","Meta+Shift+"+n,"Meta+"+"!@#$%^&*()"[i-1],*(["Meta+DeadCirc"] if n=="6" else []))
for d,l in(("Left","H"),("Down","J"),("Up","K"),("Right","L")):
    w(K,"KrohnkiteFocus"+d,"Meta+"+l,"Meta+"+d); w(K,"KrohnkiteShift"+d,"Meta+Shift+"+l,"Meta+Shift+"+d)
for a,l,d in(("KrohnkiteShrinkWidth","H","Left"),("KrohnkiteGrowHeight","J","Down"),("KrohnkiteShrinkHeight","K","Up"),("KrohnkitegrowWidth","L","Right")):
    w(K,a,"Meta+Ctrl+"+l,"Meta+Ctrl+"+d)
w(K,"KrohnkiteToggleFloat","Meta+Shift+Space")
w(K,"KrohnkiteColumnsLayout","Meta+E"); w(K,"KrohnkiteStackedLayout","Meta+S"); w(K,"KrohnkiteMonocleLayout","Meta+W")
for a in("FocusNext","FocusPrev","Increase","Decrease","FloatAll","Rotate","RotatePart","SetMaster","TileLayout"): w(K,"Krohnkite"+a)
def apply(t):
    for c,a in t: put(c,a,[])
    for (c,a),ks in t.items():
        if ks: put(c,a,ks)
if mode=="undo": apply(old); sys.exit()
if mode=="apply":
    if not old:
        os.makedirs(os.path.dirname(SAVE),exist_ok=True)
        json.dump([[c,a,get(c,a)] for c,a in want],open(SAVE,"w"))
    apply(want)
bad=0
for (c,a),ks in want.items():
    if set(get(c,a))!=set(ks): bad+=1; print("DIFFERS",c,a,[hex(k) for k in ks],[hex(k) for k in get(c,a)])
print(len(want),"shortcuts,",bad,"wrong")
sys.exit(bad>0)
