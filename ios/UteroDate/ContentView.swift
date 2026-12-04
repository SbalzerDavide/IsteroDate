import SwiftUI

struct ContentView: View {
    @AppStorage("lastPeriod") private var lastPeriodTimestamp = Date.now.timeIntervalSinceReferenceDate
    @AppStorage("cycleLength") private var cycleLength = CycleCalculator.defaultCycleLength
    @AppStorage("periodLength") private var periodLength = CycleCalculator.defaultPeriodLength
    /// `--show-info` apre subito il foglio informazioni (usato per gli screenshot dell'App Store).
    @State private var showingInfo = ProcessInfo.processInfo.arguments.contains("--show-info")

    private var lastPeriod: Binding<Date> {
        Binding(
            get: { min(Date(timeIntervalSinceReferenceDate: lastPeriodTimestamp), .now) },
            set: { lastPeriodTimestamp = $0.timeIntervalSinceReferenceDate }
        )
    }

    private var cycles: [CycleWindow] {
        CycleCalculator.cycles(
            lastPeriod: lastPeriod.wrappedValue,
            cycleLength: cycleLength,
            periodLength: periodLength
        )
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 20) {
                        InputPanel(
                            lastPeriod: lastPeriod,
                            cycleLength: $cycleLength,
                            periodLength: $periodLength
                        )

                        Text("Prossimi \(CycleCalculator.cycleCount) cicli")
                            .font(.title2.bold())
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 4)
                            .padding(.top, 8)

                        ForEach(cycles) { cycle in
                            CycleCard(cycle: cycle)
                                .id(cycle.number)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 32)
                    .frame(maxWidth: 700)
                    .frame(maxWidth: .infinity)
                }
                .onAppear {
                    // `-scrollToCycle N` porta in vista il ciclo N (usato per gli screenshot dell'App Store).
                    let target = UserDefaults.standard.integer(forKey: "scrollToCycle")
                    if target > 0 { proxy.scrollTo(target, anchor: .top) }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) { AdBanner() }
            .scrollEdgeEffectStyle(.soft, for: .top)
            .background { BackgroundGradient() }
            .navigationTitle("UteroDate")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Informazioni", systemImage: "info") {
                        showingInfo = true
                    }
                }
            }
            .sheet(isPresented: $showingInfo) {
                InfoSheet()
                    .presentationDetents([.medium, .large])
            }
        }
    }
}

// MARK: - Input

private struct InputPanel: View {
    @Binding var lastPeriod: Date
    @Binding var cycleLength: Int
    @Binding var periodLength: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            DatePicker(
                "Ultima mestruazione",
                selection: $lastPeriod,
                in: ...Date.now,
                displayedComponents: .date
            )
            .font(.headline)

            Divider()

            StepperRow(
                title: "Durata del ciclo",
                footnote: "Giorni tra l'inizio di una mestruazione e la successiva",
                value: $cycleLength,
                range: CycleCalculator.cycleLengthRange
            )

            Divider()

            StepperRow(
                title: "Durata del flusso",
                footnote: "Il giorno di inizio conta come giorno 1",
                value: $periodLength,
                range: CycleCalculator.periodLengthRange
            )
        }
        .padding(20)
        .glassEffect(.regular, in: .rect(cornerRadius: 28))
    }
}

private struct StepperRow: View {
    let title: LocalizedStringKey
    let footnote: LocalizedStringKey
    @Binding var value: Int
    let range: ClosedRange<Int>

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Stepper(value: $value, in: range) {
                HStack {
                    Text(title).font(.headline)
                    Spacer()
                    Text("\(value) giorni")
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                        .contentTransition(.numericText(value: Double(value)))
                }
            }
            .sensoryFeedback(.selection, trigger: value)
            Text(footnote)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .animation(.snappy, value: value)
    }
}

// MARK: - Risultati

private struct CycleCard: View {
    let cycle: CycleWindow

    private var today: Date { Calendar.current.startOfDay(for: .now) }

