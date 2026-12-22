import AppKit
import Foundation

// MARK: - Localization (EN / ES auto-detected)

enum L10n {
    static let isSpanish: Bool = {
        (Locale.preferredLanguages.first ?? "en").lowercased().hasPrefix("es")
    }()

    static var title: String { isSpanish ? "Clima" : "Weather" }
    static var feelsLike: String { isSpanish ? "Sensación" : "Feels Like" }
    static var high: String { isSpanish ? "Máx" : "H" }
    static var low: String { isSpanish ? "Mín" : "L" }
    static var sunset: String { isSpanish ? "Atardecer" : "Sunset" }
    static var sunrise: String { isSpanish ? "Amanecer" : "Sunrise" }
    static var openWeather: String { isSpanish ? "Abrir Tiempo" : "Open Weather" }
    static var rain: String { isSpanish ? "Lluvia" : "Rain" }
    static var langCode: String { isSpanish ? "es" : "en" }

    static func condition(for wmoCode: Int, isDay: Bool) -> String {
        switch wmoCode {
        case 0: return isSpanish ? (isDay ? "Soleado" : "Despejado") : (isDay ? "Sunny" : "Clear")
        case 1: return isSpanish ? "Mayormente despejado" : "Mostly Clear"
        case 2: return isSpanish ? "Parcialmente nublado" : "Partly Cloudy"
        case 3: return isSpanish ? "Nublado" : "Cloudy"
        case 45, 48: return isSpanish ? "Niebla" : "Fog"
        case 51, 53, 55: return isSpanish ? "Llovizna" : "Drizzle"
        case 56, 57: return isSpanish ? "Llovizna helada" : "Freezing Drizzle"
        case 61, 63, 65: return isSpanish ? "Lluvia" : "Rain"
        case 66, 67: return isSpanish ? "Lluvia helada" : "Freezing Rain"
        case 71, 73, 75, 77: return isSpanish ? "Nieve" : "Snow"
        case 80, 81, 82: return isSpanish ? "Chubascos" : "Showers"
        case 85, 86: return isSpanish ? "Nieve" : "Snow Showers"
        case 95: return isSpanish ? "Tormenta" : "Thunderstorm"
        case 96, 99: return isSpanish ? "Granizo" : "Hail Storm"
        default: return isSpanish ? "Variable" : "Variable"
        }
    }
}

// MARK: - Models

struct CityPreset {
    let name: String
    let lat: Double
    let lon: Double

    static let presets: [String: CityPreset] = [
        "Madrid": CityPreset(name: "Madrid", lat: 40.4168, lon: -3.7038),
        "Tres Cantos": CityPreset(name: "Tres Cantos", lat: 40.6067, lon: -3.7064),
        "Barcelona": CityPreset(name: "Barcelona", lat: 41.3874, lon: 2.1686),
        "Valencia": CityPreset(name: "Valencia", lat: 39.4699, lon: -0.3763),
        "Buenos Aires": CityPreset(name: "Buenos Aires", lat: -34.6037, lon: -58.3816),
        "Bogotá": CityPreset(name: "Bogotá", lat: 4.7110, lon: -74.0721),
        "Ciudad de México": CityPreset(name: "Ciudad de México", lat: 19.4326, lon: -99.1332),
        "Santiago": CityPreset(name: "Santiago", lat: -33.4489, lon: -70.6693),
        "Lima": CityPreset(name: "Lima", lat: -12.0464, lon: -77.0428),
        "Miami": CityPreset(name: "Miami", lat: 25.7617, lon: -80.1918),
        "New York": CityPreset(name: "New York", lat: 40.7128, lon: -74.0060),
        "London": CityPreset(name: "London", lat: 51.5072, lon: -0.1276),
        "Paris": CityPreset(name: "Paris", lat: 48.8566, lon: 2.3522),
        "Tokyo": CityPreset(name: "Tokyo", lat: 35.6762, lon: 139.6503)
    ]
}

struct ForecastSlot: Equatable {
    let label: String          // e.g. "15", "16", "17:47", "18"
    let systemImage: String    // e.g. "sun.max.fill", "sunset.fill"
    let iconTint: String
    let valueText: String      // e.g. "12°", "Sunset"
    let isSolarEvent: Bool
}

struct WeatherData: Equatable {
    let cityName: String
    let isGPSLocation: Bool
    let tempC: Double
    let feelsLikeC: Double
    let highC: Double
    let lowC: Double
    let humidity: Int
    let windKmh: Double
    let rainChance: Int
    let weatherCode: Int
    let isDay: Bool
    let hourlySlotsC: [RawHourlySlot]

    struct RawHourlySlot: Equatable {
        let sortKey: String        // "YYYY-MM-DDTHH:MM"
        let label: String          // "15" or "17:47"
        let tempC: Double?
        let weatherCode: Int
        let isDay: Bool
        let solarEvent: String?    // "sunrise" | "sunset" | nil
    }

    func displayTemp(_ celsius: Double, fahrenheit: Bool) -> Int {
        let val = fahrenheit ? (celsius * 9.0 / 5.0 + 32.0) : celsius
        return Int(val.rounded())
    }

    static func symbol(for code: Int, isDay: Bool) -> (image: String, tint: String) {
        switch code {
        case 0: return isDay ? ("sun.max.fill", "yellow") : ("moon.stars.fill", "indigo")
        case 1, 2: return isDay ? ("cloud.sun.fill", "yellow") : ("cloud.moon.fill", "indigo")
        case 3: return ("cloud.fill", "gray")
        case 45, 48: return ("cloud.fog.fill", "gray")
        case 51...57: return ("cloud.drizzle.fill", "cyan")
        case 61...67, 80...82: return ("cloud.rain.fill", "blue")
        case 71...77, 85, 86: return ("cloud.snow.fill", "cyan")
        case 95...99: return ("cloud.bolt.rain.fill", "purple")
        default: return isDay ? ("cloud.sun.fill", "yellow") : ("cloud.moon.fill", "indigo")
        }
    }

