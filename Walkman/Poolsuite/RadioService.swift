import Foundation
import AVFoundation
import Combine

/// Plays the public Poolsuite FM live stream.
/// Stream endpoint extracted from the app bundle (public mount point).
final class RadioService: NSObject, ObservableObject, AVPlayerItemMetadataOutputPushDelegate {
    static let shared = RadioService()

    static let streamURL = URL(string: "https://s5.radio.co/sc9cb59935/listen")!

    @Published private(set) var isPlaying = false
    @Published private(set) var isBuffering = false
    @Published private(set) var nowPlayingText: String = "Poolsuite: ON AIR"

    private var player: AVPlayer?
    private var statusObservation: NSKeyValueObservation?
    private var rateObservation: NSKeyValueObservation?

    private override init() {
        super.init()
        configureAudioSession()
    }

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            // Non-fatal: playback will just respect the current route.
        }
    }

    func toggle() {
        isPlaying ? stop() : play()
    }

    func play() {
        configureAudioSession()
        if player == nil {
            let item = AVPlayerItem(url: Self.streamURL)
            let metadataOutput = AVPlayerItemMetadataOutput(identifiers: nil)
            metadataOutput.setDelegate(self, queue: .main)
            item.add(metadataOutput)
            let player = AVPlayer(playerItem: item)
            player.automaticallyWaitsToMinimizeStalling = true
            statusObservation = item.observe(\.status, options: [.new]) { [weak self] item, _ in
                DispatchQueue.main.async {
                    self?.isBuffering = (item.status == .unknown)
                    if item.status == .failed {
                        self?.isPlaying = false
                    }
                }
            }
            rateObservation = player.observe(\.rate, options: [.new]) { [weak self] player, _ in
                DispatchQueue.main.async {
                    self?.isPlaying = player.rate > 0
                }
            }
            self.player = player
        }
        player?.play()
        isPlaying = true
        isBuffering = true
    }

    func stop() {
        player?.pause()
        player = nil
        statusObservation = nil
        rateObservation = nil
        isPlaying = false
        isBuffering = false
    }

    // MARK: Live metadata (icy StreamTitle)
    func metadataOutput(_ output: AVPlayerItemMetadataOutput, didOutputTimedMetadataGroups groups: [AVTimedMetadataGroup], from track: AVPlayerItemTrack?) {
        for group in groups {
            for item in group.items {
                item.loadValuesAsynchronously(forKeys: ["value"]) { [weak self] in
                    guard let value = item.value as? String, !value.isEmpty else { return }
                    DispatchQueue.main.async {
                        self?.nowPlayingText = value
                    }
                }
            }
        }
    }
}
