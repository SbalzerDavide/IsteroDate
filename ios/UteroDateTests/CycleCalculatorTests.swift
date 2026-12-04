import Foundation
import Testing
@testable import UteroDate

struct CycleCalculatorTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Rome")!
        return calendar
    }()

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    @Test func endOfPeriodCountsStartDayAsDayOne() {
        // 1 dicembre 2026 (martedì), flusso di 5 giorni → fine il 5 dicembre.
        let cycle = CycleCalculator.cycles(lastPeriod: date(2026, 12, 1), cycleLength: 28, periodLength: 5, calendar: calendar)[0]
        #expect(cycle.start == date(2026, 12, 1))
        #expect(cycle.endOfPeriod == date(2026, 12, 5))
        #expect(cycle.windowStart == date(2026, 12, 6))
        #expect(cycle.windowEnd == date(2026, 12, 19))
    }

    @Test func findsMondaysInsideWindow() {
        let cycle = CycleCalculator.cycles(lastPeriod: date(2026, 12, 1), cycleLength: 28, periodLength: 5, calendar: calendar)[0]
        #expect(cycle.mondays == [date(2026, 12, 7), date(2026, 12, 14)])
        #expect(CycleCalculator.dayOfCycle(date(2026, 12, 7), in: cycle, calendar: calendar) == 7)
        #expect(CycleCalculator.daysAfterPeriod(date(2026, 12, 7), in: cycle, calendar: calendar) == 2)
    }

    @Test func windowBoundariesAreInclusive() {
        // Fine flusso domenica 6 dicembre → finestra lun 7 – dom 20: i lunedì 7 e 14 sono inclusi.
        let cycle = CycleCalculator.cycles(lastPeriod: date(2026, 12, 2), cycleLength: 28, periodLength: 5, calendar: calendar)[0]
        #expect(cycle.windowStart == date(2026, 12, 7))
        #expect(cycle.mondays.first == date(2026, 12, 7))
        // Fine flusso lunedì 7 dicembre → finestra mar 8 – lun 21: il 21 è incluso, il 7 no.
        let other = CycleCalculator.cycles(lastPeriod: date(2026, 12, 3), cycleLength: 28, periodLength: 5, calendar: calendar)[0]
        #expect(other.mondays == [date(2026, 12, 14), date(2026, 12, 21)])
    }

    @Test func producesFiveCyclesSpacedByCycleLength() {
        let cycles = CycleCalculator.cycles(lastPeriod: date(2026, 12, 1), cycleLength: 30, periodLength: 4, calendar: calendar)
        #expect(cycles.count == 5)
        #expect(cycles.map(\.number) == [1, 2, 3, 4, 5])
        #expect(cycles[1].start == date(2026, 12, 31))
        #expect(cycles[4].start == date(2027, 3, 31))
    }

    @Test func handlesDaylightSavingTransition() {
        // Il passaggio all'ora legale (29 marzo 2026) non deve spostare le date.
        let cycle = CycleCalculator.cycles(lastPeriod: date(2026, 3, 25), cycleLength: 28, periodLength: 5, calendar: calendar)[0]
        #expect(cycle.endOfPeriod == date(2026, 3, 29))
        #expect(cycle.mondays == [date(2026, 3, 30), date(2026, 4, 6)])
    }

    @Test(arguments: 1...28)
    func everyWindowHasTwoMondays(startDay: Int) {
        // Una finestra di 14 giorni consecutivi contiene sempre esattamente due lunedì.
        let cycles = CycleCalculator.cycles(lastPeriod: date(2026, 2, startDay), cycleLength: 28, periodLength: 5, calendar: calendar)
        #expect(cycles.allSatisfy { $0.mondays.count == 2 })
    }

    @Test func clampsOutOfRangeInputs() {
        let cycles = CycleCalculator.cycles(lastPeriod: date(2026, 12, 1), cycleLength: 100, periodLength: 0, calendar: calendar)
        #expect(cycles[1].start == date(2027, 1, 5)) // 35 giorni
        #expect(cycles[0].endOfPeriod == date(2026, 12, 2)) // 2 giorni
    }
}