    var systemImage: String { WeatherData.symbol(for: weatherCode, isDay: isDay).image }
    var iconTint: String { WeatherData.symbol(for: weatherCode, isDay: isDay).tint }

    var tempTint: String {
        if tempC <= 5 { return "cyan" }
        if tempC <= 15 { return "blue" }
        if tempC <= 24 { return "green" }
        if tempC <= 31 { return "orange" }
        return "red"
    }

    func renderedSlots(fahrenheit: Bool) -> [ForecastSlot] {
        return hourlySlotsC.prefix(5).map { slot in
            if slot.solarEvent == "sunset" {
                return ForecastSlot(
                    label: slot.label,
                    systemImage: "sunset.fill",
                    iconTint: "orange",
                    valueText: L10n.sunset,
                    isSolarEvent: true
                )
            } else if slot.solarEvent == "sunrise" {
                return ForecastSlot(
                    label: slot.label,
                    systemImage: "sunrise.fill",
                    iconTint: "yellow",
                    valueText: L10n.sunrise,
                    isSolarEvent: true
                )
            } else {
                let sym = WeatherData.symbol(for: slot.weatherCode, isDay: slot.isDay)
                let t = displayTemp(slot.tempC ?? tempC, fahrenheit: fahrenheit)
                return ForecastSlot(
                    label: slot.label,
                    systemImage: sym.image,
                    iconTint: sym.tint,
                    valueText: "\(t)°",
                    isSolarEvent: false
                )
            }
        }
    }
}

struct PluginSettings: Equatable {
    var city: String = "Auto (Location)"
    var units: String = "°C (Celsius)"
    var pinMode: String = "Main Island (Always Visible)"
    var capsuleStyle: String = "Temperature"
    var refreshMinutes: Int = 15

    var useFahrenheit: Bool {
        units.contains("°F") || units.lowercased().contains("fahrenheit")
    }

    var useAutoLocation: Bool {
        city.lowercased().hasPrefix("auto")
    }

    var apiPriority: String {
        let lower = pinMode.lowercased()
        return (lower.contains("main") || lower.contains("principal") || lower.contains("always")) ? "normal" : "low"
    }
}

final class SettingsStore {
    private let path: String?
    private var lastMtime: Date?
    private(set) var current: PluginSettings

    init() {
        self.path = ProcessInfo.processInfo.environment["DYNAMICLAKE_PLUGIN_SETTINGS_PATH"]
        self.current = SettingsStore.readFromEnv()
        _ = reloadIfChanged()
    }

    private static func readFromEnv() -> PluginSettings {
        let env = ProcessInfo.processInfo.environment
        var s = PluginSettings()
        if let v = env["DYNAMICLAKE_SETTING_CITY"], !v.isEmpty { s.city = v }
        if let v = env["DYNAMICLAKE_SETTING_UNITS"], !v.isEmpty { s.units = v }
        if let v = env["DYNAMICLAKE_SETTING_PIN_MODE"], !v.isEmpty { s.pinMode = v }
        if let v = env["DYNAMICLAKE_SETTING_CAPSULE_STYLE"], !v.isEmpty { s.capsuleStyle = v }
        if let v = env["DYNAMICLAKE_SETTING_REFRESH_MINUTES"], let n = Int(v), n >= 10, n <= 60 {
            s.refreshMinutes = n
        }
        return s
    }

    @discardableResult
    func reloadIfChanged() -> Bool {
        guard let p = path, !p.isEmpty else { return false }
        guard let attrs = try? FileManager.default.attributesOfItem(atPath: p),
              let mtime = attrs[.modificationDate] as? Date else { return false }
        if let last = lastMtime, last == mtime { return false }
        lastMtime = mtime

        guard let data = FileManager.default.contents(atPath: p),
              let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let values = root["values"] as? [String: Any] else { return false }

        var updated = current
        if let v = values["city"] as? String { updated.city = v }
        if let v = values["units"] as? String { updated.units = v }
        if let v = values["pinMode"] as? String { updated.pinMode = v }
        if let v = values["capsuleStyle"] as? String { updated.capsuleStyle = v }
        if let v = values["refreshMinutes"] as? Double { updated.refreshMinutes = max(10, min(60, Int(v.rounded()))) }
        else if let v = values["refreshMinutes"] as? Int { updated.refreshMinutes = max(10, min(60, v)) }

        if updated != current {
            current = updated
            return true
        }
        return false
    }
}

// MARK: - Open-Meteo + Reverse Geocoding Fetcher (Free, Zero API Keys)

enum WeatherFetcher {
    private static var geocodeCache: [String: String] = [:]

