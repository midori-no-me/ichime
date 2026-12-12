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
        ContentUnavailableView {
          Label(error.localizedDescription, systemImage: "exclamationmark.triangle")
        } description: {
          if let failureReason = (error as? LocalizedError)?.failureReason {
            Text(failureReason)
          }
        } actions: {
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
          VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading) {
              Text(show.title.preferredTitle(using: self.preferredTitleLanguage))
                .font(.title)
                .fontWeight(.semibold)

              if let secondaryTitle = show.title.secondaryTitle(using: self.preferredTitleLanguage) {
                Text(secondaryTitle)
                  .font(.title2)
                  .fontWeight(.semibold)
                  .foregroundStyle(.secondary)
              }
            }

            if let description = show.descriptions.first?.value {
              Text(description)
                .lineLimit(5)
            }
          }
          .frame(maxWidth: .infinity, alignment: .leading)
          .colorScheme(.dark)
          .padding(.horizontal)
          .padding(.bottom)
          .background(LinearGradient(
            gradient: .init(colors: [.clear, .black.opacity(0.7), .black.opacity(0.7)]),
            startPoint: .top,
            endPoint: .bottom
          ))
        }

        ForEach(0..<100) { i in
          Text(String(i))
            .safeAreaPadding(.horizontal)
            .frame(maxWidth: .infinity, alignment: .leading)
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
