<p align="center"><img src="apps/recordatorios/assets/icono_windows.png" width="112" alt="Icono de Recordatorios"></p>

<h1 align="center">Recordatorios</h1>

<p align="center">Tareas con listas, subtareas, repeticiones y avisos, en iPhone y Windows.</p>

<p align="center">Forma parte de mis apps de productividad: <a href="https://github.com/danieldiaz06/calendario">Calendario</a> · <a href="https://github.com/danieldiaz06/recordatorios">Recordatorios</a> · <a href="https://github.com/danieldiaz06/notas">Notas</a>, que comparten cuenta y datos a través de su <a href="https://github.com/danieldiaz06/servidor">servidor</a>.</p>

<p align="center"><a href="README.en.md">Read in English</a></p>

![Recordatorios en Windows](docs/screenshots/recordatorios.png)

Comparte cuenta y datos con Calendario y Notas: funciona sin conexión
y se sincroniza con el servidor ([servidor](https://github.com/danieldiaz06/servidor), Supabase)
cuando hay red.

## Descargar

Cada push a `main` compila la app en GitHub Actions y publica la versión **"ultima"** en *Releases*:
`Recordatorios-Setup.exe` (Windows) y `Recordatorios.ipa` (iPhone).

## Instalar en Windows

1. Descarga `Recordatorios-Setup.exe` y ábrelo. Si aparece SmartScreen, pulsa "Más información" → "Ejecutar de todas formas" (el instalador no está firmado).
2. Se instala solo para tu usuario (no pide administrador) y crea la app en el menú Inicio; el icono del escritorio es opcional.
3. Para actualizar, abre el instalador nuevo: sustituye la versión anterior y conserva tus datos.
4. Para desinstalar: Configuración → Aplicaciones → Aplicaciones instaladas.

## Instalar en iPhone (con Sideloadly y un Apple ID gratuito)

1. Instala Sideloadly (sideloadly.io) e iTunes de Apple (no la versión de la Microsoft Store) en el PC.
2. Conecta el iPhone por cable y acepta "Confiar en este ordenador".
3. Arrastra el `.ipa` a Sideloadly, escribe tu Apple ID y pulsa *Start*.
4. En el iPhone: Ajustes → General → VPN y gestión de dispositivos → tu Apple ID → *Confiar*.
5. En iOS 16 o posterior, activa Ajustes → Privacidad y seguridad → *Modo de desarrollador* y reinicia.

Con un Apple ID gratuito la app caduca a los **7 días**: vuelve a pasarla con Sideloadly (los datos se conservan).

## Primer uso

Abre la app, pulsa "Crear una cuenta" y escribe tu email y una contraseña (mínimo 6 caracteres). Confirma el email con el enlace que te llega y entra con "Entrar". Usa la misma cuenta en Windows y en iPhone; una vez dentro, funciona también sin conexión.

## Atajos (Windows)

Ctrl+N nuevo · Ctrl+F buscar · Esc cerrar.

## Alarmas

En un recordatorio con hora o un evento con aviso, activa **"Sonar como alarma"**. En iPhone con iOS 26 suena como una alarma del Reloj aunque esté en silencio; en Windows la notificación se queda en pantalla y repite el sonido hasta pulsar "Parar".

En Windows los avisos de los recordatorios los da **Calendario**, que se queda junto al reloj; así no llegan repetidos.

## Usar tus datos desde Claude (u otra IA)

Desde la app (icono del robot, junto a sincronizar) puedes crear un enlace de conector MCP para que tu
asistente vea y cambie tus datos. Cómo funciona y cómo añadirlo: [servidor](https://github.com/danieldiaz06/servidor).

## Desarrollo

- Flutter estable, Riverpod, go_router, Drift, Supabase, flutter_local_notifications.
- `apps/recordatorios`: el `main.dart`, el icono, el widget y las carpetas de iPhone y Windows.
- `packages/`: datos (base de datos local y sincronización), diseño (tema y componentes) y pantallas.
- `flutter analyze` y `flutter test` desde cada paquete; capturas con `CAPTURAS=1 flutter test --update-goldens` en `packages/pantallas`.
- Los iconos salen del repo de diseño común (`diseno`).

## Licencia

[MIT](LICENSE)
