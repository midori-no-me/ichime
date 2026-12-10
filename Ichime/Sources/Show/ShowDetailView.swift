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
      ZStack {
        // ScrollView should never be empty, using Color.clear as a placeholder
        Color.clear

        if case .loaded = self.state {
          Text("asd")
        }
      }
    }
    .overlay {
      switch self.state {
      case .loading:
        ProgressView()
      case .notFound:
        ContentUnavailableView(
          "Тайтл не найден",
          systemImage: "exclamationmark.triangle",
          description: Text("Возможно, этого тайтла не существует. Либо он был удален из базы данных \(self.website.title)."),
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