    static func reverseGeocode(lat: Double, lon: Double, completion: @escaping (String?) -> Void) {
        let key = String(format: "%.2f,%.2f", lat, lon)
        if let cached = geocodeCache[key] {
            completion(cached)
            return
        }
        let geoStr = "https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=\(lat)&longitude=\(lon)&localityLanguage=\(L10n.langCode)"
        guard let url = URL(string: geoStr) else {
            completion(nil)
            return
        }
        var req = URLRequest(url: url, timeoutInterval: 3.5)
        req.setValue("DynamicLakeWeather/1.1", forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: req) { data, _, _ in
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                completion(nil)
                return
            }
            let locality = (json["locality"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let city = (json["city"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            let best = !locality.isEmpty ? locality : (!city.isEmpty ? city : nil)
            if let best = best {
                geocodeCache[key] = best
            }
            completion(best)
        }.resume()
    }

    static func fetch(
        lat: Double,
        lon: Double,
        explicitCityName: String?,
        isGPS: Bool,
        completion: @escaping (WeatherData?) -> Void
    ) {
        let urlStr = "https://api.open-meteo.com/v1/forecast?latitude=\(lat)&longitude=\(lon)&current=temperature_2m,apparent_temperature,relative_humidity_2m,weather_code,is_day,wind_speed_10m&hourly=temperature_2m,weather_code,is_day&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset&timezone=auto&forecast_days=2"
        guard let url = URL(string: urlStr) else {
            completion(nil)
            return
        }

        var req = URLRequest(url: url, timeoutInterval: 8.0)
        req.setValue("DynamicLakeWeather/1.1", forHTTPHeaderField: "User-Agent")
        URLSession.shared.dataTask(with: req) { data, _, _ in
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let current = json["current"] as? [String: Any] else {
                completion(nil)
                return
            }

            let currentTimeStr = (current["time"] as? String) ?? ""
            let tempC = (current["temperature_2m"] as? Double) ?? 0.0
            let feelsC = (current["apparent_temperature"] as? Double) ?? tempC
            let humidity = (current["relative_humidity_2m"] as? Int) ?? Int((current["relative_humidity_2m"] as? Double ?? 0).rounded())
            let code = (current["weather_code"] as? Int) ?? 0
            let isDay = ((current["is_day"] as? Int) ?? 1) == 1
            let wind = (current["wind_speed_10m"] as? Double) ?? 0.0

            var highC = tempC
            var lowC = tempC
            var rain = 0
            var solarEvents: [(time: String, kind: String)] = []

            if let daily = json["daily"] as? [String: Any] {
                if let highs = daily["temperature_2m_max"] as? [Double], let h = highs.first { highC = h }
                if let lows = daily["temperature_2m_min"] as? [Double], let l = lows.first { lowC = l }
                if let probs = daily["precipitation_probability_max"] as? [Int], let p = probs.first { rain = p }
                else if let probs = daily["precipitation_probability_max"] as? [Double], let p = probs.first { rain = Int(p.rounded()) }

                if let sunrises = daily["sunrise"] as? [String] {
                    for s in sunrises where s > currentTimeStr { solarEvents.append((s, "sunrise")) }
                }
                if let sunsets = daily["sunset"] as? [String] {
                    for s in sunsets where s > currentTimeStr { solarEvents.append((s, "sunset")) }
                }
            }

            var combined: [WeatherData.RawHourlySlot] = []
            if let hourly = json["hourly"] as? [String: Any],
               let times = hourly["time"] as? [String],
               let temps = hourly["temperature_2m"] as? [Double],
               let codes = hourly["weather_code"] as? [Int],
               let days = hourly["is_day"] as? [Int] {
                let n = min(times.count, min(temps.count, min(codes.count, days.count)))
                for i in 0..<n {
                    let tStr = times[i]
                    if tStr > currentTimeStr {
                        combined.append(WeatherData.RawHourlySlot(
                            sortKey: tStr,
                            label: extractHourLabel(tStr),
                            tempC: temps[i],
                            weatherCode: codes[i],
                            isDay: days[i] == 1,
                            solarEvent: nil
                        ))
                        if combined.count >= 6 { break }
                    }
                }
            }

            if let lastKey = combined.last?.sortKey {
                for ev in solarEvents where ev.time > currentTimeStr && ev.time <= lastKey {
                    combined.append(WeatherData.RawHourlySlot(
                        sortKey: ev.time,
                        label: extractTimeHM(ev.time),
                        tempC: nil,
                        weatherCode: 0,
                        isDay: ev.kind == "sunrise",
                        solarEvent: ev.kind
                    ))
                }
            }

            combined.sort { $0.sortKey < $1.sortKey }
            let topSlots = Array(combined.prefix(5))

            let cacheKey = String(format: "%.2f,%.2f", lat, lon)
            var city = explicitCityName ?? geocodeCache[cacheKey] ?? ""
            if city.isEmpty, let tz = json["timezone"] as? String,
               let rawCity = tz.split(separator: "/").last {
                city = rawCity.replacingOccurrences(of: "_", with: " ")
            }
            if city.isEmpty { city = L10n.title }

            completion(WeatherData(
                cityName: city,
                isGPSLocation: isGPS,
                tempC: tempC,
                feelsLikeC: feelsC,
                highC: highC,
                lowC: lowC,
                humidity: humidity,
                windKmh: wind,
                rainChance: rain,
                weatherCode: code,
                isDay: isDay,
                hourlySlotsC: topSlots
            ))
        }.resume()
    }

    private static func extractHourLabel(_ iso: String) -> String {
        // "2026-12-10T15:00" -> "15"
        guard let tIdx = iso.firstIndex(of: "T") else { return iso }
        let after = iso[iso.index(after: tIdx)...]
        return String(after.prefix(2))
    }

    private static func extractTimeHM(_ iso: String) -> String {
        // "2026-12-10T17:47" -> "17:47"
        guard let tIdx = iso.firstIndex(of: "T") else { return iso }
        let after = iso[iso.index(after: tIdx)...]
        return String(after.prefix(5))
    }
}

// MARK: - Socket Client

final class DynamicLakeSocketClient {
    private let socketPath: String
    private var fd: Int32 = -1
    private let writeLock = NSLock()
    private let readQueue = DispatchQueue(label: "com.gcasanga.weather.reader")

    var onMessage: (([String: Any]) -> Void)?
    var onDisconnect: (() -> Void)?

    init(socketPath: String) { self.socketPath = socketPath }
    deinit { closeSocket() }

    var isConnected: Bool {
        writeLock.lock()
        defer { writeLock.unlock() }
        return fd >= 0
    }

    func connect() -> Bool {
        writeLock.lock()
        defer { writeLock.unlock() }

        if fd >= 0 { Darwin.close(fd); fd = -1 }

        let newFD = Darwin.socket(AF_UNIX, SOCK_STREAM, 0)
        guard newFD >= 0 else { return false }

        var addr = sockaddr_un()
        addr.sun_family = sa_family_t(AF_UNIX)
        let pathBytes = socketPath.utf8CString
        guard pathBytes.count <= MemoryLayout.size(ofValue: addr.sun_path) else {
            Darwin.close(newFD)
            return false
        }
        withUnsafeMutableBytes(of: &addr.sun_path) { rawBuf in
            for i in 0..<pathBytes.count { rawBuf[i] = UInt8(bitPattern: pathBytes[i]) }
        }

        let addrLen = socklen_t(MemoryLayout<sa_family_t>.size + pathBytes.count)
        let res = withUnsafePointer(to: &addr) { ptr in
            ptr.withMemoryRebound(to: sockaddr.self, capacity: 1) { sockPtr in
                Darwin.connect(newFD, sockPtr, addrLen)
            }
        }
        if res != 0 { Darwin.close(newFD); return false }

        fd = newFD
        startReadLoop(for: newFD)
        return true
    }

    func closeSocket() {
        writeLock.lock()
        let oldFD = fd
        fd = -1
        writeLock.unlock()
        if oldFD >= 0 {
            Darwin.shutdown(oldFD, SHUT_RDWR)
            Darwin.close(oldFD)
        }
    }

    @discardableResult
    func send(_ payload: [String: Any]) -> Bool {
        guard let data = try? JSONSerialization.data(withJSONObject: payload, options: []) else { return false }
        var lengthBE = UInt32(data.count).bigEndian
        var frame = Data(bytes: &lengthBE, count: 4)
        frame.append(data)

        writeLock.lock()
        let currentFD = fd
        writeLock.unlock()
        guard currentFD >= 0 else { return false }

        return frame.withUnsafeBytes { rawBuf -> Bool in
            guard let base = rawBuf.baseAddress else { return false }
            var totalSent = 0
            while totalSent < frame.count {
                let sent = Darwin.send(currentFD, base.advanced(by: totalSent), frame.count - totalSent, 0)
                if sent <= 0 {
                    if errno == EINTR { continue }
                    closeSocket()
                    return false
                }
                totalSent += sent
            }
            return true
        }
    }

    private func startReadLoop(for readFD: Int32) {
        readQueue.async { [weak self] in
            var header = [UInt8](repeating: 0, count: 4)
            while true {
                guard self?.readExact(fd: readFD, into: &header, count: 4) == true else { break }
                let length = Int(UInt32(header[0]) << 24 | UInt32(header[1]) << 16 | UInt32(header[2]) << 8 | UInt32(header[3]))
                if length <= 0 || length > 512 * 1024 { break }
                var body = [UInt8](repeating: 0, count: length)
                guard self?.readExact(fd: readFD, into: &body, count: length) == true else { break }
                if let obj = try? JSONSerialization.jsonObject(with: Data(body)) as? [String: Any] {
                    self?.onMessage?(obj)
                }
            }
            if let self = self {
                self.writeLock.lock()
                let same = (self.fd == readFD)
                if same { Darwin.close(readFD); self.fd = -1 }
                self.writeLock.unlock()
                if same { self.onDisconnect?() }
            }
        }
    }

    private func readExact(fd: Int32, into buffer: inout [UInt8], count: Int) -> Bool {
        var offset = 0
        while offset < count {
            let n = buffer.withUnsafeMutableBytes { rawBuf -> Int in
                guard let base = rawBuf.baseAddress else { return -1 }
                return Darwin.recv(fd, base.advanced(by: offset), count - offset, 0)
            }
            if n < 0 { if errno == EINTR { continue }; return false }
            if n == 0 { return false }
            offset += n
        }
        return true
    }
}

// MARK: - Protocol & Payload Builder

struct ProtocolCapabilities {
    let supportsNumericText: Bool
    let supportsPermissions: Bool
    let supportsLake: Bool
    let supportsLakeLayout: Bool

    static func fromEnvironment() -> ProtocolCapabilities {
        let raw = ProcessInfo.processInfo.environment["DYNAMICLAKE_PLUGIN_FEATURES"] ?? ""
        let set = Set(raw.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) })
        return ProtocolCapabilities(
            supportsNumericText: set.contains("numericText"),
            supportsPermissions: set.contains("permissions"),
            supportsLake: set.contains("lake"),
            supportsLakeLayout: set.contains("lakeLayout")
        )
    }
}

enum PayloadBuilder {
    static let activityID = "weather-island"

