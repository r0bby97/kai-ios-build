import Foundation

public enum RoleGender: String, Codable, CaseIterable, Sendable {
    case unspecified, male, female, nonbinary

    public var title: String {
        switch self {
        case .unspecified: "Keine Angabe"
        case .male: "Männlich"
        case .female: "Weiblich"
        case .nonbinary: "Nichtbinär / divers"
        }
    }

    var defaultPronouns: String {
        switch self {
        case .male: "er / ihn / ihm"
        case .female: "sie / sie / ihr"
        case .unspecified, .nonbinary: ""
        }
    }
}

public struct RoleIdentity: Codable, Hashable, Sendable {
    public var gender: RoleGender
    public var pronouns: String

    public init(gender: RoleGender = .unspecified, pronouns: String = "") {
        self.gender = gender
        self.pronouns = pronouns
    }

    public var promptDescription: String {
        let custom = pronouns.trimmingCharacters(in: .whitespacesAndNewlines)
        let forms = custom.isEmpty ? gender.defaultPronouns : String(custom.prefix(60))
        if forms.isEmpty {
            return gender == .unspecified ? "Geschlecht offen, neutral oder beim Namen bleiben" : "\(gender.title), beim Namen bleiben"
        }
        return gender == .unspecified ? forms : "\(gender.title), \(forms)"
    }
}

public extension CharacterCard {
    var roleIdentity: RoleIdentity? {
        if let identity { return identity }
        guard !cast.isEnsemble else { return nil }
        switch CharacterGenderFilter.classification(self) {
        case .male: return RoleIdentity(gender: .male)
        case .female: return RoleIdentity(gender: .female)
        default: return nil
        }
    }
}
