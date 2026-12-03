import SwiftUI

struct ContentView: View {

    @StateObject private var audio = InstrumentAudioManager()

    var body: some View {

        NavigationStack {

            ScrollView {

                VStack(spacing: 22) {

                    // HEADER

                    VStack(alignment: .leading, spacing: 6) {

                        Text("Swar Accompaniment")
                            .font(.largeTitle)
                            .fontWeight(.bold)

                        Text("Choose your instruments and practise.")
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)


                    // TANPURA CARD

                    instrumentCard(
                        title: "Tanpura",
                        subtitle: "Continuous pitch reference",
                        symbol: "waveform"
                    ) {

                        Toggle(
                            "Enable Tanpura",
                            isOn: Binding(
                                get: { audio.tanpuraEnabled },
                                set: { audio.setTanpuraEnabled($0) }
                            )
                        )

                        Divider()

                        Picker(
                            "Sa / Pitch",
                            selection: Binding(
                                get: { audio.tanpuraPitch },
                                set: { audio.updatePitch($0) }
                            )
                        ) {

                            Text("C").tag("C")
                            Text("D").tag("D")
                            Text("E").tag("E")
                        }
                        .disabled(!audio.tanpuraEnabled)

                        Divider()

                        VStack(alignment: .leading, spacing: 8) {

                            HStack {
                                Text("Volume")
                                Spacer()
                                Text("\(Int(audio.tanpuraVolume * 100))%")
                                    .foregroundStyle(.secondary)
                            }

                            Slider(
                                value: Binding(
                                    get: { Double(audio.tanpuraVolume) },
                                    set: { audio.updateTanpuraVolume(Float($0)) }
                                ),
                                in: 0...1
                            )
                            .tint(.green)
                            .disabled(!audio.tanpuraEnabled)
                        }
                    }


                    // TABLA CARD

                    instrumentCard(
                        title: "Tabla",
                        subtitle: "Rhythmic accompaniment",
                        symbol: "music.note.list"
                    ) {

                        Toggle(
                            "Enable Tabla",
                            isOn: Binding(
                                get: { audio.tablaEnabled },
                                set: { audio.setTablaEnabled($0) }
                            )
                        )

                        Divider()

                        HStack {
                            Text("Taal")
                            Spacer()
                            Text("Teentaal · 16 Beats")
                                .foregroundStyle(.secondary)
                        }

                        Divider()

                        Picker(
                            "Tempo",
                            selection: Binding(
                                get: { audio.tablaTempo },
                                set: { audio.updateTempo($0) }
                            )
                        ) {

                            Text("60 BPM").tag(60)
                            Text("80 BPM").tag(80)
                            Text("100 BPM").tag(100)
                        }
                        .disabled(!audio.tablaEnabled)

                        Divider()

                        VStack(alignment: .leading, spacing: 8) {

                            HStack {
                                Text("Volume")
                                Spacer()
                                Text("\(Int(audio.tablaVolume * 100))%")
                                    .foregroundStyle(.secondary)
                            }

                            Slider(
                                value: Binding(
                                    get: { Double(audio.tablaVolume) },
                                    set: { audio.updateTablaVolume(Float($0)) }
                                ),
                                in: 0...1
                            )
                            .tint(.green)
                            .disabled(!audio.tablaEnabled)
                        }
                    }


                    // PLAYBACK CONTROLS

                    VStack(spacing: 14) {

                        HStack {
                            Circle()
                                .fill(audio.isPlaying ? .green : .gray)
                                .frame(width: 9, height: 9)

                            Text(
                                audio.isPlaying
                                ? "Instruments Playing"
                                : audio.isPaused
                                ? "Playback Paused"
                                : "Ready to Play"
                            )
                            .fontWeight(.medium)

                            Spacer()
                        }

                        HStack(spacing: 12) {

                            Button {
                                audio.playSelectedInstruments()
                            } label: {

                                Label("Play", systemImage: "play.fill")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.green)

                            Button {
                                if audio.isPaused {
                                    audio.resumePlayers()
                                } else {
                                    audio.pausePlayers()
                                }
                            } label: {

                                Label(
                                    audio.isPaused ? "Resume" : "Pause",
                                    systemImage: audio.isPaused
                                    ? "playpause.fill"
                                    : "pause.fill"
                                )
                                .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)

                            Button {
                                audio.stopPlayers()
                            } label: {

                                Image(systemName: "stop.fill")
                                    .frame(width: 24)
                            }
                            .buttonStyle(.bordered)
                            .tint(.red)
                        }
                    }
                    .padding()
                    .background(
                        Color(uiColor: .secondarySystemBackground)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18))

                }
                .padding()
            }
            .background(Color(uiColor: .systemBackground))
            .navigationTitle("Instruments")
            .navigationBarTitleDisplayMode(.inline)
        }
    }


    // REUSABLE INSTRUMENT CARD

    func instrumentCard<Content: View>(
        title: String,
        subtitle: String,
        symbol: String,
        @ViewBuilder content: () -> Content
    ) -> some View {

        VStack(alignment: .leading, spacing: 16) {

            HStack(spacing: 12) {

                Image(systemName: symbol)
                    .font(.title2)
                    .foregroundStyle(.green)
                    .frame(width: 44, height: 44)
                    .background(.green.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 4) {

                    Text(title)
                        .font(.headline)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            content()
        }
        .padding()
        .background(
            Color(uiColor: .secondarySystemBackground)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}

#Preview {
    ContentView()
}