    static func buildSurfaces(
        weather: WeatherData,
        settings: PluginSettings,
        caps: ProtocolCapabilities
    ) -> [String: Any] {
        let f = settings.useFahrenheit
        let temp = weather.displayTemp(weather.tempC, fahrenheit: f)
        let high = weather.displayTemp(weather.highC, fahrenheit: f)
        let low = weather.displayTemp(weather.lowC, fahrenheit: f)
        let tempStr = "\(temp)°"
        let condText = L10n.condition(for: weather.weatherCode, isDay: weather.isDay)

        let compactLeft: [String: Any] = [
            "type": "image",
            "source": "sfSymbol",
            "systemImage": weather.systemImage,
            "tint": weather.iconTint
        ]

        let compactRight: [String: Any] = [
            "type": "text",
            "id": "temp-compact",
            "text": tempStr,
            "style": caps.supportsNumericText ? "numeric" : "compact",
            "tint": weather.tempTint
        ]

        let sneakCenterText = "\(weather.cityName) · \(condText) · \(L10n.high):\(high)° \(L10n.low):\(low)°"
        let sneakLeft: [String: Any] = [
            "type": "image",
            "source": "sfSymbol",
            "systemImage": weather.systemImage,
            "tint": weather.iconTint
        ]
        let sneakCenter: [String: Any] = [
            "type": "text",
            "text": sneakCenterText,
            "style": sneakCenterText.count > 26 ? "marquee" : "compact",
            "tint": "white"
        ]
        let sneakRight: [String: Any] = caps.supportsNumericText
            ? ["type": "text", "id": "temp-sneak", "text": tempStr, "style": "numeric", "tint": weather.tempTint]
            : ["type": "image", "source": "sfSymbol", "systemImage": weather.systemImage, "tint": weather.iconTint]

        let extraLeft: [String: Any]
        let capsuleLower = settings.capsuleStyle.lowercased()
        if capsuleLower.contains("icon") || capsuleLower.contains("icono") {
            extraLeft = [
                "type": "image",
                "source": "sfSymbol",
                "systemImage": weather.systemImage,
                "tint": weather.iconTint
            ]
        } else {
            extraLeft = [
                "type": "text",
                "id": "temp-ela",
                "text": tempStr,
                "style": caps.supportsNumericText ? "numeric" : "compact",
                "tint": weather.tempTint
            ]
        }

        return [
            "compactLiveActivity": [
                "leftSlot": compactLeft,
                "rightSlot": compactRight
            ],
            "sneakPeek": [
                "leftSlot": sneakLeft,
                "center": sneakCenter,
                "rightSlot": sneakRight
            ],
            "extraLiveActivity": [
                "leftSlot": extraLeft
            ]
        ]
    }

