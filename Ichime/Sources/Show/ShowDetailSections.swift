import IchimeShow
import IchimeShowDetails
import IchimeUtils
import SwiftUI

struct ShowDetailSections: View {
  // MARK: Properties

  let show: ShowDetails

  #if os(tvOS)
    private let portraitWidth: CGFloat = 184
    private let descriptionWidth: CGFloat = 640
  #else
    private let portraitWidth: CGFloat = 128
    private let descriptionWidth: CGFloat = 400
  #endif

  // MARK: Content Properties

  var body: some View {
    if !self.show.personRoles.isEmpty {
      self.peopleSection
    }

    if !self.show.studios.isEmpty || !self.show.descriptions.isEmpty {
      self.section("О тайтле") {
        HStack(alignment: .top, spacing: 16) {
          ForEach(self.show.studios) { studio in
            self.card {
              self.studioCard(studio)
            }
          }

          ForEach(self.show.descriptions.indices, id: \.self) { index in
            self.card {
              self.descriptionCard(self.show.descriptions[index])
            }
            .containerRelativeFrame(.horizontal) { width, _ in
              min(width * 0.9, self.descriptionWidth)
            }
          }
        }
      }
    }
  }

  private var peopleSection: some View {
    self.section("Люди") {
      LazyHStack(alignment: .top, spacing: 16) {
        ForEach(self.show.personRoles) { role in
          self.card {
            VStack(spacing: 6) {
              self.personPortrait(role)

              Text(verbatim: role.name)
                .font(.caption.weight(.semibold))
                .lineLimit(2)

              if !role.rolesRu.isEmpty {
                Text(verbatim: role.rolesRu.joined(separator: ", "))
                  .font(.caption2)
                  .foregroundStyle(.secondary)
                  .lineLimit(2)
              }
            }
            .multilineTextAlignment(.center)
            .frame(width: self.portraitWidth)
            .accessibilityElement(children: .combine)
          }
        }
      }
    }
  }

  // MARK: Content Methods

  private func section<Content: View>(
    _ title: LocalizedStringKey,
    @ViewBuilder content: () -> Content,
  ) -> some View {
    VStack(alignment: .leading, spacing: 12) {
      SectionHeader(title)
        .frame(maxWidth: .infinity, alignment: .leading)

      ScrollView(.horizontal, content: content)
        .scrollIndicators(.hidden)
    }
  }

  private func personPortrait(_ role: ShowDetails.Role) -> some View {
    Color.clear
      .aspectRatio(1, contentMode: .fit)
      .background(.quaternary)
      .overlay {
        AsyncImage(url: role.posterURL) { phase in
          if let image = phase.image {
            image.resizable().scaledToFill()
          }
          else {
            Text(verbatim: initials(from: role.name))
              .font(.title2.weight(.medium))
          }
        }
      }
      .clipShape(Circle())
      .accessibilityHidden(true)
  }

  private func studioCard(_ studio: ShowDetails.Studio) -> some View {
    VStack(spacing: 8) {
      Color.clear
        .aspectRatio(16 / 9, contentMode: .fit)
        .overlay {
          AsyncImage(url: studio.imageURL) { phase in
            if let image = phase.image {
              image.resizable().scaledToFit()
            }
            else {
              Image(systemName: "building.2")
                .foregroundStyle(.secondary)
            }
          }
        }
        .accessibilityHidden(true)

      Text(verbatim: studio.name)
        .font(.caption.weight(.semibold))
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
    }
    .padding(12)
    .frame(width: self.portraitWidth)
    .background(.quaternary, in: .rect(cornerRadius: 12))
  }

  private func descriptionCard(_ description: ShowDescription) -> some View {
    VStack(alignment: .leading, spacing: 8) {
      if !description.source.isEmpty {
        Text(verbatim: description.source)
          .font(.caption.weight(.semibold))
      }

      Text(verbatim: description.continuousText)
        .font(.caption)
        .foregroundStyle(.secondary)
    }
    .fixedSize(horizontal: false, vertical: true)
    .padding(16)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(.quaternary, in: .rect(cornerRadius: 12))
    .accessibilityElement(children: .combine)
  }

  @ViewBuilder
  private func card<Content: View>(@ViewBuilder content: () -> Content) -> some View {
    #if os(tvOS)
      Button(action: {}, label: content)
        .buttonStyle(.borderless)
    #else
      content()
    #endif
  }
}
