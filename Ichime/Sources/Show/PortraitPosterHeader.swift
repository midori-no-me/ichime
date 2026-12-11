import SwiftUI

struct PortraitPosterHeader<Content: View>: View {
  let posterURL: URL?
  @ViewBuilder let content: Content

  var body: some View {
    self.content
  }
}

#Preview {
  NavigationStack {
    ScrollView(.vertical) {
      VStack {
        PortraitPosterHeader(posterURL: URL(string: "https://smotret-anime.app/posters/43887.15308912024.jpg")!) {
          Text("Aboba")
            .font(.title)
            .fontWeight(.semibold)
            .frame(maxWidth: .infinity, alignment: .leading)
            .safeAreaPadding()
        }

        ForEach(0..<100) { i in
          Text(String(i))
        }
      }
      .frame(maxWidth: .infinity)
    }
    .navigationTitle("Foo Bar")
    .navigationSubtitle("Foo Bar")
    .navigationBarTitleDisplayMode(.automatic)
    .refreshable {

    }
  }
}
