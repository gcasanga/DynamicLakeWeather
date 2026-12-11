# Weather Island — DynamicLake Plugin

[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-gcasanga-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/gcasanga)

![Compact Live Activity & Pinned Side Capsule](screenshots/live-activity.png)
![Sneak Peek](screenshots/sneak-peek.png)

Live macOS weather plugin for [DynamicLake](https://www.dynamiclake.com) with a **pinned side capsule** next to the Dynamic Island and an **Apple Weather-style expanded Lake** featuring hourly forecast, automatic sunrise/sunset insertion, feels-like range bar, and an **Open Weather** shortcut.

Automatically localizes to **English** or **Spanish** based on your macOS system language. Uses free **Open-Meteo** and **BigDataCloud** reverse geocoding (zero API keys required).

---

## Features (English)

- **Pinned Next to the Dynamic Island:** Uses `priority: low` + `extraLiveActivity` so it stays permanently pinned in the side capsule (`12°` or weather icon) whenever Music, Battery, or other live activities occupy the main island.
- **Apple Weather-Style Expanded Lake:**
  - Exact town/city name (e.g., `Tres Cantos`) with GPS indicator + large temperature, condition, and `H:` / `L:`.
  - **Feels Like** indicator with temperature delta (`↑3°`) and daily range progress bar + rain probability.
  - **5-slot hourly forecast strip** that automatically inserts **Sunset** or **Sunrise** at its exact local time (`17:47 Sunset`).
  - Bottom bar with **Open Weather** (launches macOS Weather.app) and **Refresh**.
- **Privacy & Fallback:** Uses DynamicLake's official `location` permission (`getLocation`), and works seamlessly with manual city presets if you decline location access.
- **Universal Binary:** `arm64` + `x86_64`.

## Características (Español)

- **Fijo al lado de la Dynamic Island:** permanece anclado en la cápsula lateral (`extraLiveActivity`) mostrando la temperatura (`12°`) o el icono del clima cuando música, batería o mensajes ocupan la isla principal.
- **Lake expandido estilo Tiempo de Apple:** localidad exacta + temperatura grande + condición + Máx/Mín, barra de sensación térmica con diferencia (`↑3°`) y probabilidad de lluvia, tira de pronóstico horario (5 columnas con **Atardecer / Amanecer** insertados automáticamente en su hora exacta) y botón **Abrir Tiempo**.
- **Sin API key:** datos gratuitos de Open-Meteo y geolocalización oficial de DynamicLake (con selector manual de ciudades como respaldo).

### Install / Instalación

1. Download and unzip `WeatherIsland-1.1.0.zip` (or run `./build.sh`).
2. Open **DynamicLake Pro / Playground → Settings → Plugins → + Install Local**.
3. Select `WeatherIsland.dynamiclakeplugin`.

## Support / Apoyar

If you find this plugin useful, consider supporting its development:

[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-gcasanga-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/gcasanga)

## License

MIT © [gcasanga](https://github.com/gcasanga)