    /// La data consigliata è il primo lunedì non ancora passato.
    private var recommended: Date? {
        cycle.mondays.first { $0 >= today }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                Text("Ciclo \(cycle.number)")
                    .font(.title3.bold())
                Spacer()
                Label {
                    Text(cycle.start, format: .dateTime.day().month(.abbreviated).year())
                } icon: {
                    Image(systemName: "drop.fill").foregroundStyle(.red)
                }
                .font(.subheadline.weight(.semibold))
                .accessibilityLabel(Text("Inizio mestruazione \(cycle.start, format: .dateTime.day().month(.wide).year())"))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Fine flusso: \(cycle.endOfPeriod, format: .dateTime.day().month(.wide))")
                Text("Finestra utile: \(cycle.windowStart, format: .dateTime.day().month(.abbreviated)) – \(cycle.windowEnd, format: .dateTime.day().month(.abbreviated))")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)

            if cycle.mondays.isEmpty {
                Label("Nessun lunedì disponibile in questo intervallo", systemImage: "exclamationmark.triangle")
                    .font(.subheadline)
                    .foregroundStyle(.orange)
            } else {
                GlassEffectContainer(spacing: 8) {
                    VStack(spacing: 8) {
                        ForEach(cycle.mondays, id: \.self) { monday in
                            MondayRow(
                                date: monday,
                                cycle: cycle,
                                isRecommended: monday == recommended,
                                isPast: monday < today
                            )
                        }
                    }
                }
            }
        }
        .padding(20)
        .glassEffect(.regular, in: .rect(cornerRadius: 28))
    }
}

private struct MondayRow: View {
    let date: Date
    let cycle: CycleWindow
    let isRecommended: Bool
    let isPast: Bool

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(date, format: .dateTime.weekday(.wide).day().month(.wide))
                    .font(.headline)
                Text("Giorno \(CycleCalculator.dayOfCycle(date, in: cycle)) del ciclo · \(CycleCalculator.daysAfterPeriod(date, in: cycle)) giorni dopo il flusso")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 8)
            badge
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .glassEffect(
            isRecommended ? .regular.tint(.green.opacity(0.35)) : .regular,
            in: .rect(cornerRadius: 18)
        )
        .opacity(isPast ? 0.5 : 1)
    }

    @ViewBuilder
    private var badge: some View {
        if isPast {
            Text("Passata")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        } else if isRecommended {
            Label("Consigliata", systemImage: "checkmark.seal.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.green)
        } else {
            Text("Alternativa")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Sfondo

/// Il vetro ha bisogno di contenuto colorato dietro di sé per risaltare.
private struct BackgroundGradient: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let colors: [Color] = colorScheme == .dark
            ? [.indigo, .purple, .blue,
               .purple, Color(red: 0.25, green: 0.1, blue: 0.35), .indigo,
               .black, .indigo, .black]
            : [Color(red: 0.4, green: 0.5, blue: 0.92), .purple.opacity(0.7), .pink.opacity(0.6),
               .blue.opacity(0.5), Color(red: 0.75, green: 0.65, blue: 0.95), .purple.opacity(0.5),
               .pink.opacity(0.4), .indigo.opacity(0.5), .blue.opacity(0.4)]

        MeshGradient(
            width: 3,
            height: 3,
            points: [
                [0, 0], [0.5, 0], [1, 0],
                [0, 0.5], [0.55, 0.45], [1, 0.5],
                [0, 1], [0.5, 1], [1, 1],
            ],
            colors: colors
        )
        .ignoresSafeArea()
    }
}

// MARK: - Informazioni

private struct InfoSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var ads = AdsManager.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Label("Quando si può fare", systemImage: "calendar.badge.clock")
                        .font(.headline)
                    Text("L'isteroscopia può essere effettuata tra la fine del flusso mestruale e i 14 giorni successivi.")

                    Label("Solo di lunedì", systemImage: "calendar")
                        .font(.headline)
                    Text("Le sedute sono disponibili solo di lunedì. L'app mostra i prossimi \(CycleCalculator.cycleCount) cicli con tutti i lunedì utili.")

                    Label("Data consigliata", systemImage: "checkmark.seal.fill")
                        .font(.headline)
                    Text("Per ogni ciclo viene evidenziato il primo lunedì disponibile non ancora passato.")

                    Text("Le date sono una stima basata sulla durata media del ciclo. Conferma sempre l'appuntamento con il tuo medico.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)

                    if ads.isPrivacyOptionsRequired {
                        Button("Preferenze privacy annunci", systemImage: "hand.raised") {
                            ads.presentPrivacyOptions()
                        }
                        .padding(.top, 8)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
            .navigationTitle("Informazioni")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fine", systemImage: "checkmark", role: .confirm) { dismiss() }
                }
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(\.locale, Locale(identifier: "it_IT"))
}
