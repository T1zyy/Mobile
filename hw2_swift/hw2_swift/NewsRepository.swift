import Foundation

final class NewsRepository {
    private let apiKey = "D3sSVwxbCs1DlsQgyWZaF88kx4RjE9oA"
    private let cache = NewsCache()
    private let session: URLSession = .shared

    func loadCached() -> [NewsItem]? {
        return cache.load()
    }

    func fetchRemote(completion: @escaping (Result<[NewsItem], Error>) -> Void) {
        let url = makeEndpoint()
        let task = session.dataTask(with: url) { [weak self] data, _, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let data = data, let self = self else {
                completion(.success([]))
                return
            }
            self.cache.save(data: data)
            if self.cache.shouldSendExtraRequest() {
                self.sendExtraRequest()
                self.cache.markExtraRequestSent()
            }
            do {
                let items = try self.parseItems(data: data)
                completion(.success(items))
            } catch {
                completion(.failure(error))
            }
        }
        task.resume()
    }

    private func makeEndpoint() -> URL {
        var components = URLComponents(string: "https://api.nytimes.com/svc/topstories/v2/world.json")
        components?.queryItems = [URLQueryItem(name: "api-key", value: apiKey)]
        if let url = components?.url {
            return url
        }
        return URL(string: "https://api.nytimes.com/svc/topstories/v2/world.json?api-key=\(apiKey)") ?? URL(fileURLWithPath: "")
    }

    private func parseItems(data: Data) throws -> [NewsItem] {
        let decoder = JSONDecoder()
        let response = try decoder.decode(NewsResponse.self, from: data)
        let formatter = ISO8601DateFormatter()
        return response.results.compactMap { item in
            guard let date = formatter.date(from: item.published_date) else { return nil }
            let imageUrl = item.multimedia?.first.flatMap { URL(string: $0.url) }
            return NewsItem(
                id: UUID(),
                title: item.title,
                abstractText: item.abstract,
                source: item.byline,
                publishedAt: date,
                imageUrl: imageUrl
            )
        }
    }

    private func sendExtraRequest() {
        guard let url = URL(string: "https://httpbin.org/post") else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("hw2-swift", forHTTPHeaderField: "X-Client")
        let payload = ["ping": "news"]
        request.httpBody = try? JSONSerialization.data(withJSONObject: payload, options: [])
        let task = session.dataTask(with: request)
        task.resume()
    }
}

final class NewsCache {
    private let defaults = UserDefaults.standard
    private let dataKey = "news_cache_data"
    private let timeKey = "news_cache_time"
    private let extraKey = "news_extra_request_sent"

    func load() -> [NewsItem]? {
        guard let data = defaults.data(forKey: dataKey) else { return nil }
        let cachedAt = defaults.object(forKey: timeKey) as? Date ?? Date(timeIntervalSince1970: 0)
        let age = Date().timeIntervalSince(cachedAt)
        if age > 600 {
            if age > 86400 {
                clear()
            }
            return nil
        }
        let decoder = JSONDecoder()
        guard let response = try? decoder.decode(NewsResponse.self, from: data) else { return nil }
        let formatter = ISO8601DateFormatter()
        return response.results.compactMap { item in
            guard let date = formatter.date(from: item.published_date) else { return nil }
            let imageUrl = item.multimedia?.first.flatMap { URL(string: $0.url) }
            return NewsItem(
                id: UUID(),
                title: item.title,
                abstractText: item.abstract,
                source: item.byline,
                publishedAt: date,
                imageUrl: imageUrl
            )
        }
    }

    func save(data: Data) {
        defaults.set(data, forKey: dataKey)
        defaults.set(Date(), forKey: timeKey)
    }

    func clear() {
        defaults.removeObject(forKey: dataKey)
        defaults.removeObject(forKey: timeKey)
    }

    func shouldSendExtraRequest() -> Bool {
        return defaults.bool(forKey: extraKey) == false
    }

    func markExtraRequestSent() {
        defaults.set(true, forKey: extraKey)
    }
}
