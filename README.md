# Kai

Public source snapshot and unsigned SideStore IPA builds. The app contains no personal chats, imported user cards, API keys or login tokens. Standard public GitHub Actions runners build and test the app. Release filenames include the version and build number.

Formerly Faden. The app keeps the same bundle ID and data location for existing installations.

Private iPhone character chat for SideStore. Native SwiftUI, a public character catalogue, offline preparation of original public artwork, imported character cards, branching conversations, writing-style memory, interchangeable cloud providers, and optional on-device generation.

On first launch, the app prepares up to 60 popular public Chub cards. Metadata appears before definition downloads, original image caching and cached German translation with Apple on-device. Users can prepare 24, 60 or 120 cards and cancel without losing completed work. Legacy example cards are hidden from discovery while preserving old conversations. Public definitions and artwork are fetched on the user's device and are not redistributed in this repository.

Reusable personas and scenarios customize the start of each conversation. Characters and personas can store gender and pronouns, and one conversation can override them for each participant. Groups support up to 20 cards with manual or automatic speaker selection and sequential all-participant rounds. The model receives third-person narration instructions and the current branch's context.

Chats use the primary card artwork as their backdrop, independently of the persisted light/dark menu setting. Unsent drafts survive navigation, backgrounding and relaunch. Private user thoughts between asterisks remain in the local transcript and are omitted from inference requests, retrieval, style examples and linked memories; quoted speech and visible narrative remain distinct. Ensemble cards are detected and played as multiple voices from one card; multi-card groups remain available. Genre, card-type and favorite filters complement popularity-based online discovery and the conversation history list.

The fixed bundle identifier is `dev.r0bby97.faden`. A fresh installation starts with no previous local conversations. To preserve existing data when updating, retain this identifier and the same signing account. Deleting the app removes its local conversations and downloads.

## Delivery

The macOS GitHub Actions workflow runs core tests, compiles the device app, and packages an unsigned `Kai.ipa`. SideStore supplies the user's signature. No Apple credentials belong in this repository or in CI.

## Privacy

Chats, imported cards, memories, and style settings are stored in the app's protected local storage. Provider credentials are kept in the iOS Keychain. Manual JSON backups exclude credentials. Automatic backups encrypt the archive on the device and include API keys only if enabled. Cloud generation sends the selected conversation context to the selected provider. Character browsing contacts the public catalogue. Local generation downloads model weights once and subsequently runs on the device.

## Design

Kai is a private place to continue character-driven stories. Its interface combines restrained native Liquid Glass navigation with two-column portrait cards with short text overlays, warm stone surfaces and a coral accent. Character artwork fills each chat independently of the menu theme. Glass is reserved for controls; message surfaces maintain readable contrast. The selected ivory-and-red mask is the app symbol.

Design guidance: [Unslop](https://github.com/heydamir/unslop), by Damir Sokolovsky, CC BY 4.0. Native accessibility, Dynamic Type, and iOS touch targets take precedence over desktop-oriented measurements in that guide.

Online discovery opens by default and combines Cardex, Chub, and PlotLight, with independent pagination and partial results. Genre and gender filters combine with safe-for-work labels and German original previews. Visible card previews are translated and cached in the background. Search includes matching saved cards. The card image opens the details, and its chat shortcut opens the conversation with the backstory. Cardex supports direct public exports and original archived artwork for searches including Mafia and Modern Omegaverse. JannyAI has been removed from active discovery at the user's request; existing complete imports remain usable. Structured card properties display as labeled sections and lists. Tapping a chat's profile opens its card without leaving the conversation. Scroll controls and a single layout-aware bottom anchor support long streaming replies. Word-based response settings retain a whole-word streaming cap.


Occasional character insights add private thoughts or memories as branch-aware side records rather than dialogue. They can be disabled or spaced around 10/20 completed replies; optional requests reuse the last successful provider and never escalate to another account. Provider priorities have a native drag interface and direct enable switches to reserve ChatGPT for occasional use.


Named API presets cover OpenAI, Claude, Gemini, Grok, DeepSeek, Arli, NanoGPT and Venice, alongside AI Horde, ChatGPT plan sharing, OpenRouter and local MLX. Presets use official endpoints, current authenticated model lists and explicit API billing controls. Chat subscriptions and API access are kept distinct.

AI Horde uses native asynchronous chat with anonymous access, compatible NSFW workers, preserved system context, bounded waiting and cancellation cleanup. The provider order shows separate erotic-content and fictional-violence guidance with sources. Arli offers a limited free test; NanoGPT and Venice are optional paid API connections. Research and limits are documented in [FreeRoleplayModels.md](Docs/FreeRoleplayModels.md), and validation in [Validation-RoleplayProviders.md](Docs/Validation-RoleplayProviders.md).

[Download Kai 1.9.0 build 1022 for SideStore](https://github.com/r0bby97/kai-ios-build/releases/download/build-1022/Kai-1.9.0-b1022.ipa). The device IPA was verified for version, app identity, arm64, embedded Metal shaders, archive integrity, and SHA-256. [142 core tests and 38 selected iPhone simulator tests passed](https://github.com/r0bby97/kai-ios-build/actions/runs/46725684468).

The fixes are documented in [TranslationFix.md](Docs/TranslationFix.md) and [ConversationFixes.md](Docs/ConversationFixes.md). Real Apple translation performance and personal-account model acceptance require an iPhone check.
