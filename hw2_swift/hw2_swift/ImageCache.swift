import UIKit
import CryptoKit

final class ImageCache {
    static let shared = ImageCache()

    private let memory = NSCache<NSString, UIImage>()
    private let fileManager = FileManager.default
    private let directory: URL

    private init() {
        directory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first ?? URL(fileURLWithPath: "/tmp")
    }

    func image(for url: URL, completion: @escaping (UIImage?) -> Void) {
        let key = cacheKey(for: url)
        if let image = memory.object(forKey: key as NSString) {
            completion(image)
            return
        }
        let fileUrl = directory.appendingPathComponent(key)
        DispatchQueue.global(qos: .utility).async {
            if let data = try? Data(contentsOf: fileUrl), let image = UIImage(data: data) {
                self.memory.setObject(image, forKey: key as NSString)
                DispatchQueue.main.async {
                    completion(image)
                }
                return
            }
            let task = URLSession.shared.dataTask(with: url) { data, _, _ in
                guard let data = data, let image = UIImage(data: data) else {
                    DispatchQueue.main.async { completion(nil) }
                    return
                }
                self.memory.setObject(image, forKey: key as NSString)
                try? data.write(to: fileUrl, options: .atomic)
                DispatchQueue.main.async { completion(image) }
            }
            task.resume()
        }
    }

    private func cacheKey(for url: URL) -> String {
        let input = Data(url.absoluteString.utf8)
        let hash = SHA256.hash(data: input)
        return hash.compactMap { String(format: "%02x", $0) }.joined()
    }
}
