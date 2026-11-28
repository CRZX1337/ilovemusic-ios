# I Love Music – iOS

Native SwiftUI-Radio-App für die Sender von [ilovemusic.de](https://ilovemusic.de).
Liquid Glass, Mini-Player über der Tab-Leiste, 39 Channels mit den offiziellen Logos, Favoriten,
AirPlay, Lock-Screen-Steuerung.

## Installieren mit Feather

Die App wird als **unsignierte IPA** gebaut. iOS startet eine unsignierte App nicht – Feather
signiert sie auf dem Gerät mit deinem Zertifikat und installiert sie dann.

1. IPA herunterladen:
   <https://github.com/CRZX1337/ilovemusic-ios/releases/download/latest/ilovemusic-ios-unsigned.ipa>
2. Feather öffnen, auf **+** tippen und die IPA über die URL oder aus „Dateien" importieren.
3. In Feather ein Zertifikat hinterlegen (Settings → Certificates), falls noch keines vorhanden ist.
4. Signieren und installieren. Danach die App unter Einstellungen → Allgemein →
   VPN & Geräteverwaltung vertrauen.

Ohne eigenes Zertifikat funktioniert Feather auch mit einer freien Apple-ID; solche Signaturen
laufen nach 7 Tagen ab und müssen erneuert werden.

**Voraussetzung:** iOS 26.0 oder neuer.

## Was drin ist

- Channel-Raster mit den offiziellen Sender-Logos und -Markenfarben von ilovemusic.de,
  Genre-Filter und Live-Kanal-Zeile
- Wortmarke als Template-SVG, passt sich Hell- und Dunkelmodus an
- Mini-Player im `tabViewBottomAccessory`, der per `matchedGeometryEffect` in den großen Player aufklappt
- Liquid Glass: `glassEffect`, `GlassEffectContainer`, `glassEffectID`, `.buttonStyle(.glass)`
- AVPlayer, `AVAudioSession .playback`, Hintergrund-Audio, `MPNowPlayingInfoCenter`,
  `MPRemoteCommandCenter`, aktuelle Titel samt Cover aus `playlist.php`, ICY-Metadaten als Rückfallebene
- Favoriten und zuletzt gehörter Sender dauerhaft gespeichert
- Dunkelmodus, Dynamic Type und „Transparenz reduzieren" werden berücksichtigt

## Sender

Alle Streams kommen über `https://play.ilovemusic.de/<mount>/mp3-192/`, das per 302 auf einen
signierten `radiohost.de`-Edge-Server weiterleitet. Alle Sender sind HTTPS-MP3 mit 192 kbit/s,
deshalb braucht die Info.plist keine ATS-Ausnahme.

## Selbst bauen

```
xcodebuild -project ilovemusic-ios.xcodeproj \
  -scheme ilovemusic-ios \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO
```

Für das eigene Gerät genügt es, das Projekt in Xcode zu öffnen und mit einem Development Team
zu signieren.

## Workflow

`.github/workflows/unsigned-ipa.yml` baut bei jedem Push auf `main`, bei Tags `v*` und manuell:

1. Xcode auf dem Runner auswählen
2. Release-Build für `iphoneos` ohne Signatur
3. `Payload/` zippen zur IPA
4. IPA als Artifact ablegen
5. Release veröffentlichen – bei Pushes auf `main` unter dem Tag `latest`, bei Tags unter dem Tag-Namen

Der Link `releases/download/latest/ilovemusic-ios-unsigned.ipa` bleibt damit immer aktuell.

Falls `macos-26` auf deinem Account nicht verfügbar ist, in der Workflow-Datei auf `macos-latest`
wechseln; das Image braucht Xcode 26 oder neuer, weil das Projekt ein Deployment-Target von 26.0 hat.

## Hinweis

Inoffizieller Player. Alle Streams, Namen und Marken gehören der I Love Music Radio GmbH.
