import IchimeCore
import IchimeSettings
import IchimeShow
import IchimeShowDetails
import SwiftUI

struct ShowDetailView: View {
  private enum LoadState {
    case loading
    case loaded(ShowDetails)
    case notFound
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

    return ScrollView(.vertical) {
      switch self.state {
      case .loaded:
        Text("asd")
      case .loading:
        ProgressView()
          .containerRelativeFrame([.horizontal, .vertical])
      case .notFound:
        ContentUnavailableView(
          "Тайтл не найден",
          systemImage: "exclamationmark.triangle",
          description: Text("Возможно, этого тайтла не существует. Либо он был удален из базы данных \(self.website.title)."),
        )
        .containerRelativeFrame([.horizontal, .vertical])
      case .failed(let error):
        let failureReason = (error as? LocalizedError)?.failureReason

        ContentUnavailableView(
          error.localizedDescription,
          systemImage: "exclamationmark.triangle",
          description: failureReason.flatMap { Text($0) },
        )
        .containerRelativeFrame([.horizontal, .vertical])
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
