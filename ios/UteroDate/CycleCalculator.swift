import Foundation

/// Un ciclo mestruale previsto, con la finestra utile per l'isteroscopia.
struct CycleWindow: Identifiable, Equatable, Sendable {
    /// Numero progressivo del ciclo (1 = ciclo dell'ultima mestruazione).
    let number: Int
    /// Primo giorno di mestruazione.
    let start: Date
    /// Ultimo giorno di flusso (il giorno di inizio conta come giorno 1).
    let endOfPeriod: Date
    /// Primo giorno utile per l'isteroscopia (giorno dopo la fine del flusso).
    let windowStart: Date
    /// Ultimo giorno utile per l'isteroscopia (14 giorni dopo la fine del flusso).
    let windowEnd: Date
    /// Lunedì disponibili all'interno della finestra.
    let mondays: [Date]

    var id: Int { number }
}

/// Logica di calcolo, equivalente a `script.js` della web app.
enum CycleCalculator {
    static let cycleLengthRange = 21...35
    static let periodLengthRange = 2...10
    static let defaultCycleLength = 28
    static let defaultPeriodLength = 5
    /// Giorni dopo la fine del flusso entro cui si può effettuare l'isteroscopia.
    static let windowLength = 14
    static let cycleCount = 5

    static let defaultCalendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar
    }()

    static func cycles(
        lastPeriod: Date,
        cycleLength: Int,
        periodLength: Int,
        count: Int = cycleCount,
        calendar: Calendar = defaultCalendar
    ) -> [CycleWindow] {
        let cycleLength = cycleLength.clamped(to: cycleLengthRange)
        let periodLength = periodLength.clamped(to: periodLengthRange)
        let firstDay = calendar.startOfDay(for: lastPeriod)

        return (0..<count).map { index in
            let start = calendar.adding(days: cycleLength * index, to: firstDay)
            let endOfPeriod = calendar.adding(days: periodLength - 1, to: start)
            let windowStart = calendar.adding(days: 1, to: endOfPeriod)
            let windowEnd = calendar.adding(days: windowLength, to: endOfPeriod)

            return CycleWindow(
                number: index + 1,
                start: start,
                endOfPeriod: endOfPeriod,
                windowStart: windowStart,
                windowEnd: windowEnd,
                mondays: mondays(from: windowStart, through: windowEnd, calendar: calendar)
            )
        }
    }

    /// Tutti i lunedì compresi tra due date (estremi inclusi).
    static func mondays(from start: Date, through end: Date, calendar: Calendar = defaultCalendar) -> [Date] {
        var result: [Date] = []
        var day = calendar.startOfDay(for: start)
        let last = calendar.startOfDay(for: end)
        while day <= last {
            if calendar.component(.weekday, from: day) == 2 { // 1 = domenica, 2 = lunedì
                result.append(day)
            }
            day = calendar.adding(days: 1, to: day)
        }
        return result
    }

    /// Giorno del ciclo (il giorno di inizio mestruazione è il giorno 1).
    static func dayOfCycle(_ date: Date, in cycle: CycleWindow, calendar: Calendar = defaultCalendar) -> Int {
        calendar.days(from: cycle.start, to: date) + 1
    }

    /// Giorni trascorsi dalla fine del flusso.
    static func daysAfterPeriod(_ date: Date, in cycle: CycleWindow, calendar: Calendar = defaultCalendar) -> Int {
        calendar.days(from: cycle.endOfPeriod, to: date)
    }
}

extension Calendar {
    fileprivate func adding(days: Int, to date: Date) -> Date {
        self.date(byAdding: .day, value: days, to: date)!
    }

    fileprivate func days(from start: Date, to end: Date) -> Int {
        dateComponents([.day], from: startOfDay(for: start), to: startOfDay(for: end)).day ?? 0
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
