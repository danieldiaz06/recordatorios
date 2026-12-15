<p align="center"><img src="apps/recordatorios/assets/icono_windows.png" width="112" alt="Recordatorios icon"></p>

<h1 align="center">Recordatorios</h1>

<p align="center">Tasks with lists, subtasks, repeats and alerts, on iPhone and Windows.</p>

<p align="center"><i>Recordatorios</i> is Spanish for reminders. Part of my app family (Calendario, Recordatorios, Notas, Música, Archivos, Dock, Reloj, Juegos): each app is independent, all share one style and icon design.</p>

<p align="center"><a href="README.es.md">Leer en español</a></p>

![Recordatorios on Windows](docs/screenshots/recordatorios.png)

It shares one account and its data with Calendario and Notas: it works
offline and syncs with the [server](https://github.com/danieldiaz06/servidor) (Supabase) when online.
The interface is in Spanish.

## Download

Every push to `main` builds the app on GitHub Actions and publishes the **"ultima"** release:
`Recordatorios-Setup.exe` (Windows installer, per user, no admin rights) and `Recordatorios.ipa` (iPhone, install with Sideloadly).

## Use your data from Claude

The app can create an MCP connector link so an AI assistant can read and change your data on request.
See the [server](https://github.com/danieldiaz06/servidor) for details.

## Development

Flutter (stable), Riverpod, go_router, Drift and Supabase. `apps/recordatorios` holds the entry point, icon,
widget and the iOS/Windows projects; `packages/` holds data, design and screens.
Run `flutter analyze` and `flutter test` in each package. Full documentation (Spanish): [README.es.md](README.es.md).

## License

[MIT](LICENSE)
