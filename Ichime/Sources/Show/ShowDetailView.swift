import Anime365Kit
import IchimeCore
import IchimeSettings
import IchimeShow
import IchimeShowDetails
import SwiftUI

struct ShowDetailView: View {
  // MARK: Nested Types

  private enum LoadState {
    case loading
    case loaded(ShowDetails)
    case notFound
    case failed(any Error)
  }

  // MARK: SwiftUI Properties

  @Environment(\.horizontalSizeClass) private var horizontalSizeClass
  @Environment(\.verticalSizeClass) private var verticalSizeClass

  @State private var state: LoadState = .loading
  @State private var isLoading = false

  // MARK: Properties

  let service: ShowDetailsService
  let showID: Int
  var title: ShowTitle? = nil
  let website: Website
  let baseURL: URL
  let preferredTitleLanguage: PreferredTitleLanguage

  // MARK: Computed Properties

  private var displayTitle: ShowTitle? {
    if let title { return title }
    if case .loaded(let show) = self.state { return show.title }
    return nil
  }

  private var usesPortraitPoster: Bool {
    UIDevice.current.userInterfaceIdiom == .phone && self.horizontalSizeClass == .compact
      && self.verticalSizeClass == .regular
  }

  // MARK: Content Properties

  var body: some View {
    let title = self.displayTitle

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
    .toolbar {
      ToolbarItemGroup {
        Button("Добавить в список", systemImage: "rectangle.stack.badge.plus.fill") {

        }

        ShareLink(item: seriesWebsiteURL(baseURL: self.baseURL, showID: self.showID))
      }
    }
    .refreshable { await self.load() }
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
      PortraitPosterScrollView {
        PortraitPosterHeader(imageURL: show.posterURL) {
          let backdropFadeHeight: CGFloat = 64

          VStack(alignment: .leading) {
            Spacer(minLength: 0)

            VStack(alignment: .leading, spacing: 12) {
              VStack(alignment: .leading) {
                Group {
                  Text(show.title.preferredTitle(using: self.preferredTitleLanguage))
                    .font(.title2)

                  if let secondaryTitle = show.title.secondaryTitle(using: self.preferredTitleLanguage) {
                    Text(secondaryTitle)
                      .font(.title3)
                      .foregroundStyle(.secondary)
                  }
                }
                .fontWeight(.semibold)
                .lineLimit(2)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)
              }
              .frame(maxWidth: .infinity, alignment: .leading)

              if !show.genres.isEmpty {
                Text(show.genres.joined(separator: " • "))
                  .font(.subheadline)
              }

              if let description = show.descriptions.first?.value {
                Text(description)
                  .foregroundStyle(.secondary)
                  .font(.subheadline)
                  .lineLimit(5)
              }

              self.coverMetadata(for: show)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)
            .padding(.bottom)
            .padding(.top, backdropFadeHeight)
            .background {
              GeometryReader { geometry in
                let fadeEnd = backdropFadeHeight / max(backdropFadeHeight, geometry.size.height)
                let shadeOpacity = 0.65
                let stops = (0...8).map { step in
                  let progress = Double(step) / 8
                  let easedProgress = progress * progress * (3 - 2 * progress)
                  return Gradient.Stop(
                    color: .black.opacity(shadeOpacity * easedProgress),
                    location: fadeEnd * progress,
                  )
                }

                LinearGradient(
                  stops: stops + [.init(color: .black.opacity(shadeOpacity), location: 1)],
                  startPoint: .top,
                  endPoint: .bottom,
                )
              }
              .ignoresSafeArea(.container, edges: .horizontal)
            }
          }
          .frame(minHeight: 600)
          .colorScheme(.dark)
        }

        if !show.episodes.isEmpty {
          self.episodeList(show.episodes)
        }
      }
    }
    else {
      ScrollView {
        Color.clear
      }
    }
  }

  // MARK: Functions

  private func coverMetadata(for show: ShowDetails) -> some View {
    let seasonAndYear = show.airingSeason.map {
      AiringSeason(season: $0.season, year: show.year ?? $0.year).cardLabel
    } ?? show.year.map { String(localized: "\(String($0)) г.") }

    return FactChipLayout() {
      if let score = show.myAnimeListScore {
        let formattedScore = ShowScoreFormatter.string(for: score)
        self.factChip {
          Label(formattedScore, systemImage: "star.fill")
            .labelIconToTitleSpacing(4)
            .accessibilityLabel(Text("Оценка MyAnimeList \(formattedScore)"))
        }
      }

      if let seasonAndYear {
        self.factChip {
          Text(seasonAndYear)
        }
      }

      if let kind = show.kind {
        self.factChip {
          Text(kind.cardLabel)
        }
      }

      if let episodesTotal = show.episodesTotal {
        self.factChip {
          Text("\(episodesTotal, format: .number) эп.")
        }
      }
    }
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

  private func episodeList(_ episodes: [Show.Episode]) -> some View {
    LazyVStack(alignment: .leading) {
      SectionHeader(title: "Эпизоды", showsChevron: false)

      ForEach(episodes) { episode in
        Divider()

        Text(verbatim: episode.label)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.vertical, 8)
      }
    }
    .safeAreaPadding(.horizontal)
    .padding(.vertical)
  }

  private func load() async {
    guard !self.isLoading else { return }
    self.isLoading = true
    defer { self.isLoading = false }

    do {
      let details = try await self.service.load(id: self.showID, baseURL: self.baseURL)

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

private struct FactChipLayout: Layout {
  private let spacing: CGFloat = 6

  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
    let frames = self.frames(for: subviews, width: proposal.width ?? .infinity)
    return CGSize(width: frames.map(\.maxX).max() ?? 0, height: frames.map(\.maxY).max() ?? 0)
  }

  func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
    let frames = self.frames(for: subviews, width: bounds.width)
    for (subview, frame) in zip(subviews, frames) {
      subview.place(
        at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
        anchor: .topLeading,
        proposal: ProposedViewSize(frame.size),
      )
    }
  }

  private func frames(for subviews: Subviews, width: CGFloat) -> [CGRect] {
    var x: CGFloat = 0
    var y: CGFloat = 0
    var rowHeight: CGFloat = 0

    return subviews.map { subview in
      let idealSize = subview.sizeThatFits(.unspecified)
      let size = idealSize.width > width
        ? subview.sizeThatFits(ProposedViewSize(width: width, height: nil))
        : idealSize

      if x > 0, x + size.width > width {
        x = 0
        y += rowHeight + self.spacing
        rowHeight = 0
      }

      let frame = CGRect(origin: CGPoint(x: x, y: y), size: size)
      x += size.width + self.spacing
      rowHeight = max(rowHeight, size.height)
      return frame
    }
  }
}