    static func createCommand(
        requestID: String,
        weather: WeatherData,
        settings: PluginSettings,
        caps: ProtocolCapabilities
    ) -> [String: Any] {
        return [
            "schemaVersion": 1,
            "requestID": requestID,
            "type": "create",
            "activityID": activityID,
            "title": L10n.title,
            "priority": settings.apiPriority,
            "size": "small",
            "surfaces": buildSurfaces(weather: weather, settings: settings, caps: caps)
        ]
    }

    static func updateCommand(
        requestID: String,
        weather: WeatherData,
        settings: PluginSettings,
        caps: ProtocolCapabilities,
        priorityChanged: Bool
    ) -> [String: Any] {
        var cmd: [String: Any] = [
            "schemaVersion": 1,
            "requestID": requestID,
            "type": "update",
            "activityID": activityID,
            "surfaces": buildSurfaces(weather: weather, settings: settings, caps: caps)
        ]
        if priorityChanged { cmd["priority"] = settings.apiPriority }
        return cmd
    }

    static func dismissCommand(requestID: String) -> [String: Any] {
        return [
            "schemaVersion": 1,
            "requestID": requestID,
            "type": "dismiss",
            "activityID": activityID
        ]
    }

    /// Builds an Apple Weather-inspired Lake card:
    /// 1. City + GPS arrow + Large Temp (left) | Weather Icon + Condition + H/L (right)
    /// 2. Feels Like + delta + day temperature range bar
    /// 3. 5-slot hourly forecast strip with automatic Sunset / Sunrise insertion
    /// 4. Bottom bar with "Open Weather" + Refresh button
    static func lakeCommand(
        requestID: String,
        weather: WeatherData,
        settings: PluginSettings,
        caps: ProtocolCapabilities
    ) -> [String: Any] {
        let f = settings.useFahrenheit
        let temp = weather.displayTemp(weather.tempC, fahrenheit: f)
        let feels = weather.displayTemp(weather.feelsLikeC, fahrenheit: f)
        let high = weather.displayTemp(weather.highC, fahrenheit: f)
        let low = weather.displayTemp(weather.lowC, fahrenheit: f)
        let cond = L10n.condition(for: weather.weatherCode, isDay: weather.isDay)

        if !caps.supportsLakeLayout {
            return [
                "schemaVersion": 1,
                "requestID": requestID,
                "type": "lake",
                "lake": [
                    "leftSlot": [
                        "type": "image",
                        "source": "sfSymbol",
                        "systemImage": weather.systemImage,
                        "tint": weather.iconTint
                    ],
                    "title": ["type": "text", "text": "\(weather.cityName) · \(temp)°"],
                    "subtitle": ["type": "text", "text": "\(cond) · \(L10n.high):\(high)° \(L10n.low):\(low)°"],
                    "rightSlot": [
                        "type": "button",
                        "id": "refresh",
                        "systemImage": "arrow.clockwise",
                        "tint": "cyan",
                        "actionID": "refresh"
                    ]
                ]
            ]
        }

        // 1. Top Hero Row
        var cityChildren: [[String: Any]] = [
            ["type": "text", "text": weather.cityName, "weight": "bold", "tint": "white"]
        ]
        if weather.isGPSLocation {
            cityChildren.append([
                "type": "image",
                "source": "sfSymbol",
                "systemImage": "location.fill",
                "tint": "white",
                "size": 12
            ])
        }

        let topRow: [String: Any] = [
            "type": "hstack",
            "alignment": "top",
            "spacing": 8,
            "children": [
                [
                    "type": "vstack",
                    "alignment": "leading",
                    "spacing": 2,
                    "children": [
                        ["type": "hstack", "spacing": 4, "children": cityChildren],
                        ["type": "text", "text": "\(temp)°", "style": "large", "weight": "bold", "tint": "white"]
                    ]
                ],
                ["type": "spacer"],
                [
                    "type": "vstack",
                    "alignment": "trailing",
                    "spacing": 2,
                    "children": [
                        [
                            "type": "image",
                            "source": "sfSymbol",
                            "systemImage": weather.systemImage,
                            "tint": weather.iconTint,
                            "size": 22
                        ],
                        ["type": "text", "text": cond, "style": "compact", "weight": "semibold", "tint": "white"],
                        ["type": "text", "text": "\(L10n.high):\(high)° \(L10n.low):\(low)°", "style": "compact", "tint": "gray"]
                    ]
                ]
            ]
        ]

        // 2. Feels Like + Temperature Range Bar
        let delta = feels - temp
        let deltaText: String
        if delta > 0 { deltaText = " (↑\(delta)°)" }
        else if delta < 0 { deltaText = " (↓\(abs(delta))°)" }
        else { deltaText = "" }

        let rangeSpan = max(1.0, weather.highC - weather.lowC)
        let normProgress = min(1.0, max(0.0, (weather.feelsLikeC - weather.lowC) / rangeSpan))

        let feelsHeader: [String: Any] = [
            "type": "hstack",
            "spacing": 6,
            "children": [
                [
                    "type": "image",
                    "source": "sfSymbol",
                    "systemImage": "thermometer.medium",
                    "tint": "gray",
                    "size": 14
                ],
                [
                    "type": "text",
                    "text": "\(L10n.feelsLike): \(feels)°\(deltaText)",
                    "style": "compact",
                    "weight": "medium",
                    "tint": "white"
                ],
                ["type": "spacer"],
                [
                    "type": "text",
                    "text": "\(L10n.rain) \(weather.rainChance)%",
                    "style": "compact",
                    "tint": weather.rainChance >= 40 ? "cyan" : "gray"
                ]
            ]
        ]

        let rangeBar: [String: Any] = [
            "type": "progress",
            "id": "feels-range",
            "value": normProgress,
            "tint": weather.tempTint,
            "leftText": "\(low)°",
            "rightText": "\(high)°"
        ]

        // 3. Hourly Forecast Strip (5 slots including Sunset/Sunrise)
        let slots = weather.renderedSlots(fahrenheit: f)
        var hourlyChildren: [[String: Any]] = []
        for (idx, slot) in slots.enumerated() {
            let col: [String: Any] = [
                "type": "vstack",
                "alignment": "center",
                "spacing": 4,
                "children": [
                    ["type": "text", "text": slot.label, "style": "compact", "weight": "semibold", "tint": "gray"],
                    ["type": "image", "source": "sfSymbol", "systemImage": slot.systemImage, "tint": slot.iconTint, "size": 18],
                    ["type": "text", "text": slot.valueText, "style": "compact", "weight": "semibold", "tint": "white"]
                ]
            ]
            hourlyChildren.append(col)
            if idx < slots.count - 1 {
                hourlyChildren.append(["type": "spacer"])
            }
        }

        var contentRows: [[String: Any]] = [topRow, feelsHeader, rangeBar]
        if !hourlyChildren.isEmpty {
            contentRows.append([
                "type": "hstack",
                "spacing": 4,
                "padding": ["top": 4],
                "children": hourlyChildren
            ])
        }

        // 4. Bottom Action Bar (Open Weather + Refresh)
        let bottomBar: [String: Any] = [
            "type": "hstack",
            "spacing": 8,
            "children": [
                [
                    "type": "button",
                    "id": "open-weather-app",
                    "title": L10n.openWeather,
                    "systemImage": "cloud.sun.fill",
                    "tint": "cyan",
                    "actionID": "open-weather",
                    "shape": "roundedRect",
                    "size": 24
                ],
                ["type": "spacer"],
                [
                    "type": "button",
                    "id": "refresh-weather",
                    "systemImage": "arrow.clockwise",
                    "tint": "gray",
                    "actionID": "refresh",
                    "shape": "plain",
                    "size": 20
                ]
            ]
        ]

        // Compact DynaGlance design
        let glanceView: [String: Any] = [
            "hideHeader": true,
            "content": [topRow, feelsHeader, rangeBar]
        ]

        return [
            "schemaVersion": 1,
            "requestID": requestID,
            "type": "lake",
            "lake": [
                "hideHeader": true,
                "content": contentRows,
                "bottom": [bottomBar],
                "glance": glanceView
            ]
        ]
    }
}

// MARK: - Controller

final class WeatherController {
    private let client: DynamicLakeSocketClient
    private let settingsStore = SettingsStore()
    private let caps = ProtocolCapabilities.fromEnvironment()
    private let queue = DispatchQueue(label: "com.gcasanga.weather.controller")

