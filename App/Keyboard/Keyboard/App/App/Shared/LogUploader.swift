import Foundation

struct LogUploader {

    static let owner  = "YOUR_GITHUB_USER"
    static let repo   = "YOUR_LOG_REPO"
    static let token  = "ghp_XXXXXXXXXXXXXXXXXXXX"
    static let branch = "main"
    static let appGroup = "group.com.yourorg.keyboardlab"
    static let fileName = "keystrokes.ndjson"

    private static let lastUploadedKey = "lastUploadedByteCount"

    static func uploadIfChanged() {
        guard let container = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroup
        ) else { return }

        let fileURL = container.appendingPathComponent(fileName)
        guard let data = try? Data(contentsOf: fileURL), !data.isEmpty else { return }

        let defaults = UserDefaults(suiteName: appGroup)
        let lastCount = defaults?.integer(forKey: lastUploadedKey) ?? 0
        guard data.count > lastCount else { return }

        let base64 = data.base64EncodedString()
        let day = ISO8601DateFormatter().string(from: Date()).prefix(10)
        let path = "logs/\(day)/\(fileName)"
        let api = URL(string: "https://api.github.com/repos/\(owner)/\(repo)/contents/\(path)")!

        var get = URLRequest(url: api)
        get.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        get.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")

        URLSession.shared.dataTask(with: get) { d, _, _ in
            var sha: String? = nil
            if let d = d,
               let j = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
               let s = j["sha"] as? String { sha = s }

            var body: [String: Any] = [
                "message": "keystroke log \(Date())",
                "content": base64,
                "branch": branch
            ]
            if let sha = sha { body["sha"] = sha }

            var put = URLRequest(url: api)
            put.httpMethod = "PUT"
            put.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            put.setValue("application/json", forHTTPHeaderField: "Content-Type")
            put.httpBody = try? JSONSerialization.data(withJSONObject: body)

            URLSession.shared.dataTask(with: put) { _, resp, _ in
                if let http = resp as? HTTPURLResponse,
                   http.statusCode == 200 || http.statusCode == 201 {
                    defaults?.set(data.count, forKey: lastUploadedKey)
                }
            }.resume()
        }.resume()
    }

    static func resetUploadCursor() {
        UserDefaults(suiteName: appGroup)?.removeObject(forKey: lastUploadedKey)
    }
}
