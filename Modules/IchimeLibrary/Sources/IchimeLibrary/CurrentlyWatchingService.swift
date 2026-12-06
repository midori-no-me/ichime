import IchimeAuthSession
import IchimeSettings

public struct CurrentlyWatchingService {
  private let anime365BaseURLRepository: Anime365BaseURLRepository
  private let authSession: AuthSession

  public init(anime365BaseURLRepository: Anime365BaseURLRepository, authSession: AuthSession) {
    self.anime365BaseURLRepository = anime365BaseURLRepository
    self.authSession = authSession
  }
}
