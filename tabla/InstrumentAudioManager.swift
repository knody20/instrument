import Foundation
import AVFoundation
import Combine

@MainActor
final class InstrumentAudioManager: ObservableObject {

    // MARK: - User Settings

    @Published var tanpuraEnabled = true
    @Published var tablaEnabled = true

    @Published var tanpuraPitch = "D"
    @Published var tablaTempo = 80

    @Published var tanpuraVolume: Float = 0.6
    @Published var tablaVolume: Float = 0.35

    @Published private(set) var isPlaying = false
    @Published private(set) var isPaused = false

    // MARK: - Audio Players

    private var tanpuraPlayer: AVAudioPlayer?
    private var tablaPlayer: AVAudioPlayer?

    // MARK: - Initial Setup

    init() {
        configureAudioSession()
    }

    private func configureAudioSession() {

        do {
            let session = AVAudioSession.sharedInstance()

            try session.setCategory(
                .playback,
                mode: .default,
                options: [.mixWithOthers]
            )

            try session.setActive(true)

        } catch {
            print("Audio session error:", error)
        }
    }

    // MARK: - Load Audio

    private func createPlayer(
        fileName: String,
        volume: Float
    ) -> AVAudioPlayer? {

        guard let url = Bundle.main.url(
            forResource: fileName,
            withExtension: "mp3"
        ) else {
            print("Audio file not found:", fileName)
            return nil
        }

        do {
            let player = try AVAudioPlayer(contentsOf: url)

            player.numberOfLoops = -1
            player.volume = volume

            player.prepareToPlay()

            return player

        } catch {
            print("Player creation error:", error)
            return nil
        }
    }

    // MARK: - Prepare Tanpura

    private func prepareTanpura() -> Bool {

        let fileName = "tanpura_\(tanpuraPitch)"

        if tanpuraPlayer == nil {
            tanpuraPlayer = createPlayer(
                fileName: fileName,
                volume: tanpuraVolume
            )
        }

        return tanpuraPlayer != nil
    }

    // MARK: - Prepare Tabla

    private func prepareTabla() -> Bool {

        let fileName = "tabla_teentaal_\(tablaTempo)"

        if tablaPlayer == nil {
            tablaPlayer = createPlayer(
                fileName: fileName,
                volume: tablaVolume
            )
        }

        return tablaPlayer != nil
    }

    // MARK: - Play Selected Instruments

    func playSelectedInstruments() {

        stopPlayers()

        var players: [AVAudioPlayer] = []

        if tanpuraEnabled {

            if prepareTanpura(),
               let player = tanpuraPlayer {
                players.append(player)
            } else {
                return
            }
        }

        if tablaEnabled {

            if prepareTabla(),
               let player = tablaPlayer {
                players.append(player)
            } else {
                return
            }
        }

        guard !players.isEmpty else { return }

        // Start selected players at a shared audio time.
        let startTime = players[0].deviceCurrentTime + 0.1

        for player in players {
            player.play(atTime: startTime)
        }

        isPlaying = true
        isPaused = false
    }

    // MARK: - Pause

    func pausePlayers() {

        tanpuraPlayer?.pause()
        tablaPlayer?.pause()

        isPaused = true
        isPlaying = false
    }

    // MARK: - Resume

    func resumePlayers() {

        if tanpuraEnabled {
            _ = prepareTanpura()
        }

        if tablaEnabled {
            _ = prepareTabla()
        }

        var players: [AVAudioPlayer] = []

        if tanpuraEnabled, let player = tanpuraPlayer {
            players.append(player)
        }

        if tablaEnabled, let player = tablaPlayer {
            players.append(player)
        }

        guard !players.isEmpty else { return }

        let startTime = players[0].deviceCurrentTime + 0.1

        for player in players {
            player.play(atTime: startTime)
        }

        isPlaying = true
        isPaused = false
    }

    // MARK: - Stop

    func stopPlayers() {

        tanpuraPlayer?.stop()
        tablaPlayer?.stop()

        tanpuraPlayer = nil
        tablaPlayer = nil

        isPlaying = false
        isPaused = false
    }

    // MARK: - Volume Controls

    func updateTanpuraVolume(_ value: Float) {

        tanpuraVolume = value
        tanpuraPlayer?.volume = value
    }

    func updateTablaVolume(_ value: Float) {

        tablaVolume = value
        tablaPlayer?.volume = value
    }

    // MARK: - Change Settings

    func updatePitch(_ pitch: String) {

        tanpuraPitch = pitch
        restartIfPlaying()
    }

    func updateTempo(_ tempo: Int) {

        tablaTempo = tempo
        restartIfPlaying()
    }

    func restartIfPlaying() {

        guard isPlaying || isPaused else { return }

        playSelectedInstruments()
    }
    func setTanpuraEnabled(_ enabled: Bool) {

        tanpuraEnabled = enabled

        if isPlaying || isPaused {
            playSelectedInstruments()
        }
    }

    func setTablaEnabled(_ enabled: Bool) {

        tablaEnabled = enabled

        if isPlaying || isPaused {
            playSelectedInstruments()
        }
    }
}