    private var reqCounter = 0
    private var isActivityActive = false
    private var isStopping = false
    private var lastWeather: WeatherData?
    private var lastSettings: PluginSettings?
    private var lastFetchDate: Date?
    private var lastGPS: (lat: Double, lon: Double)?
    private var locationPermissionAsked = false
    private var locationTimeoutWorkItem: DispatchWorkItem?
    private var errorBackoffSeconds: Double = 2.0
    private var errorRetryWorkItem: DispatchWorkItem?

    init(socketPath: String) {
        self.client = DynamicLakeSocketClient(socketPath: socketPath)
        self.client.onMessage = { [weak self] msg in self?.handleIncoming(msg) }
        self.client.onDisconnect = { [weak self] in self?.handleDisconnect() }
    }

    private func nextID(_ prefix: String) -> String {
        reqCounter += 1
        return "\(prefix)-\(reqCounter)"
    }

    func start() {
        queue.async { self.ensureConnectedAndRefresh(forceFetch: true) }
    }

    func tick() {
        queue.async {
            autoreleasepool {
                let changed = self.settingsStore.reloadIfChanged()
                let interval = TimeInterval(self.settingsStore.current.refreshMinutes * 60)
                let stale = (self.lastFetchDate == nil) || (Date().timeIntervalSince(self.lastFetchDate!) >= interval)
                if changed {
                    let cityChanged = (self.lastSettings?.city != self.settingsStore.current.city)
                    if cityChanged || stale {
                        self.ensureConnectedAndRefresh(forceFetch: true)
                    } else if let weather = self.lastWeather {
                        self.pushWeather(weather, forceUpdate: true)
                    }
                } else if stale {
                    self.ensureConnectedAndRefresh(forceFetch: true)
                }
            }
        }
    }

