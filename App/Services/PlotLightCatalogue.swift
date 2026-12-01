import Foundation
import FadenCore

enum PlotLightCatalogue {
    private static let origin = URL(string: "https://plotlightstudios.com")!

    static func search(query: String, position: CataloguePosition, genre: CharacterGenre) async throws -> CataloguePage {
        let offset = position.cursor.flatMap(Int.init) ?? (position.page - 1) * 24
        guard (0...10_000).contains(offset) else { return CataloguePage(cards: [], hasMore: false) }
        var url = URLComponents(url: origin.appending(path: "api/v1/content"), resolvingAgainstBaseURL: false)!
        url.queryItems = [.init(name: "type", value: "cards"), .init(name: "nsfw", value: "false"),
                          .init(name: "sort", value: "popular"), .init(name: "limit", value: "24"),
                          .init(name: "offset", value: String(offset))]
        if genre == .anime { url.queryItems?.append(.init(name: "tags", value: "origin_fandom")) }
        if !query.isEmpty {
            url.queryItems?.append(.init(name: "q", value: String(query.prefix(200))))
            if query.localizedCaseInsensitiveContains("Tokyo Revengers") {
                url.queryItems?.append(.init(name: "mode", value: "fandoms"))
            }
        } else if genre != .anime, let topic = genre.catalogueTopic {
            url.queryItems?.append(.init(name: "q", value: topic))
            url.queryItems?.append(.init(name: "mode", value: "genres"))
        }
        let root = try HTTP.object(await get(url.url!, maxBytes: 12 * 1024 * 1024))
        guard let rows = root["data"] as? [[String: Any]], let pagination = root["pagination"] as? [String: Any] else {
            throw FadenError.invalidData("PlotLight hat keine lesbare Kartenliste geliefert.")
        }
        var seen = Set<UUID>()
        let cards = rows.compactMap { row -> CharacterCard? in
            guard let raw = row["id"] as? String, let id = UUID(uuidString: raw), seen.insert(id).inserted,
                  row["type"] as? String == "characters",
                  let name = row["name"] as? String, !name.isEmpty else { return nil }
            let creator = row["creator"] as? [String: Any]
            let tags = (row["tags"] as? [[String: Any]] ?? []).compactMap { $0["name"] as? String }
            let image = (row["image_url"] as? String).flatMap { URL(string: $0, relativeTo: origin)?.absoluteURL }
            return CharacterCard(id: "plotlight/" + raw, name: String(name.prefix(160)),
                tagline: CardMarkup.plain(String((row["description"] as? String ?? "").prefix(1_200))),
                tags: tags, avatarURL: image?.scheme == "https" && image?.host == origin.host ? image?.absoluteString : nil,
                sourceURL: origin.appending(path: "discovery/characters/" + raw).absoluteString,
                creator: creator?["name"] as? String ?? creator?["username"] as? String ?? "PlotLight")
        }
        let next = (pagination["next_offset"] as? Int).flatMap { $0 > offset && $0 <= 10_000 ? $0 : nil }
        return CataloguePage(cards: genre == .all ? cards : cards.filter(genre.matches), hasMore: next != nil, nextCursor: next.map(String.init))
    }

    static func detail(_ preview: CharacterCard) async throws -> CharacterCard {
        let id = String(preview.id.dropFirst("plotlight/".count))
        guard UUID(uuidString: id) != nil else { throw FadenError.invalidData("Ungültige PlotLight-Karte.") }
        var url = URLComponents(url: origin.appending(path: "api/v1/content/characters/" + id), resolvingAgainstBaseURL: false)!
        url.queryItems = [.init(name: "format", value: "json3")]
        let data = try await get(url.url!, maxBytes: CardCodec.maximumBytes)
        let exported = try CardCodec.decode(data)
        guard exported.hasDefinition else { throw FadenError.invalidData("Der PlotLight-Export enthält keine Charakterdefinition.") }
        var card = try CardexCatalogueCodec.merging(exported, with: preview)
        card.sourceURL = preview.sourceURL
        return card
    }

    private static func get(_ url: URL, maxBytes: Int) async throws -> Data {
        var request = URLRequest(url: url)
        request.setValue("Kai/1.9", forHTTPHeaderField: "User-Agent")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let (data, response) = try await CatalogueNetwork.session.data(for: request)
        guard let status = (response as? HTTPURLResponse)?.statusCode, status == 200 else {
            throw FadenError.network("PlotLight: Die öffentliche Kartenanfrage ist fehlgeschlagen.")
        }
        guard data.count <= maxBytes else { throw FadenError.invalidData("Die PlotLight-Antwort ist zu groß.") }
        return data
    }
}
