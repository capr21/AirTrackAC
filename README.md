# AirTrack AC — head tracking con AirPods para Assetto Corsa

```
AirPods 4 ──BT──► iPhone (app AirTrack) ──UDP Wi‑Fi──► PC: OpenTrack ──TrackIR──► Assetto Corsa
```

Windows no puede leer los sensores de los AirPods; solo iOS/macOS. Por eso el iPhone hace de puente.

## Fase A — Probar PC sin iPhone (hoy mismo)

1. Instala **OpenTrack** (github.com/opentrack/opentrack → Releases → `opentrack-*-win32-setup.exe`).
2. En OpenTrack:
   - **Input:** `UDP over network`, puerto `4242`.
   - **Output:** `freetrack 2.0 Enhanced` (activa TrackIR + FreeTrack).
   - Pulsa **Start**.
3. En otra terminal: `node pc/simulate.js` → la cabeza del octopus en OpenTrack debe moverse de lado a lado.
4. Abre Assetto Corsa (cámara de cabina). La vista debe girar sola. Si gira, la mitad PC está lista.
   - Si no gira: en Content Manager → Settings → Assetto Corsa → Controls, revisa que el head tracking (TrackIR) no esté desactivado.

## Fase B — Compilar la app iOS sin Mac

1. Crea un repo en GitHub (puede ser privado) y sube **esta carpeta completa** (`AirTrackAC`).
2. Pestaña **Actions** → el flujo "Build iOS" corre solo (≈5 min).
3. Al terminar, descarga el artifact **AirTrack-ipa** (es un zip con `AirTrack.ipa`).

## Fase C — Instalar en el iPhone desde Windows

1. Instala **iTunes** (versión de apple.com, no la de Microsoft Store) y **Sideloadly** (sideloadly.io).
2. Conecta el iPhone por cable, arrastra `AirTrack.ipa` a Sideloadly, pon tu Apple ID y Start.
   (Tú escribes tu contraseña en Sideloadly; con Apple ID gratis la app dura 7 días y luego se reinstala igual.)
3. En el iPhone:
   - Ajustes → General → VPN y gestión de dispositivos → confía en tu Apple ID.
   - Ajustes → Privacidad y seguridad → **Modo desarrollador** → activar (reinicia).

## Fase D — Probar de verdad

1. Cierra OpenTrack. En la PC: `node pc/monitor.js` → muestra la IP de la PC.
2. Ponte los AirPods (conectados al iPhone), abre AirTrack, escribe esa IP, puerto 4242, **Iniciar**.
   Acepta los permisos de *Movimiento* y *Red local*.
3. El monitor debe mostrar yaw/pitch/roll cambiando al girar la cabeza (~25–100 Hz).
4. Cierra el monitor, abre OpenTrack (Start) y entra a AC.

## Ajustes recomendados en OpenTrack

- **Mapping → Yaw:** curva que amplifique: 20° reales → ~90° en juego (así sigues viendo el monitor).
- **Filter:** `Accela` para quitar temblor.
- **Options → Shortcuts:** asigna una tecla a *Center* (los AirPods tienen deriva en yaw; recentra cada tanto).
- Si un eje va al revés: **Options → Output → Invert** en ese eje.

## Archivos

- `ios/AirTrack/` — app SwiftUI (`HeadTracker.swift` lee `CMHeadphoneMotionManager` y envía UDP).
- `ios/project.yml` — proyecto XcodeGen (se genera en la nube).
- `.github/workflows/build-ios.yml` — compila el `.ipa` sin firmar en macOS de GitHub.
- `pc/simulate.js` — cabeza falsa para probar OpenTrack/AC.
- `pc/monitor.js` — verifica que llegan los paquetes del iPhone.