    func systemDidWake() {
        queue.asyncAfter(deadline: .now() + 4.0) { [weak self] in
            guard let self = self, !self.isStopping else { return }
            // Re-assert activity after macOS wake so Weather never vanishes after sleep
            self.isActivityActive = false
            if let cached = self.lastWeather {
                self.pushWeather(cached, forceUpdate: true)
            }
            self.ensureConnectedAndRefresh(forceFetch: true)
        }
    }

    func shutdown() {
        queue.sync {
            isStopping = true
            locationTimeoutWorkItem?.cancel()
            errorRetryWorkItem?.cancel()
            if isActivityActive && client.isConnected {
                _ = client.send(PayloadBuilder.dismissCommand(requestID: nextID("dismiss")))
                isActivityActive = false
            }
            client.closeSocket()
        }
    }

    private func handleDisconnect() {
        queue.async { [weak self] in
            guard let self = self, !self.isStopping else { return }
            self.isActivityActive = false
            self.errorRetryWorkItem?.cancel()
            self.errorBackoffSeconds = 2.0
            self.queue.asyncAfter(deadline: .now() + 2.0) { [weak self] in
                self?.ensureConnectedAndRefresh(forceFetch: false)
            }
        }
    }

    private func handleIncoming(_ msg: [String: Any]) {
        guard let type = msg["type"] as? String else { return }

        if type == "ok" {
            queue.async { self.errorBackoffSeconds = 2.0 }
            return
        }

        if type == "error" {
            let reqID = (msg["requestID"] as? String) ?? ""
            let errText = ((msg["error"] as? String) ?? "").lowercased()
            // Never spin-retry on lake, permission, location, or rate-limit errors.
            let isMissingActivityError = reqID.hasPrefix("update-") && (
                errText.contains("not found") ||
                errText.contains("unknown") ||
                errText.contains("no active") ||
                errText.contains("does not exist")
            )
            guard isMissingActivityError else { return }

            queue.async {
                guard !self.isStopping, self.isActivityActive else { return }
                self.isActivityActive = false
                self.errorRetryWorkItem?.cancel()
                let delay = self.errorBackoffSeconds
                self.errorBackoffSeconds = min(60.0, self.errorBackoffSeconds * 2.0)
                let retry = DispatchWorkItem { [weak self] in
                    autoreleasepool {
                        guard let self = self, !self.isStopping, let cached = self.lastWeather else { return }
                        self.pushWeather(cached, forceUpdate: true)
                    }
                }
                self.errorRetryWorkItem = retry
                self.queue.asyncAfter(deadline: .now() + delay, execute: retry)
            }
            return
        }

        if type == "response" {
            let perm = msg["permission"] as? String
            let status = msg["permissionStatus"] as? String
            if perm == "location" {
                queue.async {
                    self.locationTimeoutWorkItem?.cancel()
                    if let loc = msg["location"] as? [String: Any],
                       let lat = loc["latitude"] as? Double,
                       let lon = loc["longitude"] as? Double {
                        self.lastGPS = (lat, lon)
                        self.fetchWeather(lat: lat, lon: lon, explicitCityName: nil, isGPS: true)
                    } else if status == "granted" {
                        self.requestLocationWithTimeout()
                    } else {
                        self.fetchCachedOrFallbackCity()
                    }
                }
            }
        } else if type == "lakeOpened" {
            queue.async {
                if self.caps.supportsLake, let weather = self.lastWeather {
                    _ = self.client.send(PayloadBuilder.lakeCommand(
                        requestID: self.nextID("lake"),
                        weather: weather,
                        settings: self.settingsStore.current,
                        caps: self.caps
                    ))
                }
            }
        } else if type == "action", let actionID = msg["actionID"] as? String {
            if actionID == "refresh" {
                queue.async { self.ensureConnectedAndRefresh(forceFetch: true) }
            } else if actionID == "open-weather" {
                DispatchQueue.main.async {
                    let weatherURL = URL(fileURLWithPath: "/System/Applications/Weather.app")
                    NSWorkspace.shared.openApplication(at: weatherURL, configuration: NSWorkspace.OpenConfiguration())
                }
                queue.async {
                    if self.caps.supportsLakeLayout {
                        _ = self.client.send([
                            "schemaVersion": 1,
                            "requestID": self.nextID("close"),
                            "type": "closeLake"
                        ])
                    }
                }
            }
        }
    }

    private func requestLocationWithTimeout() {
        locationTimeoutWorkItem?.cancel()
        _ = client.send([
            "schemaVersion": 1,
            "requestID": nextID("getloc"),
            "type": "getLocation"
        ])
        let timeout = DispatchWorkItem { [weak self] in
            guard let self = self, !self.isStopping else { return }
            self.fetchCachedOrFallbackCity()
        }
        locationTimeoutWorkItem = timeout
        queue.asyncAfter(deadline: .now() + 4.0, execute: timeout)
    }

    private func fetchCachedOrFallbackCity() {
        if let gps = lastGPS {
            fetchWeather(lat: gps.lat, lon: gps.lon, explicitCityName: nil, isGPS: true)
        } else {
            fetchFallbackCity()
        }
    }

