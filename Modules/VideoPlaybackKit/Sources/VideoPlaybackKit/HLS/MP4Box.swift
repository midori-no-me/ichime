import Foundation

enum HLSStreamError: Error {
  case unsupportedMP4
  case invalidRange
  case unavailable
}

struct MP4Box {
  // MARK: Properties

  let type: String
  let data: Data
  let headerSize: Int

  // MARK: Computed Properties

  var payload: Data { self.data.dropFirst(self.headerSize) }

  // MARK: Static Functions

  static func children(in data: Data) throws -> [Self] {
    var rest = data
    var boxes: [Self] = []
    while !rest.isEmpty {
      let (type, size, headerSize) = try Self.header(rest, remaining: rest.count)
      boxes.append(Self(type: type, data: rest.prefix(size), headerSize: headerSize))
      rest = rest.dropFirst(size)
    }
    return boxes
  }

  static func header(_ data: Data, remaining: Int) throws -> (String, Int, Int) {
    let length = try data.mp4UInt32(0)
    guard data.count >= 8 else { throw HLSStreamError.unsupportedMP4 }

    let type = String(decoding: data.dropFirst(4).prefix(4), as: UTF8.self)
    let headerSize = length == 1 ? 16 : 8
    let extendedSize = length == 1 ? try data.mp4UInt64(8) : UInt64(length)
    let size = length == 0 ? remaining : Int(clamping: extendedSize)
    guard size >= headerSize, size <= remaining else { throw HLSStreamError.unsupportedMP4 }

    return (type, size, headerSize)
  }

  static func make(_ type: String, _ payload: Data = Data()) -> Data {
    var data = Data()
    data.appendMP4(UInt32(payload.count + 8))
    data.append(contentsOf: type.utf8)
    data.append(payload)
    return data
  }

  static func full(_ type: String, flags: UInt32 = 0, _ payload: Data = Data()) -> Data {
    var contents = Data()
    contents.appendMP4(flags)
    contents.append(payload)
    return Self.make(type, contents)
  }

  // MARK: Functions

  func child(_ type: String) throws -> Self {
    guard let box = try Self.children(in: self.payload).first(where: { $0.type == type }) else {
      throw HLSStreamError.unsupportedMP4
    }

    return box
  }
}

extension Data {
  func mp4UInt32(_ offset: Int) throws -> UInt32 {
    guard offset >= 0, offset <= self.count - 4 else { throw HLSStreamError.unsupportedMP4 }

    return self.withUnsafeBytes { UInt32(bigEndian: $0.loadUnaligned(fromByteOffset: offset, as: UInt32.self)) }
  }

  func mp4UInt64(_ offset: Int) throws -> UInt64 {
    guard offset >= 0, offset <= self.count - 8 else { throw HLSStreamError.unsupportedMP4 }

    return self.withUnsafeBytes { UInt64(bigEndian: $0.loadUnaligned(fromByteOffset: offset, as: UInt64.self)) }
  }

  mutating func appendMP4<T: FixedWidthInteger>(_ value: T) {
    Swift.withUnsafeBytes(of: value.bigEndian) { self.append(contentsOf: $0) }
  }
}
