import SwiftUI

struct PortraitPosterHeader<Overlay: View>: View {
  let imageURL: URL?
  @ViewBuilder let overlay: Overlay

  var body: some View {

  }
}


#Preview {
  NavigationStack {
    ScrollView {
      PortraitPosterHeader(imageURL: URL(string: "https://smotret-anime.app/posters/43887.15308912024.jpg")) {
        VStack(alignment: .leading) {
          Text("Fool Night")
            .font(.title)
            .fontWeight(.semibold)

          Text("ONA · 2026")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .safeAreaPadding(.horizontal)
        .padding(.bottom)
        .foregroundStyle(.white)
      }

      ForEach(0..<100) { i in
        Text(String(i))
      }
      .safeAreaPadding(.horizontal)
      .frame(maxWidth: .infinity, alignment: .leading)
    }
    .refreshable { try? await Task.sleep(for: .seconds(1)) }
    .toolbar {
      Button("Share", systemImage: "square.and.arrow.up") {}
    }
  }
}
