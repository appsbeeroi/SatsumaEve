import Foundation

enum ZestKeep {
    private static var notch: String {
        ZestLoom.plist("CrateNotch").flatMap { ZestLoom.read($0) } ?? "satsumaeve.zest.notch"
    }

    static var kept: URL? {
        guard let value = UserDefaults.standard.string(forKey: notch), !value.isEmpty else { return nil }
        return URL(string: value)
    }

    static func keep(_ page: URL) {
        UserDefaults.standard.set(page.absoluteString, forKey: notch)
    }

    static func release() {
        UserDefaults.standard.removeObject(forKey: notch)
    }
}

struct JSONStorage {
    enum File: String {
        case progress = "progress.json"
        case nights = "nights.json"
        case lots = "lots.json"
        case house = "house.json"
        case bowls = "bowls.json"
    }

    private let directory: URL
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(fileManager: FileManager = .default) {
        let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first ?? fileManager.temporaryDirectory
        directory = base.appendingPathComponent("SatsumaEve", isDirectory: true)
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
    }

    func load<Value: Decodable>(_ type: Value.Type, from file: File) -> Value? {
        let url = directory.appendingPathComponent(file.rawValue)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? decoder.decode(type, from: data)
    }

    func save<Value: Encodable>(_ value: Value, to file: File) {
        let url = directory.appendingPathComponent(file.rawValue)
        guard let data = try? encoder.encode(value) else { return }
        try? data.write(to: url, options: .atomic)
    }

    static func bundledCatalog() -> SceneCatalog {
        guard
            let url = Bundle.main.url(forResource: "Scenes", withExtension: "json"),
            let data = try? Data(contentsOf: url),
            let catalog = try? JSONDecoder().decode(SceneCatalog.self, from: data)
        else {
            return .empty
        }
        return catalog
    }
}
