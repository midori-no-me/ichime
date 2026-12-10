import IchimeCore
import IchimeSettings
import IchimeShow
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
  var title: ShowTitle? = nil
  let website: Website
  let baseURL: URL
  let preferredTitleLanguage: PreferredTitleLanguage

  private var displayTitle: ShowTitle? {
    if let title { return title }
    if case .loaded(let show) = self.state { return show.title }
    return nil
  }

  var body: some View {
    let title = self.displayTitle

    return ScrollView {
      switch self.state {
      case .loading:
        ProgressView()
          .containerRelativeFrame(.vertical)
      case .loaded(let show):
        VStack(alignment: .leading, spacing: 16) {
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

          ForEach(show.descriptions.indices, id: \.self) { index in
            let description = show.descriptions[index]
            VStack(alignment: .leading) {
              Text(verbatim: description.value)
              Text(verbatim: description.source)
                .font(.caption)
                .foregroundStyle(.secondary)
            }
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
    .navigationTitle(Text(verbatim: title?.preferredTitle(using: self.preferredTitleLanguage) ?? ""))
    .navigationSubtitle(Text(verbatim: title?.secondaryTitle(using: self.preferredTitleLanguage) ?? ""))
    .toolbarTitleDisplayMode(.large)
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
