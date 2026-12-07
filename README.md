# Skoletime – timeregistrering for ansatte i skolen (iOS-prototype)

Skoletime er en prototype av en iPhone-app der assistenter og andre ansatte i Oslo-skolen fører arbeidstimer, overtid og mindre tid. Ledere og administratorer skal kunne følge med på timene. Appen er skrevet i SwiftUI med Firebase som backend og en forberedt innlogging med FEIDE.

Jeg lagde den i november 2024. Den er blant de første appene jeg bygde, og er med her for å vise hvor jeg startet. Den er **ikke ferdig**: skjermene finnes, men de er ikke koblet sammen, og timene lagres bare i minnet (se [Status](#status)).

## Slik ser det ut

[![Gjennomgang av skjermene i demo-modus](docs/bilder/skoletime_flyt.gif)](docs/bilder/skoletime_flyt.mp4)

*Opptak fra iOS-simulatoren i demo-modus. Klikk for MP4.*

| Innlogging | Kalender | Uke | Registrer timer |
|---|---|---|---|
| ![Innlogging](docs/bilder/01_innlogging.png) | ![Kalender](docs/bilder/02_kalender.png) | ![Uke](docs/bilder/03_uke.png) | ![Registrer timer](docs/bilder/04_registrer_timer.png) |

| Varsler | Admin: nøkkeltall | Admin: roller og varsler |
|---|---|---|
| ![Varsler](docs/bilder/05_varsler.png) | ![Admin](docs/bilder/06_admin.png) | ![Admin, rullet ned](docs/bilder/07_admin_roller.png) |

All data på bildene er oppdiktet og kommer fra demo-modusen.

## Hva prototypen inneholder

- **Timeføring:** ordinære timer, overtid og mindre tid, hver med start og slutt. Overtid og mindre tid krever en begrunnelse.
- **Oversikter:** dag, uke, måned og en kalender som markerer dager med registrerte timer.
- **Faste vakter:** ukedager med faste tider, lagt inn fra profilen.
- **Roller:** assistent, skoleledelse og administrator, hver med sitt sett av tillatelser (`Models/UserRole.swift`).
- **Admin:** nøkkeltall og diagrammer laget med Swift Charts, rapportvalg (brukeraktivitet, timer, skoleoversikt) og brukeradministrasjon.
- **Innlogging:** e-post og passord via Firebase Auth, og en FEIDE-innlogging som foreløpig er en mock.

## Kjør demoen

Krever Xcode 16 eller nyere og en simulator med iOS 18.1 eller nyere. Firebase-pakkene hentes med Swift Package Manager.

1. Åpne `Skoletime.xcodeproj`.
2. Velg *Product → Scheme → Edit Scheme… → Run → Arguments* og legg til `-demo` under *Arguments Passed On Launch*.
3. Kjør på en simulator.

Fra terminalen:

```bash
xcodebuild -project Skoletime.xcodeproj -scheme Skoletime \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  -derivedDataPath build CODE_SIGNING_ALLOWED=NO build
xcrun simctl install booted build/Build/Products/Debug-iphonesimulator/Skoletime.app
xcrun simctl launch booted no.Skoletime -demo            # -demoTab 0–4 velger startfane
```

I demo-modus starter ikke Firebase. Appen viser de eksisterende skjermene i et fanegalleri med testdata. Uten `-demo` starter appen på innloggingsskjermen, og da trengs et eget Firebase-prosjekt: bytt ut plassholderen `SkoletimeUITests/GoogleService-Info.plist` med din egen fil.

## Status

Dette er prototypen slik den var etter noen dager i november 2024, med ett unntak: demo-modusen beskrevet under. Det som mangler eller er feil:

- `MainView` i `ContentView.swift` har bare toppfeltet. Dag-, uke-, måneds- og kalendervisningen er ikke lagt inn i den.
- `LoginViewModel` får sin egen `AppStateManager` i stedet for den som deles i appen. Selv en vellykket innlogging bytter derfor ikke skjerm.
- Brukere lagres i Firestore (`Services/FirebaseService.swift`), men timene ligger bare i minnet (`TimeManager`). `DatabaseImpl` og `AdminRepository` returnerer tomme svar (TODO).
- FEIDE-innloggingen (`Authentication/FeideAuth.swift`) gir en fast testbruker. OAuth-flyten og lagringen av tokens i nøkkelringen er ikke skrevet. Klient-ID og hemmelighet er plassholdere.
- Testmålene inneholder bare Xcode-malene, uten egne tester.

## Om koden

- **Skrevet av:** meg, med AI-assistanse i Cursor.
- **Periode og omfang:** 20.–22. november 2024, rundt 2 700 linjer Swift.
- **Kilde:** et lokalt repo med én commit (20. november 2024). Det meste av koden lå ucommittet i arbeidskopien. Historikken er ikke med.
- **Endringer fra originalen, lagt til i 2026 for dette repoet:**
  - `Skoletime/Demo/`: demo-modus med testdata og fanegalleriet (rundt 130 linjer).
  - Små tillegg for demo-modus i `SkoletimeApp.swift` og `AppDelegate.swift` (hopper over Firebase), og i `AdminRepository.swift` (testdata).
  - Den ekte `GoogleService-Info.plist` er byttet ut med en plassholder, og utviklerteamet i Xcode-prosjektet er fjernet.
- **Ikke med:** Firebase-nøkler, brukerdata eller annen konfigurasjon fra Firebase-prosjektet.

## Lisens

[MIT](LICENSE)
