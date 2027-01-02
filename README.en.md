<p align="center"><img src="apps/recordatorios/assets/icono_windows.png" width="112" alt="Recordatorios icon"></p>

<h1 align="center">Recordatorios</h1>

<p align="center">Tasks with lists, subtasks, repeats and alerts, on Windows, Linux, Android and iPhone.</p>

<p align="center"><i>Recordatorios</i> is Spanish for reminders. Part of my productivity apps: <a href="https://github.com/danieldiaz06/calendario">Calendario</a> · <a href="https://github.com/danieldiaz06/recordatorios">Recordatorios</a> · <a href="https://github.com/danieldiaz06/notas">Notas</a>, able to share data through a <a href="https://github.com/danieldiaz06/servidor">server</a>.</p>

<p align="center"><a href="README.md">Leer en español</a></p>

![Recordatorios on Windows](docs/screenshots/recordatorios.png)

It works without an account or a connection, keeping data on your device. To use it on several, it syncs with
**your own** Supabase server, hosted or with Docker ([how to set it up](https://github.com/danieldiaz06/servidor/blob/main/docs/servidor-propio.en.md)),
and shares data with Calendario and Notas. There is no public server: mine is personal.
The interface is in Spanish.

## Download

| System | File | Updates itself |
|---|---|---|
| Windows 10/11 | [Recordatorios-Setup.exe](https://github.com/danieldiaz06/recordatorios/releases/latest/download/Recordatorios-Setup.exe) (per user, no admin rights) | yes |
| Linux (x86_64, glibc 2.35+, GTK 3) | [Recordatorios-x86_64.AppImage](https://github.com/danieldiaz06/recordatorios/releases/latest/download/Recordatorios-x86_64.AppImage) | yes |
| Android 7+ (arm64) | [Recordatorios.apk](https://github.com/danieldiaz06/recordatorios/releases/latest/download/Recordatorios.apk) | yes |
| iPhone | [Recordatorios.ipa](https://github.com/danieldiaz06/recordatorios/releases/latest/download/Recordatorios.ipa) (install with Sideloadly) | no |

Every push to `main` builds the app on GitHub Actions and publishes a new release. The app checks this repository's
releases when it starts and every 6 hours, downloads the new version in the background, verifies its SHA-256 and
switches to it on the next start. It connects to GitHub for that and sends none of your data. On Android the first
update asks for permission; from Android 12 on, later ones install themselves when you leave the app. On Linux, alerts only fire while the app is open.

## Use your data from Claude

With your own server and its [connector installed](https://github.com/danieldiaz06/servidor/blob/main/docs/servidor-propio.en.md#optional), the app can create an MCP connector link so an AI assistant can read and change your data on request.
See the [server](https://github.com/danieldiaz06/servidor) for details.

## Development

Flutter (stable), Riverpod, go_router, Drift and Supabase. `apps/recordatorios` holds the entry point, icon,
widget and the project of each platform; `packages/` holds data, design and screens.
Run `flutter analyze` and `flutter test` in each package. Full documentation (Spanish): [README.md](README.md).

## License

[MIT](LICENSE)
