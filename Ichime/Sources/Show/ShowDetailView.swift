import IchimeCore
import IchimeSettings
import IchimeShowDetails
import SwiftUI

struct ShowDetailView: View {
  private enum LoadState {
    case loading
    case loaded(ShowDetails)
    case failed(any Error)
  }

  @State private var state: LoadState = .loading
  @State private var isLoading = false

  let service: ShowDetailsService
  let showID: Int
  let website: Website
  let baseURL: URL
  let preferredTitleLanguageRepository: PreferredTitleLanguageRepository

  var body: some View {
    ScrollView {
      switch self.state {
      case .loading:
        ProgressView()
          .containerRelativeFrame(.vertical)
      case .loaded(let show):
        VStack(alignment: .leading, spacing: 16) {
          ShowTitleView(title: show.title, preferredTitleLanguageRepository: self.preferredTitleLanguageRepository)
            .font(.title)

          if let url = show.posterURL {
            AsyncImage(url: url) { phase in
              if let image = phase.image {
                image.resizable().scaledToFit()
              }
              else {
                Image(systemName: "photo")
              }
            }
            .frame(maxHeight: 300)
            .accessibilityHidden(true)
          }

          if let description = show.description {
            Text(verbatim: description)
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
      case .failed(let error):
        ContentUnavailableView(
          "Не удалось загрузить тайтл",
          systemImage: "exclamationmark.triangle",
          description: Text(verbatim: error.localizedDescription),
        )
        .containerRelativeFrame(.vertical)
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

  private func load() async {
    guard !self.isLoading else { return }
    self.isLoading = true
    defer { self.isLoading = false }

    do {
      let details = try await self.service.load(id: self.showID, baseURL: self.baseURL)
      try Task.checkCancellation()
      self.state = .loaded(details)
    }
    catch {
      guard !Task.isCancelled else { return }
      self.state = .failed(error)
    }
  }
}
