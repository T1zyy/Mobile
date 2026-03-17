import Foundation

struct NewsItem {
    let id: UUID
    let title: String
    let abstractText: String
    let source: String
    let publishedAt: Date
    let imageUrl: URL?
}

struct NewsResponse: Decodable {
    let results: [NewsResultItem]
}

struct NewsResultItem: Decodable {
    let title: String
    let abstract: String
    let byline: String
    let published_date: String
    let multimedia: [NewsMedia]?
}

struct NewsMedia: Decodable {
    let url: String
}
