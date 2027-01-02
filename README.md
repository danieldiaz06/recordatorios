<p align="center"><img src="apps/recordatorios/assets/icono_windows.png" width="112" alt="Icono de Recordatorios"></p>

<h1 align="center">Recordatorios</h1>

<p align="center">Tareas con listas, subtareas, repeticiones y avisos, en Windows, Linux, Android y iPhone.</p>

<p align="center">Forma parte de mis apps de productividad: <a href="https://github.com/danieldiaz06/calendario">Calendario</a> · <a href="https://github.com/danieldiaz06/recordatorios">Recordatorios</a> · <a href="https://github.com/danieldiaz06/notas">Notas</a>, que pueden compartir datos a través de un <a href="https://github.com/danieldiaz06/servidor">servidor</a>.</p>

<p align="center"><a href="README.en.md">Read in English</a></p>

![Recordatorios en Windows](docs/screenshots/recordatorios.png)

Funciona sin cuenta ni conexión, con los datos solo en tu dispositivo. Si la quieres en varios, se sincroniza con
**tu propio servidor** Supabase, en su web o con Docker ([cómo montarlo](https://github.com/danieldiaz06/servidor/blob/main/docs/servidor-propio.md)),
y comparte datos con Calendario y Notas.

## Descargar

| Sistema | Archivo | Se actualiza sola |
|---|---|---|
| Windows 10/11 | [Recordatorios-Setup.exe](https://github.com/danieldiaz06/recordatorios/releases/latest/download/Recordatorios-Setup.exe) | sí |
| Linux (x86_64) | [Recordatorios-x86_64.AppImage](https://github.com/danieldiaz06/recordatorios/releases/latest/download/Recordatorios-x86_64.AppImage) | sí |
| Android 7 o posterior (arm64) | [Recordatorios.apk](https://github.com/danieldiaz06/recordatorios/releases/latest/download/Recordatorios.apk) | sí |
| iPhone | [Recordatorios.ipa](https://github.com/danieldiaz06/recordatorios/releases/latest/download/Recordatorios.ipa) | no |

Cada push a `main` compila la app en GitHub Actions y publica una versión nueva en *Releases*.

### Actualización automática

Al abrirse y cada 6 horas, la app mira en las *Releases* de este repositorio si hay una versión nueva. Si la hay, la
descarga en segundo plano, comprueba su SHA-256 y la pone al volver a abrir la app, o al momento con *Reiniciar y
actualizar*, abajo en la barra lateral. Para eso se conecta a GitHub; no envía ningún dato tuyo.
En Android, la primera actualización pide permiso; desde Android 12 las siguientes se instalan solas al salir de la app.

## Instalar en Windows

1. Descarga `Recordatorios-Setup.exe` y ábrelo. Si aparece SmartScreen, pulsa "Más información" → "Ejecutar de todas formas" (el instalador no está firmado).
2. Se instala solo para tu usuario (no pide administrador) y crea la app en el menú Inicio; el icono del escritorio es opcional.
3. Se actualiza sola y conserva tus datos.
4. Para desinstalar: Configuración → Aplicaciones → Aplicaciones instaladas.

## Instalar en Linux

1. Descarga `Recordatorios-x86_64.AppImage` y dale permiso para ejecutarse: `chmod +x Recordatorios-x86_64.AppImage`.
2. Ábrelo. No se instala nada: la app es ese archivo. Déjalo en una carpeta tuya (por ejemplo `~/Aplicaciones`) para que pueda actualizarse.

Necesita GTK 3 y glibc 2.35 o posterior (Ubuntu 22.04, Debian 12, Fedora 36, Arch…). Los avisos solo llegan con la app abierta: en Linux no se queda en segundo plano al cerrar la ventana.

## Instalar en Android

1. Descarga `Recordatorios.apk` en el móvil y ábrelo. Android pide permitir la instalación desde el navegador.
2. Si Play Protect avisa, es porque la app no está en Google Play.

## Instalar en iPhone (con Sideloadly y un Apple ID gratuito)

1. Instala Sideloadly (sideloadly.io) e iTunes de Apple (no la versión de la Microsoft Store) en el PC.
2. Conecta el iPhone por cable y acepta "Confiar en este ordenador".
3. Arrastra el `.ipa` a Sideloadly, escribe tu Apple ID y pulsa *Start*.
4. En el iPhone: Ajustes → General → VPN y gestión de dispositivos → tu Apple ID → *Confiar*.
5. En iOS 16 o posterior, activa Ajustes → Privacidad y seguridad → *Modo de desarrollador* y reinicia.

Con un Apple ID gratuito la app caduca a los **7 días**: vuelve a pasarla con Sideloadly (los datos se conservan).

## Primer uso

La primera vez eliges dónde guardar los datos:

- **Usar en este dispositivo**: sin cuenta, lista al momento. Sin servidor, cada app guarda lo suyo: Calendario no ve los recordatorios de Recordatorios.
- **Sincronizar con mi servidor**: pega la dirección y la clave pública de tu Supabase ([guía](https://github.com/danieldiaz06/servidor/blob/main/docs/servidor-propio.md)) y entra con tu cuenta.

Se puede cambiar después desde la barra lateral, abajo; lo que ya tenías se sube al entrar. Para otro dispositivo, pulsa
«Sincronizado» › «Copiar código para otro dispositivo». No hay un servidor público: el mío es personal.

## Atajos (Windows y Linux)

Ctrl+N nuevo · Ctrl+F buscar · Esc cerrar.

## Alarmas

En un recordatorio con hora o un evento con aviso, activa **"Sonar como alarma"**. En iPhone con iOS 26 suena como una alarma del Reloj aunque esté en silencio; en Windows la notificación se queda en pantalla y repite el sonido hasta pulsar "Parar".

En Windows los avisos de los recordatorios los da **Calendario**, que se queda junto al reloj; así no llegan repetidos.

## Usar tus datos desde Claude (u otra IA)

Con tu servidor y el [conector instalado](https://github.com/danieldiaz06/servidor/blob/main/docs/servidor-propio.md#opcional-conectar-tu-ia-mcp), desde la app (icono del robot, junto a sincronizar) puedes crear un enlace de conector MCP para que tu
asistente vea y cambie tus datos. Cómo funciona y cómo añadirlo: [servidor](https://github.com/danieldiaz06/servidor).

## Desarrollo

- Flutter estable, Riverpod, go_router, Drift, Supabase, flutter_local_notifications.
- `apps/recordatorios`: el `main.dart`, el icono, el widget y las carpetas de cada sistema.
- `packages/`: datos (base de datos local y sincronización), diseño (tema y componentes) y pantallas.
- `flutter analyze` y `flutter test` desde cada paquete; capturas con `CAPTURAS=1 flutter test --update-goldens` en `packages/pantallas`.
- Los iconos salen del repo de diseño común (`diseno`).

## Licencia

[MIT](LICENSE)
