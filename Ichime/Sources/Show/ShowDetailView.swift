import Anime365Kit
import IchimeCore
import IchimeShow
import IchimeShowDetails
import IchimeUtils
import SwiftUI

struct ShowDetailView: View {
  // MARK: Nested Types

  private enum LoadState {
    case loading
    case loaded(ShowDetails)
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
    case minimumEpisodeCount(Double)
    case nextEpisodeAt(Date)
    case ongoing
  }

  // MARK: SwiftUI Properties

  @Environment(\.websiteBaseURLs) private var websiteBaseURLs
  @Environment(\.preferredTitleLanguage) private var preferredTitleLanguage
  @State private var state: LoadState = .loading
  @State private var isLoading = false
  @State private var screenshotGallery: ShowScreenshotGallery.Presentation?

  // MARK: Properties

  let service: ShowDetailsService
  let showID: Int
  var title: ShowTitle? = nil
  let website: Website

  #if os(tvOS)
    private let horizontalSizeClass: UserInterfaceSizeClass = .regular
  #else
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  #endif

  // MARK: Computed Properties

  private var navigationShowTitle: ShowTitle? {
    #if os(iOS)
      guard self.horizontalSizeClass == .regular else { return nil }
      if case .loaded(let show) = self.state { return show.title }
      return self.title
    #else
      return nil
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
      .navigationTitle(Text(verbatim: showTitle?.preferredTitle(using: self.preferredTitleLanguage) ?? ""))
      .navigationSubtitle(Text(verbatim: showTitle?.secondaryTitle(using: self.preferredTitleLanguage) ?? ""))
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
    .task {
      if case .loading = self.state {
        await self.load()
      }
    }
    .onAppear {
      AnalyticsAppDelegate.reportScreenView(.show, website: self.website, showID: self.showID)
    }
  }

  @ViewBuilder
  private var detailContent: some View {
    if case .loaded(let show) = self.state {
      let usesColumns = self.horizontalSizeClass == .regular

      GeometryReader { viewport in
        ArtworkScrollView(imageURL: show.posterURL, showsArtwork: !usesColumns) {
          LazyVStack(spacing: LayoutSpacing.section) {
            if usesColumns {
              self.wideHeader(for: show, maximumHeight: viewport.size.height)
            }
            else {
              self.metadata(for: show)
                .padding(.top, 100)
            }

            if !show.episodes.isEmpty {
              self.episodeList(show.episodes)
            }

            if !show.screenshotURLs.isEmpty {
              ShowScreenshotsSection(screenshots: show.screenshotURLs) { index in
                self.screenshotGallery = .init(screenshots: show.screenshotURLs, selectedIndex: index)
              }
            }

            ShowDetailSections(show: show)

            ShowInformationSection(show: show)
          }
          .horizontalSafeAreaPadding()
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

    return VStack(alignment: .leading, spacing: 12) {
      if show.isAiring && !ongoingFacts.isEmpty {
        self.ongoingFactChipsView(facts: ongoingFacts)
      }

      if self.navigationShowTitle == nil {
        self.primaryAndSecondaryTitlesView(showTitle: show.title)
      }

      if self.horizontalSizeClass != .compact && !show.genres.isEmpty {
        self.genresView(genres: show.genres)
      }

      if let description = show.descriptions.first?.value {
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
      self.primaryTitleView(title: showTitle.preferredTitle(using: self.preferredTitleLanguage))

      if let secondaryTitle = showTitle.secondaryTitle(using: self.preferredTitleLanguage) {
        self.secondaryTitleView(title: secondaryTitle)
      }
    }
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
      .lineLimit(5)
      .frame(maxWidth: .infinity, alignment: .leading)
  }

  private func factChipsView(facts: [Fact]) -> some View {
    ScrollView(.horizontal) {
      HStack(alignment: .center) {
        ForEach(facts, id: \.self) { fact in
          self.factChip {
            switch fact {
            case .score(let score):
              let formattedScore = ShowScoreFormatter.string(for: score)

              Label(formattedScore, image: "MyAnimeList")
                .labelIconToTitleSpacing(4)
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
              HStack(spacing: 4) {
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
  }

  private func ongoingFactChipsView(facts: [OngoingFact]) -> some View {
    ScrollView(.horizontal) {
      HStack(alignment: .center) {
        ForEach(facts, id: \.self) { fact in
          self.ongoingFactChip {
            switch fact {
            case .ongoing:
              Text("Онгоинг")
            case .minimumEpisodeCount(let count):
              Text("Вышло \(count, format: .number) эп.")
            case .nextEpisodeAt(let date):
              let release = EpisodeReleaseDateFormatter.string(for: date)

              Label {
                Text(verbatim: release)
              } icon: {
                Image(systemName: "calendar")
              }
              .labelIconToTitleSpacing(4)
              .accessibilityLabel(Text("Следующий эпизод \(release)"))
            }
          }
        }
      }
    }
    .scrollIndicators(.hidden)
  }

  private func factChip(@ViewBuilder content: () -> some View) -> some View {
    content()
      .font(.caption2)
      .padding(.horizontal, 8)
      .padding(.vertical, 4)
      .clipShape(.rect(cornerRadius: 6))
      .overlay {
        RoundedRectangle(cornerRadius: 6)
          .strokeBorder(.secondary, lineWidth: 1)
      }
  }

  private func ongoingFactChip(@ViewBuilder content: () -> some View) -> some View {
    content()
      .font(.caption2)
      .padding(.horizontal, 8)
      .padding(.vertical, 4)
      //      .background(.thinMaterial)
      .glassEffect()
    //      .clipShape(.rect(cornerRadius: 6))
  }

  private func episodeList(_ episodes: [Show.Episode]) -> some View {
    VStack {
      SectionHeader("Эпизоды")

      ScrollView(.horizontal) {
        VideoCardHStack(cards: episodes, loadMore: nil) { episode in
          var bottomChips: [String] = []

          if let uploadedAt = episode.uploadedAt {
            bottomChips.append(EpisodeUploadDateFormatter.string(for: uploadedAt))
          }

          return VideoCard(imageURL: nil, topChips: [], bottomChips: bottomChips, label: episode.label)
        }
      }
      .scrollIndicators(.hidden)
    }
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
    var facts: [OngoingFact] = []

    if show.isAiring {
      facts.append(.ongoing)
    }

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
      let details = try await self.service.load(id: self.showID, baseURL: self.websiteBaseURLs[self.website])

      withAnimation {
        self.state = .loaded(details)
      }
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
}
