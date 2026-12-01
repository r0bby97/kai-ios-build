import XCTest
@testable import FadenCore

final class RoleAndDiscoveryTests: XCTestCase {
    func testExplicitRolesSurviveReloadAndTakePriorityInThePrompt() throws {
        var card = CharacterCard(name: "Bruce", description: "Bruce repariert Uhren.", tags: ["male"])
        card.identity = RoleIdentity(gender: .female)
        XCTAssertEqual(CharacterGenderFilter.classification(card), .female)
        var persona = UserPersona(name: "Sam")
        persona.identity = RoleIdentity(gender: .female)
        var story = Story(characters: [card], persona: persona, scenario: nil, greeting: nil)
        story.identityOverrides = [card.id: RoleIdentity(gender: .nonbinary, pronouns: "dey / deren")]
        story.userIdentityOverride = RoleIdentity(gender: .male)
        let restored = try JSONDecoder().decode(Story.self, from: JSONEncoder().encode(story))
        let prompt = PromptBuilder.build(character: card, story: restored, preferences: .init(), contextTokens: 4096)
        XCTAssertTrue(prompt.system.contains("Rolle von Bruce: Nichtbinär / divers, dey / deren"))
        XCTAssertTrue(prompt.system.contains("Nutzerrolle: Männlich, er / ihn / ihm"))
        XCTAssertTrue(prompt.system.contains("dritten Person"))
        XCTAssertTrue(prompt.system.contains("direkter Rede"))
    }

    func testStoryKeepsTwentyCardsAndCanAddressTheLastOne() {
        let cards = (1...22).map { CharacterCard(id: "card-\($0)", name: "Figur \($0)") }
        let story = Story(characters: cards, persona: nil, scenario: nil, greeting: nil)
        XCTAssertEqual(story.participantIDs.count, 20)
        XCTAssertEqual(story.cardCasts?.count, 20)
        XCTAssertEqual(story.responseOrder(replyingAs: "card-20"), ["card-20"])
        XCTAssertEqual(story.responseOrder(allParticipants: true), (1...20).map { "card-\($0)" })
    }

    func testDiscoveryFindsOwnCardsAndKeepsGenreAndSafetyChecksIndependent() {
        let card = CharacterCard(name: "Lucía", tagline: "Ermittelt verdeckt", scenario: "Bei der Yakuza in einer modernen Omegaverse-Welt",
                                 tags: ["Safe For Work", "Female"])
        XCTAssertTrue(card.matchesDiscoveryQuery("lucia yakuza"))
        XCTAssertTrue(CharacterGenre.mafia.matches(card))
        XCTAssertTrue(CharacterGenre.modernOmegaverse.matches(card))
        XCTAssertTrue(card.isLabeledSFW)
        XCTAssertFalse(CharacterGenre.modernOmegaverse.matches(.init(name: "Historisches Omegaverse")))
        XCTAssertTrue(CharacterGenre.anime.matches(.init(name: "Haikyuu!! World Narrator", tags: ["Fandom"])))
        var adult = card
        adult.tags.append("smut")
        XCTAssertFalse(adult.isLabeledSFW)
        XCTAssertFalse(CharacterCard(name: "Ohne Label").isLabeledSFW)
    }

    func testProtectedNamesAndPlaceholdersAreNeverSentForTranslation() {
        let text = "Kazuki Takahashi met {{user}}, Sky and 김하늘 under a skylight."
        let parts = TemplateText.parts(text, protectedNames: ["Kazuki Takahashi", "Sky", "김하늘"])
        XCTAssertEqual(parts.map(\.text).joined(), text)
        XCTAssertEqual(parts.filter(\.isPlaceholder).map(\.text), ["Kazuki Takahashi", "{{user}}", "Sky", "김하늘"])
    }
}
