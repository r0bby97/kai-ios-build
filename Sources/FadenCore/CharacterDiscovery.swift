import Foundation

public enum CharacterGenre: String, CaseIterable, Sendable {
    case all, omegaverse, fantasy, everyday, noir, scienceFiction, mystery, adventure, romance, horror, guideverse, bdsm, mafia, modernOmegaverse, anime
    public static var allCases: [CharacterGenre] {
        [.all] + [omegaverse, fantasy, everyday, noir, scienceFiction, mystery, adventure, romance, horror, guideverse, bdsm, mafia, modernOmegaverse, anime]
            .sorted { $0.title.compare($1.title, options: [.caseInsensitive], locale: Locale(identifier: "de_DE")) == .orderedAscending }
    }
    public var title: String {
        switch self {
        case .all: "Alle"
        case .omegaverse: "Omegaverse"
        case .fantasy: "Fantasy"
        case .everyday: "Alltag"
        case .noir: "Noir"
        case .scienceFiction: "Science-Fiction"
        case .mystery: "Mystery"
        case .adventure: "Abenteuer"
        case .romance: "Romantik"
        case .horror: "Horror"
        case .guideverse: "Guideverse"
        case .bdsm: "BDSM"
        case .mafia: "Mafia"
        case .modernOmegaverse: "Modern Omegaverse"
        case .anime: "Anime"
        }
    }
    public var catalogueTopic: String? {
        switch self {
        case .all: nil
        case .omegaverse: "Omegaverse"
        case .fantasy: "Fantasy"
        case .everyday: "Slice of Life"
        case .noir: "Noir"
        case .scienceFiction: "Sci-Fi"
        case .mystery: "Mystery"
        case .adventure: "Adventure"
        case .romance: "Romance"
        case .horror: "Horror"
        case .guideverse: "Guideverse"
        case .bdsm: "BDSM"
        case .mafia: "Mafia"
        case .modernOmegaverse: "Modern Omegaverse"
        case .anime: "Anime"
        }
    }
    public func matches(_ card: CharacterCard) -> Bool {
        if self == .all { return true }
        if self == .modernOmegaverse {
            let text = ([card.name, card.tagline, card.description, card.scenario] + card.tags).joined(separator: " ")
            let modern = text.range(of: #"(?i)\b(?:modern\w*|contemporary|gegenwart|present[ -]day)\b"#, options: .regularExpression) != nil
            return modern && OmegaverseSearch.containsGenre(text)
        }
        if self == .mafia {
            let text = ([card.name, card.tagline, card.scenario] + card.tags).joined(separator: " ")
            return text.range(of: #"(?i)\b(?:mafia|yakuza|bratva|organized crime|organisierte kriminalität)\b"#, options: .regularExpression) != nil
        }
        if self == .anime {
            let text = ([card.name, card.tagline, card.description] + card.tags).joined(separator: " ")
            return text.range(of: #"(?i)\b(?:anime|manga|manhwa|haikyuu|frieren|black butler|tokyo revengers|jojo|jujutsu kaisen|demon slayer|one piece|naruto|re:zero)\b"#, options: .regularExpression) != nil
        }
        if self == .bdsm {
            let text = ([card.name, card.tagline, card.description, card.personality, card.scenario, card.creatorNotes] + card.tags).joined(separator: " ")
            return text.range(of: #"(?i)\bbdsm\b"#, options: .regularExpression) != nil
        }
        if self == .guideverse {
            let text = ([card.name, card.tagline, card.description, card.personality, card.scenario, card.creatorNotes] + card.tags).joined(separator: " ")
            return text.range(of: #"(?i)\b(?:guide[\s-]*verse|esper[\s-]*verse|esper\s*(?:&|and|und|/|\+)\s*guide)\b"#, options: .regularExpression) != nil
        }
        if self == .omegaverse {
            let text = ([card.name, card.tagline, card.description, card.personality, card.scenario, card.creatorNotes] + card.tags).joined(separator: " ")
            return OmegaverseSearch.containsGenre(text)
        }
        let aliases = [title.lowercased(), catalogueTopic?.lowercased() ?? "", self == .scienceFiction ? "science fiction" : ""]
        return card.tags.contains { aliases.contains($0.lowercased()) }
    }
}

public enum OmegaverseSearch {
    public static func containsGenre(_ text: String) -> Bool {
        text.range(of: #"(?i)\b(?:omega[\s-]*verse|a\s*/\s*b\s*/\s*o|abo)\b"#, options: .regularExpression) != nil
    }
    public static func normalized(_ text: String) -> String {
        text.replacingOccurrences(of: #"(?i)\b(?:omega[\s-]+verse|a\s*/\s*b\s*/\s*o|abo)\b"#, with: "omegaverse", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

public enum CatalogueSource: String, CaseIterable, Sendable {
    // The legacy identifier is retained so saved cards keep their provenance.
    case all, cardex, chub, plotlight, janny
    public static var allCases: [CatalogueSource] { [.all, .cardex, .chub, .plotlight] }
    public var title: String {
        switch self { case .all: "Alle"; case .cardex: "Cardex"; case .chub: "Chub"; case .plotlight: "PlotLight"; case .janny: "JannyAI" }
    }
    public var sources: [CatalogueSource] {
        switch self { case .all: [.cardex, .chub, .plotlight]; case .janny: []; default: [self] }
    }
    public var discoverySelection: CatalogueSource { self == .janny ? .all : self }
    public func sortDescription(query: String) -> String {
        switch self {
        case .all: "Gemischte Quellen · Rangfolge je Quelle"
        case .cardex: query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Nach Beliebtheit" : "Nach Suchrelevanz"
        case .chub, .plotlight: "Nach Beliebtheit"
        case .janny: "Nach Suchrelevanz"
        }
    }
    public var discoveryNote: String {
        switch self {
        case .all: "Karten aus Cardex, Chub und PlotLight. Treffer erscheinen, sobald eine Quelle antwortet. Eine ausgefallene Quelle hält die andere nicht auf. Beliebtheitszahlen verschiedener Quellen sind nicht direkt vergleichbar."
        case .cardex: "Archivierte Originalkarten mit direktem Import von Definition und Kartenbild. Ältere Archivbilder können verkleinert sein. Nicht jede Karte ist vollständig erhalten."
        case .chub: "Genres werden direkt im Katalog gesucht. Weitere Treffer lassen sich nachladen."
        case .plotlight: "Öffentliche Karten und Fandoms mit direktem Kartenexport."
        case .janny: "Diese Quelle ist aus der Online-Suche entfernt. Bereits gespeicherte Karten behalten ihren Quellverweis."
        }
    }
    public static func source(for id: String) -> CatalogueSource? {
        if id.hasPrefix("cardex/"), CardexCatalogueCodec.validSlug(String(id.dropFirst(7))) { return .cardex }
        if id.hasPrefix("chub/") { return .chub }
        if id.hasPrefix("plotlight/"), UUID(uuidString: String(id.dropFirst(10))) != nil { return .plotlight }
        if id.hasPrefix("janny/"), UUID(uuidString: String(id.dropFirst(6))) != nil { return .janny }
        return nil
    }
}

/// Uses explicit character tags, never the user's POV or an inferred appearance.
/// Unknown and mixed cards belong to the additional category, not a guessed gender.
public enum CharacterGenderFilter: String, CaseIterable, Sendable {
    case all, male, female, other
    public var title: String {
        switch self { case .all: "Alle"; case .male: "Männlich"; case .female: "Weiblich"; case .other: "Divers & Weitere" }
    }
    public var catalogueTag: String? {
        switch self { case .male: "male"; case .female: "female"; default: nil }
    }
    public func matches(_ card: CharacterCard) -> Bool { self == .all || Self.classification(card) == self }
    public static func classification(_ card: CharacterCard) -> CharacterGenderFilter {
        if let identity = card.identity {
            switch identity.gender {
            case .male: return .male
            case .female: return .female
            case .nonbinary, .unspecified: return .other
            }
        }
        let tags = Set(card.tags.map { $0.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "de_DE"))
            .replacingOccurrences(of: #"[\s_-]+"#, with: " ", options: .regularExpression).trimmingCharacters(in: .whitespacesAndNewlines) })
        let male: Set<String> = ["male", "males", "mannlich", "maennlich", "mann", "man", "male character", "male characters", "male bot", "trans male", "trans man", "transgender male", "ftm"]
        let female: Set<String> = ["female", "females", "weiblich", "frau", "woman", "female character", "female characters", "female bot", "trans female", "trans woman", "transgender female", "mtf"]
        let diverse: Set<String> = ["nonbinary", "non binary", "nichtbinar", "nicht binar", "divers", "diverse", "enby", "agender", "genderfluid", "gender fluid", "genderqueer", "gender queer"]
        if !tags.isDisjoint(with: diverse) { return .other }
        let hasMale = !tags.isDisjoint(with: male), hasFemale = !tags.isDisjoint(with: female)
        if hasMale && !hasFemale { return .male }
        if hasFemale && !hasMale { return .female }
        return .other
    }
}

public enum CharacterKindFilter: String, CaseIterable, Sendable {
    case all, single, ensemble
    public var title: String {
        switch self { case .all: "Alle Karten"; case .single: "Einzelne Figuren"; case .ensemble: "Gruppenkarten" }
    }
    public func matches(_ card: CharacterCard) -> Bool {
        self == .all || (self == .ensemble ? card.cast.isEnsemble : !card.cast.isEnsemble)
    }
}

public extension CharacterCard {
    func matchesDiscoveryQuery(_ rawQuery: String) -> Bool {
        let query = OmegaverseSearch.normalized(rawQuery)
        guard !query.isEmpty else { return true }
        let text = OmegaverseSearch.normalized(([name, tagline, creator, description, personality, scenario] + tags).joined(separator: " "))
        return query.split(whereSeparator: \.isWhitespace).allSatisfy {
            text.range(of: String($0), options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }

    var isLabeledSFW: Bool {
        let normalized = Set(tags.map { $0.lowercased().filter(\.isLetter) })
        let explicit = normalized.contains("sfw") || normalized.contains("safeforwork")
        let adultTags = ["nsfw", "adult", "smut", "explicit", "bdsm", "erwachsene", "sexual", "porn"]
        return explicit && !isAdult && normalized.isDisjoint(with: adultTags)
    }
}