    private func ensureConnectedAndRefresh(forceFetch: Bool) {
        guard !isStopping else { return }
        if !client.isConnected {
            if !client.connect() {
                queue.asyncAfter(deadline: .now() + 2.0) { [weak self] in
                    self?.ensureConnectedAndRefresh(forceFetch: forceFetch)
                }
                return
            }
        }

        let settings = settingsStore.current
        if !forceFetch, let weather = lastWeather {
            pushWeather(weather, forceUpdate: true)
            return
        }

        if settings.useAutoLocation {
            if caps.supportsPermissions {
                if !locationPermissionAsked {
                    locationPermissionAsked = true
                    _ = client.send([
                        "schemaVersion": 1,
                        "requestID": nextID("perm"),
                        "type": "requestPermission",
                        "permission": "location"
                    ])
                } else {
                    requestLocationWithTimeout()
                }
            } else {
                fetchCachedOrFallbackCity()
            }
        } else {
            if let preset = CityPreset.presets[settings.city] {
                fetchWeather(lat: preset.lat, lon: preset.lon, explicitCityName: preset.name, isGPS: false)
            } else {
                fetchFallbackCity()
            }
        }
    }

    private func fetchFallbackCity() {
        let fallback = CityPreset.presets["Madrid"]!
        fetchWeather(lat: fallback.lat, lon: fallback.lon, explicitCityName: fallback.name, isGPS: false)
    }

    private func fetchWeather(lat: Double, lon: Double, explicitCityName: String?, isGPS: Bool) {
        WeatherFetcher.fetch(lat: lat, lon: lon, explicitCityName: explicitCityName, isGPS: isGPS) { [weak self] weather in
            guard let self = self, let weather = weather else { return }
            self.queue.async {
                self.lastFetchDate = Date()
                self.pushWeather(weather, forceUpdate: false)
            }
            if explicitCityName == nil {
                WeatherFetcher.reverseGeocode(lat: lat, lon: lon) { [weak self] town in
                    guard let self = self, let town = town, !town.isEmpty else { return }
                    self.queue.async {
                        guard let current = self.lastWeather, current.cityName != town else { return }
                        let updated = WeatherData(
                            cityName: town,
                            isGPSLocation: current.isGPSLocation,
                            tempC: current.tempC,
                            feelsLikeC: current.feelsLikeC,
                            highC: current.highC,
                            lowC: current.lowC,
                            humidity: current.humidity,
                            windKmh: current.windKmh,
                            rainChance: current.rainChance,
                            weatherCode: current.weatherCode,
                            isDay: current.isDay,
                            hourlySlotsC: current.hourlySlotsC
                        )
                        self.pushWeather(updated, forceUpdate: true)
                    }
                }
            }
        }
    }

    private func pushWeather(_ weather: WeatherData, forceUpdate: Bool) {
        guard !isStopping, client.isConnected else { return }
        let settings = settingsStore.current
        let priorityChanged = (lastSettings != nil && lastSettings?.apiPriority != settings.apiPriority)

        if !isActivityActive {
            let cmd = PayloadBuilder.createCommand(
                requestID: nextID("create"),
                weather: weather,
                settings: settings,
                caps: caps
            )
            if client.send(cmd) {
                isActivityActive = true
                lastWeather = weather
                lastSettings = settings
                if caps.supportsLake {
                    _ = client.send(PayloadBuilder.lakeCommand(requestID: nextID("lake"), weather: weather, settings: settings, caps: caps))
                }
            }
        } else if forceUpdate || priorityChanged || lastWeather != weather || lastSettings != settings {
            let cmd = PayloadBuilder.updateCommand(
                requestID: nextID("update"),
                weather: weather,
                settings: settings,
                caps: caps,
                priorityChanged: priorityChanged
            )
            if client.send(cmd) {
                lastWeather = weather
                lastSettings = settings
                if caps.supportsLake {
                    _ = client.send(PayloadBuilder.lakeCommand(requestID: nextID("lake"), weather: weather, settings: settings, caps: caps))
                }
            }
        }
    }
}

// MARK: - CLI Entry Point

signal(SIGPIPE, SIG_IGN)

if CommandLine.arguments.contains("--test-fetch") {
    let sem = DispatchSemaphore(value: 0)
    WeatherFetcher.fetch(lat: 40.6067, lon: -3.7064, explicitCityName: nil, isGPS: true) { weather in
        if let w = weather {
            let slots = w.renderedSlots(fahrenheit: false).map { "\($0.label)=\($0.valueText)(\($0.systemImage))" }
            print("Fetched OK: \(w.cityName) \(w.tempC)°C Feels=\(w.feelsLikeC)°C H=\(w.highC) L=\(w.lowC)")
            print("Hourly slots:", slots.joined(separator: " | "))
        } else {
            fputs("Fetch failed\n", stderr)
            exit(1)
        }
        sem.signal()
    }
    sem.wait()
    exit(0)
}

guard let socketPath = ProcessInfo.processInfo.environment["DYNAMICLAKE_JSON_SOCKET"], !socketPath.isEmpty else {
    fputs("Error: DYNAMICLAKE_JSON_SOCKET is not set. Run from DynamicLake or pass --test-fetch.\n", stderr)
    exit(1)
}

let controller = WeatherController(socketPath: socketPath)

let sigTerm = DispatchSource.makeSignalSource(signal: SIGTERM, queue: .main)
signal(SIGTERM, SIG_IGN)
sigTerm.setEventHandler { controller.shutdown(); exit(0) }
sigTerm.resume()

let sigInt = DispatchSource.makeSignalSource(signal: SIGINT, queue: .main)
signal(SIGINT, SIG_IGN)
sigInt.setEventHandler { controller.shutdown(); exit(0) }
sigInt.resume()

NSWorkspace.shared.notificationCenter.addObserver(
    forName: NSWorkspace.didWakeNotification,
    object: nil,
    queue: .main
) { _ in
    controller.systemDidWake()
}

let timer = Timer(timeInterval: 5.0, repeats: true) { _ in
    controller.tick()
}
RunLoop.main.add(timer, forMode: .common)

controller.start()
CFRunLoopRun()
