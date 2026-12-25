import Anime365Kit
import IchimeAnalytics
import IchimeCore
import IchimeSettings
import IchimeShow
import IchimeShowCatalog
import IchimeShowDetails
import IchimeShowEpisode
import IchimeUtils
import OrderedCollections
import SwiftUI

struct ShowDetailView: View {
  // MARK: Nested Types

  private enum LoadState {
    case loading
    case loaded(ShowDetails, baseURL: URL)
    case notFound
    case failed(any Error)
  }

  private enum Fact: Hashable {
    case score(Double)
    case rating(ShowDetails.Rating)
    case airingSeason(AiringSeason)
    case year(Int)
    case kind(ShowKind)
    case episodeCount(Int)
    case studio(name: String, additionalCount: Int)
  }

  private enum OngoingFact: Hashable {
    case premiereDate(Date)
    case minimumEpisodeCount(Double)
    case nextEpisodeAt(Date)
    case ongoing
  }

  // MARK: SwiftUI Properties

  @Environment(\.reportAnalyticsEvent) private var reportAnalyticsEvent
  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.preferredTitleLanguageOrder) private var preferredTitleLanguageOrder
  @State private var state: LoadState = .loading
  @State private var isLoading = false
  @State private var relatedShowsResult: Result<[Int: ShowDetails.RelatedShowPreview], any Error>?
  @State private var relatedShowsLoadID = UUID()
  @State private var screenshotGallery: ShowScreenshotGallery.Presentation?
  @State private var descriptionPresentation: ShowDescriptionView.Presentation?

  #if os(tvOS)
    @FocusState private var isWatchButtonFocused: Bool
  #endif

  // MARK: Properties

  let service: ShowDetailsService
  let episodeTranslationService: EpisodeTranslationService
  let catalogService: CatalogService
  let showID: Int
  var title: ShowTitle? = nil
  let website: Website

  #if os(tvOS)
    private let horizontalSizeClass: UserInterfaceSizeClass = .regular
  #else
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  #endif

  #if os(tvOS)
    private let metadataSectionsSpacing: CGFloat = 24
    private let factChipsSpacing: CGFloat = 12
    private let factChipsLabelToIconSpacing: CGFloat = 8
  #else
    private let metadataSectionsSpacing: CGFloat = 12
    private let factChipsSpacing: CGFloat = 8
    private let factChipsLabelToIconSpacing: CGFloat = 4
  #endif

  // MARK: Computed Properties

  private var navigationShowTitle: ShowTitle? {
    #if os(tvOS)
      return nil
    #else
      guard self.horizontalSizeClass == .regular else { return nil }
      if case .loaded(let show, _) = self.state { return show.title }
      return self.title
    #endif
  }

  // MARK: Content Properties

  var body: some View {
    #if os(iOS)
      let showTitle = self.navigationShowTitle
    #endif

    self.detailContent.overlay {
      switch self.state {
      case .loading:
        ProgressView()
          #if os(tvOS)
            .focusable()
          #endif
      case .notFound:
        ContentUnavailableView(
          "Тайтл не найден",
          systemImage: "exclamationmark.triangle",
          description: Text(
            "Возможно, этого тайтла не существует. Либо он был удален из базы данных \(self.website.title)."
          ),
        )
      case .failed(let error):
        ErrorContentUnavailableView(error) {
          Button("Обновить") {
            withAnimation {
              self.state = .loading
            }
            Task {
              await self.load()
            }
          }
        }
      case .loaded:
        EmptyView()
      }
    }
    #if os(iOS)
      .navigationTitle(Text(verbatim: showTitle?.preferredTitle(using: self.preferredTitleLanguageOrder) ?? ""))
      .navigationSubtitle(Text(verbatim: showTitle?.secondaryTitle(using: self.preferredTitleLanguageOrder) ?? ""))
      .toolbar {
        ToolbarItemGroup {
          Button("Добавить в список", systemImage: "rectangle.stack.badge.plus.fill") {
          }

          ShareLink(item: seriesWebsiteURL(baseURL: self.websiteBaseURLs[self.website], showID: self.showID))
        }
      }
    #endif
    .refreshable { await self.load() }
    .fullScreenCover(item: self.$screenshotGallery) { gallery in
      ShowScreenshotGallery(screenshots: gallery.screenshots, selectedIndex: gallery.selectedIndex)
    }
    .adaptiveSheet(item: self.$descriptionPresentation) { presentation in
      ShowDescriptionView(description: presentation.description)
    }
    .task {
      if case .loading = self.state {
        await self.load()
      }
    }
    .onAppear {
      self.reportAnalyticsEvent(.screenView(.show(website: self.website)))
    }
  }

  @ViewBuilder
  private var detailContent: some View {
    if case .loaded(let show, let baseURL) = self.state {
      let usesColumns = self.horizontalSizeClass == .regular
      let relatedShowsLoadID = self.relatedShowsLoadID

      GeometryReader { viewport in
        ArtworkScrollView(posterURL: show.posterURL, backgroundURL: show.smallPosterURL, showsArtwork: !usesColumns) {
          VStack(spacing: LayoutSpacing.section) {
            if usesColumns {
              self.wideHeader(for: show, maximumHeight: viewport.size.height)
                #if os(tvOS)
                  .focusSection()
                #endif
            }
            else {
              self.metadata(for: show)
                .padding(.top, 100)
            }

            if !show.episodes.isEmpty {
              EpisodeCardsSection(
                episodes: show.episodes,
                title: show.title,
                website: self.website,
                episodeTranslationService: self.episodeTranslationService,
              )
            }

            if !show.screenshotURLs.isEmpty {
              ShowScreenshotsSection(screenshots: show.screenshotURLs) { index in
                self.screenshotGallery = .init(screenshots: show.screenshotURLs, selectedIndex: index)
              }
            }

            if !show.characterRoles.isEmpty {
              ShowCharactersSection(characters: show.characterRoles)
            }

            if !show.personRoles.isEmpty {
              ShowPeopleSection(people: show.personRoles)
            }

            ForEach(show.relatedShowGroups) { group in
              RelatedShowsSection(
                group: group,
                result: self.relatedShowsResult,
                website: self.website,
                service: self.service,
                episodeTranslationService: self.episodeTranslationService,
                catalogService: self.catalogService,
                retry: self.resetRelatedShows,
              )
            }

            if !show.studios.isEmpty || !show.descriptions.isEmpty {
              ShowStudioAndDescriptionCards(
                show: show,
                website: self.website,
                showDetailsService: self.service,
                episodeTranslationService: self.episodeTranslationService,
                catalogService: self.catalogService,
              ) { description in
                self.descriptionPresentation = .init(description: description)
              }
            }

            ShowInformationSection(show: show)

            #if os(iOS)
              if !show.links.isEmpty {
                ExternalLinksSection(links: show.links.map { .init(title: $0.title, url: $0.url) })
              }
            #endif
          }
          // Keep horizontal carousels at their ideal height so they don't inflate the gaps between sections.
          .fixedSize(horizontal: false, vertical: true)
          .horizontalSafeAreaPadding()
          .task(id: relatedShowsLoadID) {
            await self.loadRelatedShows(for: show, baseURL: baseURL, loadID: relatedShowsLoadID)
          }
          #if !os(tvOS)
            .safeAreaPadding(.bottom)
          #endif
        }
      }
    }
    else {
      ScrollView {
        Color.clear
      }
    }
  }

  // MARK: Content Methods

  private func wideHeader(for show: ShowDetails, maximumHeight: CGFloat) -> some View {
    let aspectRatio: CGFloat = 0.7123

    return FoldAwareHStack(
      alignment: .bottom,
      spacing: LayoutSpacing.section,
      flatTrailingWidth: { width in min(width / 3, maximumHeight * aspectRatio) },
    ) {
      self.metadata(for: show)
    } trailing: {
      Color.clear
        .aspectRatio(aspectRatio, contentMode: .fit)
        .frame(maxWidth: .infinity, maxHeight: maximumHeight)
        .overlay(alignment: .bottom) {
          AsyncImage(url: show.posterURL, transaction: .init(animation: .default)) { phase in
            phase.image?
              .resizable()
              .scaledToFit()
              .clipShape(RoundedRectangle(cornerRadius: 16))
              .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
          }
        }
        .accessibilityHidden(true)
    }
  }

  private func metadata(for show: ShowDetails) -> some View {
    let facts = self.facts(for: show)
    let ongoingFacts = self.ongoingFacts(for: show)

    return VStack(alignment: .leading, spacing: self.metadataSectionsSpacing) {
      #if os(tvOS)
        self.primaryAndSecondaryTitlesView(showTitle: show.title)

        HStack(spacing: 24) {
          NavigationLink {
            EpisodeListView(
              episodes: show.episodes,
              title: show.title,
              website: self.website,
              episodeTranslationService: self.episodeTranslationService,
            )
          } label: {
            Label("Смотреть", systemImage: show.episodes.isEmpty ? "play.slash.fill" : "play.fill")
          }
          .buttonStyle(.glass)
          .controlSize(.large)
          .focused(self.$isWatchButtonFocused)

          Button("Добавить в список", systemImage: "rectangle.stack.badge.plus.fill") {
          }
          .labelStyle(.iconOnly)
          .buttonStyle(.glass)
          .controlSize(.large)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .defaultFocus(self.$isWatchButtonFocused, true, priority: .userInitiated)

        if !ongoingFacts.isEmpty {
          self.ongoingFactChipsView(facts: ongoingFacts)
        }

        Spacer(minLength: 0)
      #else
        if !ongoingFacts.isEmpty {
          self.ongoingFactChipsView(facts: ongoingFacts)
        }

        if self.navigationShowTitle == nil {
          self.primaryAndSecondaryTitlesView(showTitle: show.title)
        }
      #endif

      if self.horizontalSizeClass != .compact && !show.genres.isEmpty {
        self.genresView(genres: show.genres)
      }

      if let description = show.descriptions.first?.continuousText {
        self.compactDescriptionView(description: description)
      }

      if !facts.isEmpty {
        self.factChipsView(facts: facts)
      }
    }
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func primaryAndSecondaryTitlesView(showTitle: ShowTitle) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      self.primaryTitleView(title: showTitle.preferredTitle(using: self.preferredTitleLanguageOrder))

      if let secondaryTitle = showTitle.secondaryTitle(using: self.preferredTitleLanguageOrder) {
        self.secondaryTitleView(title: secondaryTitle)
      }
    }
    .fixedSize(horizontal: false, vertical: true)
    .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func secondaryTitleView(title: String) -> some View {
    Text(title)
      .font(.title3)
      .foregroundStyle(.secondary)
      .fontWeight(.semibold)
      .lineLimit(2)
      .truncationMode(.tail)
      .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func primaryTitleView(title: String) -> some View {
    Text(title)
      .font(.title2)
      .fontWeight(.semibold)
      .lineLimit(2)
      .truncationMode(.tail)
      .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func genresView(genres: [String]) -> some View {
    Text(genres.joined(separator: " • "))
      .font(.subheadline)
      .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func compactDescriptionView(description: String) -> some View {
    Text(description)
      .foregroundStyle(.secondary)
      .font(.subheadline)
      .lineLimit(self.horizontalSizeClass == .compact ? 5 : 7)
      .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func factChipsView(facts: [Fact]) -> some View {
    ScrollView(.horizontal) {
      HStack(alignment: .center, spacing: self.factChipsSpacing) {
        ForEach(facts, id: \.self) { fact in
          self.factChip {
            switch fact {
            case .score(let score):
              let formattedScore = ShowScoreFormatter.string(for: score)

              Label(formattedScore, image: "MyAnimeList")
                .labelIconToTitleSpacing(self.factChipsLabelToIconSpacing)
                .accessibilityLabel(Text("Оценка MyAnimeList \(formattedScore)"))
            case .rating(let rating):
              Text(verbatim: rating.label)
                .accessibilityLabel(Text("Возрастной рейтинг \(rating.label)"))
            case .airingSeason(let airingSeason):
              Text(airingSeason.cardLabel)
            case .year(let year):
              Text("\(year) г.")
            case .kind(let kind):
              Text(kind.cardLabel)
            case .episodeCount(let count):
              Text("\(count, format: .number) эп.")
            case .studio(let name, let additionalCount):
              HStack(spacing: self.factChipsLabelToIconSpacing) {
                Text(verbatim: name)

                if additionalCount > 0 {
                  Text("+\(additionalCount, format: .number)")
                    .foregroundStyle(.secondary)
                }
              }
              .accessibilityElement(children: .combine)
            }
          }
        }
      }
    }
    .scrollIndicators(.hidden)
    .scrollClipDisabled()
  }

  private func ongoingFactChipsView(facts: [OngoingFact]) -> some View {
    ScrollView(.horizontal) {
      HStack(alignment: .center, spacing: self.factChipsSpacing) {
        ForEach(facts, id: \.self) { fact in
          self.ongoingFactChip {
            switch fact {
            case .ongoing:
              Text("Онгоинг")
            case .premiereDate(let date):
              let format = PremiereDateFormatter(.short)

              Label {
                Text(date, format: format)
              } icon: {
                Image(systemName: "calendar")
              }
              .labelIconToTitleSpacing(self.factChipsLabelToIconSpacing)
              .accessibilityLabel(Text("Премьера \(date, format: format)"))
            case .minimumEpisodeCount(let count):
              Text("Вышло \(count, format: .number) эп.")
            case .nextEpisodeAt(let date):
              let format = EpisodeReleaseDateFormatter(.short, relativeTo: .now)

              Label {
                Text(date, format: format)
              } icon: {
                Image(systemName: "calendar")
              }
              .labelIconToTitleSpacing(self.factChipsLabelToIconSpacing)
              .accessibilityLabel(Text("Следующий эпизод \(date, format: format)"))
            }
          }
        }
      }
    }
    .scrollIndicators(.hidden)
    .scrollClipDisabled()
  }

  private func factChip(@ViewBuilder content: () -> some View) -> some View {
    content()
      .font(.caption2)
      .padding(.horizontal, 8)
      .padding(.vertical, 4)
      .clipShape(.rect(cornerRadius: 6))
      .overlay {
        RoundedRectangle(cornerRadius: 6)
          .strokeBorder(.quaternary, lineWidth: 1)
      }
  }

  private func ongoingFactChip(@ViewBuilder content: () -> some View) -> some View {
    content()
      .font(.caption2)
      #if os(tvOS)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
      #else
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
      #endif

      .glassEffect()
  }

  // MARK: Functions

  private func facts(for show: ShowDetails) -> [Fact] {
    var facts: [Fact] = []

    if let score = show.myAnimeListScore {
      facts.append(.score(score))
    }

    if let rating = show.rating {
      facts.append(.rating(rating))
    }

    if let airingSeason = show.airingSeason {
      facts.append(.airingSeason(airingSeason))
    }
    else if let year = show.year {
      facts.append(.year(year))
    }

    if let kind = show.kind {
      facts.append(.kind(kind))
    }

    if let episodesTotal = show.episodesTotal {
      facts.append(.episodeCount(episodesTotal))
    }

    if let studio = show.studios.first {
      facts.append(.studio(name: studio.name, additionalCount: show.studios.count - 1))
    }

    return facts
  }

  private func ongoingFacts(for show: ShowDetails) -> [OngoingFact] {
    guard show.isAiring else {
      guard let premiereDate = show.premiereDate else { return [] }

      var calendar = Calendar(identifier: .gregorian)
      calendar.timeZone = .gmt
      let premiereDay = calendar.dateComponents([.year, .month, .day], from: premiereDate)
      calendar.timeZone = .autoupdatingCurrent
      guard let localPremiereDate = calendar.date(from: premiereDay), localPremiereDate > .now else { return [] }

      return [.premiereDate(premiereDate)]
    }

    var facts: [OngoingFact] = [.ongoing]

    if let episodesReleased = show.episodesReleased {
      facts.append(.minimumEpisodeCount(episodesReleased))
    }

    if let nextEpisodeAt = show.nextEpisodeAt {
      facts.append(.nextEpisodeAt(nextEpisodeAt))
    }

    return facts
  }

  private func load() async {
    guard !self.isLoading else { return }
    self.isLoading = true
    defer { self.isLoading = false }

    do {
      let baseURL = self.websiteBaseURLs[self.website]
      let details = try await self.service.load(id: self.showID, baseURL: baseURL)
      try Task.checkCancellation()

      withAnimation {
        self.resetRelatedShows()
        self.state = .loaded(details, baseURL: baseURL)
      }
    }
    catch is CancellationError {
      return
    }
    catch ShowService.LookupError.notFound {
      withAnimation {
        self.state = .notFound
      }
    }
    catch {
      withAnimation {
        self.state = .failed(error)
      }
    }
  }

  private func resetRelatedShows() {
    self.relatedShowsResult = nil
    self.relatedShowsLoadID = UUID()
  }

  private func loadRelatedShows(for show: ShowDetails, baseURL: URL, loadID: UUID) async {
    guard loadID == self.relatedShowsLoadID, self.relatedShowsResult == nil else { return }
    let ids = show.relatedShowGroups.flatMap(\.myAnimeListIDs)
    guard !ids.isEmpty else { return }

    let result: Result<[Int: ShowDetails.RelatedShowPreview], any Error>
    do {
      result = .success(try await self.service.loadRelatedShowPreviews(myAnimeListIDs: ids, baseURL: baseURL))
    }
    catch {
      result = .failure(error)
    }

    guard !Task.isCancelled, loadID == self.relatedShowsLoadID else { return }
    self.relatedShowsResult = result
  }
}
