import Foundation

struct MediaItem: Decodable, Identifiable {
    let name: String
    let size: Int
    let mtime: Int
    var id: String { name }

    var sizeText: String {
        let mb = Double(size) / 1024.0 / 1024.0
        return mb >= 1024 ? String(format: "%.1f GB", mb / 1024) : String(format: "%.1f MB", mb)
    }

    var dateText: String {
        let f = DateFormatter()
        f.dateFormat = "M月d日 HH:mm"
        return f.string(from: Date(timeIntervalSince1970: TimeInterval(mtime)))
    }
}

struct MediaList: Decodable {
    let ok: Bool
    let items: [MediaItem]?
    let msg: String?
}

struct CmdResult: Decodable {
    let ok: Bool
    let msg: String?
    let text: String?
}

struct Health: Decodable {
    let ok: Bool
    let app: String?
    let ip: String?
}

enum ApiError: LocalizedError {
    case noBase
    case badURL
    case http(Int)
    case decode(String)

    var errorDescription: String? {
        switch self {
        case .noBase: return "还没填电脑地址，去「设置」里填一下"
        case .badURL: return "地址格式不对"
        case .http(let c): return "服务器返回 \(c)"
        case .decode(let m): return "解析失败：\(m)"
        }
    }
}

enum Api {
    static func makeURL(base: String, path: String, token: String,
                        extra: [URLQueryItem] = []) throws -> URL {
        var b = base.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !b.isEmpty else { throw ApiError.noBase }
        if !(b.hasPrefix("http://") || b.hasPrefix("https://")) { b = "http://" + b }
        while b.hasSuffix("/") { b.removeLast() }
        guard var comps = URLComponents(string: b + path) else { throw ApiError.badURL }
        var items = extra
        let t = token.trimmingCharacters(in: .whitespacesAndNewlines)
        if !t.isEmpty { items.append(URLQueryItem(name: "t", value: t)) }
        if !items.isEmpty { comps.queryItems = items }
        guard let u = comps.url else { throw ApiError.badURL }
        return u
    }

    static func get<T: Decodable>(_ type: T.Type, base: String, path: String, token: String,
                                  extra: [URLQueryItem] = []) async throws -> T {
        let url = try makeURL(base: base, path: path, token: token, extra: extra)
        var req = URLRequest(url: url)
        req.timeoutInterval = 12
        let (data, resp) = try await URLSession.shared.data(for: req)
        if let h = resp as? HTTPURLResponse, h.statusCode >= 400 { throw ApiError.http(h.statusCode) }
        do { return try JSONDecoder().decode(type, from: data) }
        catch { throw ApiError.decode(String(describing: error)) }
    }

    static func post<T: Decodable>(_ type: T.Type, base: String, path: String, token: String,
                                   body: [String: String]) async throws -> T {
        let url = try makeURL(base: base, path: path, token: token)
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.timeoutInterval = 20
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, resp) = try await URLSession.shared.data(for: req)
        if let h = resp as? HTTPURLResponse, h.statusCode >= 400 { throw ApiError.http(h.statusCode) }
        do { return try JSONDecoder().decode(type, from: data) }
        catch { throw ApiError.decode(String(describing: error)) }
    }

    static func streamURL(base: String, name: String, token: String) throws -> URL {
        try makeURL(base: base, path: "/stream", token: token,
                    extra: [URLQueryItem(name: "name", value: name)])
    }
}
