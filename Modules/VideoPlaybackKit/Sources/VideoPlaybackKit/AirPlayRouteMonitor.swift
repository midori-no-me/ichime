#if os(iOS)
  import AVFoundation
  import Darwin
  import Network

  @MainActor final class AirPlayRouteMonitor {
    // MARK: Nested Types

    struct Route: Equatable {
      let wifiAddress: String?
      let usesAirPlay: Bool
    }

    // MARK: Properties

    private let player: AVPlayer
    private let network = NWPathMonitor(requiredInterfaceType: .wifi)
    private let onChange: (Route) -> Void
    private var notification: (any NSObjectProtocol)?
    private var externalPlayback: NSKeyValueObservation?
    private var updateTask: Task<Void, Never>?
    private var wifiAddress: String?
    private var currentRoute: Route?

    // MARK: Computed Properties

    private var route: Route {
      let hasAirPlayAudio = AVAudioSession.sharedInstance().currentRoute.outputs.contains { $0.portType == .airPlay }
      return Route(wifiAddress: self.wifiAddress, usesAirPlay: hasAirPlayAudio || self.player.isExternalPlaybackActive)
    }

    // MARK: Lifecycle

    init(player: AVPlayer, onChange: @escaping (Route) -> Void) {
      self.player = player
      self.onChange = onChange

      self.network.pathUpdateHandler = { [weak self] path in
        Task { @MainActor in
          guard let self, self.notification != nil else { return }

          self.wifiAddress = Self.wifiAddress(on: path)
          self.update(immediately: true)
        }
      }
      self.notification = NotificationCenter.default.addObserver(
        forName: AVAudioSession.routeChangeNotification,
        object: AVAudioSession.sharedInstance(),
        queue: .main,
      ) { [weak self] _ in
        Task { @MainActor in self?.update() }
      }
      self.externalPlayback = player.observe(\.isExternalPlaybackActive, options: [.new]) { [weak self] _, _ in
        Task { @MainActor in self?.update() }
      }
      self.network.start(queue: .main)
    }

    // MARK: Static Functions

    private static func wifiAddress(on path: NWPath) -> String? {
      guard path.status == .satisfied, path.usesInterfaceType(.wifi) else { return nil }

      let interfaces = Set(path.availableInterfaces.filter { $0.type == .wifi }.map(\.name))
      var list: UnsafeMutablePointer<ifaddrs>?
      guard getifaddrs(&list) == 0 else { return nil }

      defer { freeifaddrs(list) }

      var current = list
      while let entry = current?.pointee {
        current = entry.ifa_next
        guard interfaces.contains(String(cString: entry.ifa_name)), let address = entry.ifa_addr,
          address.pointee.sa_family == AF_INET
        else { continue }

        var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
        if getnameinfo(
          address,
          socklen_t(address.pointee.sa_len),
          &host,
          socklen_t(host.count),
          nil,
          0,
          NI_NUMERICHOST,
        )
          == 0
        {
          return String(decoding: host.prefix(while: { $0 != 0 }).map(UInt8.init(bitPattern:)), as: UTF8.self)
        }
      }
      return nil
    }

    // MARK: Functions

    func stop() {
      self.updateTask?.cancel()
      self.externalPlayback = nil
      if let notification = self.notification {
        NotificationCenter.default.removeObserver(notification)
        self.notification = nil
      }
      self.network.cancel()
    }

    private func update(immediately: Bool = false) {
      guard self.notification != nil else { return }

      self.updateTask?.cancel()
      let route = self.route
      guard self.currentRoute != route else { return }

      if immediately || route.usesAirPlay || self.currentRoute?.usesAirPlay != true {
        self.publish(route)
      }
      else {
        // External video can briefly become inactive when AVPlayer replaces its item.
        self.updateTask = Task { [weak self] in
          try? await Task.sleep(for: .milliseconds(900))
          guard !Task.isCancelled, let self else { return }

          self.publish(self.route)
        }
      }
    }

    private func publish(_ route: Route) {
      guard self.currentRoute != route else { return }

      self.currentRoute = route
      self.onChange(route)
    }
  }
#endif
