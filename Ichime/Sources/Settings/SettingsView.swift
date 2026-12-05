import Foundation
import OrderedCollections
import SwiftUI

struct SettingsView: View {
  @Environment(\.dismiss) private var dismiss

  private let anime365BaseURLRepository: Anime365BaseURLRepository
  private let hentai365BaseURLRepository: Hentai365BaseURLRepository

  private var appName: String {
    Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? Bundle.main.object(
      forInfoDictionaryKey: "CFBundleName"
    ) as? String ?? "Unknown"
  }

  private var appVersion: String {
    Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.0"
  }

  private var appBuild: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "0" }

  private var isDebugBuild: Bool {
    #if DEBUG
      true
    #else
      false
    #endif
  }

  init(
    anime365BaseURLRepository: Anime365BaseURLRepository,
    hentai365BaseURLRepository: Hentai365BaseURLRepository,
  ) {
    self.anime365BaseURLRepository = anime365BaseURLRepository
    self.hentai365BaseURLRepository = hentai365BaseURLRepository
  }

  var body: some View {
    Form {
      Section("Адреса сайтов") {
        NavigationLink {
          Anime365BaseURLView(repository: self.anime365BaseURLRepository)
        } label: {
          HStack {
            Text(verbatim: "Anime 365")

            Spacer()

            Text(verbatim: self.anime365BaseURLRepository.baseURL.host() ?? "")
              .foregroundStyle(.secondary)
          }
        }

        NavigationLink {
          Hentai365BaseURLView(repository: self.hentai365BaseURLRepository)
        } label: {
          HStack {
            Text(verbatim: "Hentai 365")

            Spacer()

            Text(verbatim: self.hentai365BaseURLRepository.baseURL.host() ?? "")
              .foregroundStyle(.secondary)
          }
        }
      }

      Section {
      } header: {
        Text("О приложении")
      } footer: {
        Text(verbatim: "\(self.appName) \(self.appVersion) (\(self.appBuild)) \(self.isDebugBuild ? "Debug" : "")")
      }
    }
    .navigationTitle("Настройки")
    #if !os(macOS)
      .navigationBarTitleDisplayMode(.inline)
    #endif
    .toolbar {
      ToolbarItem(placement: .cancellationAction) {
        Button(role: .close) {
          self.dismiss()
        }
      }
    }
  }
}
