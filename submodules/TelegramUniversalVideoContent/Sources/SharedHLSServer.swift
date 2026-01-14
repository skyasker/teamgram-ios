import Foundation
import SwiftSignalKit
import Postbox
import TelegramCore

// Stub for SharedHLSServer from TelegramVoip (removed)
public enum SharedHLSServer {
    public protocol Source: AnyObject {
        var id: String { get }
        var postbox: Postbox { get }
        var userLocation: MediaResourceUserLocation { get }
        var playlistFiles: [Int: FileMediaReference] { get }
        var qualityFiles: [Int: FileMediaReference] { get }

        func arbitraryFileData(path: String) -> Signal<(data: Data, contentType: String)?, NoError>
        func masterPlaylistData() -> Signal<String, NoError>
        func playlistData(quality: Int) -> Signal<String, NoError>
    }
}
