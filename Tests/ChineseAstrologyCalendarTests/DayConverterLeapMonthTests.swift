import Foundation
import Testing

import ChineseAstrologyCalendar

/// Lookups that start inside a lunar leap month, or that cross one.
///
/// 2025 has a leap 6th month (25 July – 22 August) and 2028 a leap 5th month
/// (23 June – 21 July).
@Suite struct DayConverterLeapMonthTests {

  let converter = DayConverter(calendar: .chineseCalendarGTM8)

  private var gregorian: Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = Calendar.chineseCalendarGTM8.timeZone
    return calendar
  }

  private func date(_ year: Int, _ month: Int, _ day: Int) throws -> Date {
    try #require(gregorian.date(from: DateComponents(year: year, month: month, day: day, hour: 12)))
  }

  private func days(_ dates: [Date]) -> [String] {
    dates.map {
      let c = gregorian.dateComponents([.year, .month, .day], from: $0)
      return String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
    }
  }

  @Test func originsAreInLeapMonths() throws {
    let calendar = Calendar.chineseCalendarGTM8
    #expect(try calendar.dateComponents([.month], from: date(2025, 8, 1)).isLeapMonth == true)
    #expect(try calendar.dateComponents([.month], from: date(2028, 7, 1)).isLeapMonth == true)
  }

  // MARK: find(days:inNextMonths:from:)

  @Test func monthlyDaysFromLeapMonthStartAtNextRegularMonth() throws {
    let events = try converter.find(days: [.day1, .day15], inNextMonths: 3, from: date(2025, 8, 1))

    #expect(days(events.map(\.date)) == ["2025-08-23", "2025-09-06", "2025-09-22", "2025-10-06", "2025-10-21", "2025-11-04"])
    #expect(events.allSatisfy { $0.dateComponents.isLeapMonth != true })
  }

  @Test func oneMonthFromLeapMonthIsTheNextRegularMonth() throws {
    let events = try converter.find(days: [.day1], inNextMonths: 1, from: date(2028, 7, 1))

    #expect(days(events.map(\.date)) == ["2028-07-22"])
  }

  @Test func twelveMonthsFromLeapMonth() throws {
    let events = try converter.find(days: [.day1], inNextMonths: 12, from: date(2028, 7, 1))

    #expect(events.count == 12)
    #expect(days(events.map(\.date)).first == "2028-07-22")
  }

  /// Leap months are skipped, also when the lookup starts before one.
  @Test func monthlyDaysSkipLeapMonth() throws {
    let events = try converter.find(days: [.day1], inNextMonths: 3, from: date(2025, 7, 1))

    // 2025-07-25, the first day of the leap 6th month, is not listed.
    #expect(days(events.map(\.date)) == ["2025-08-23", "2025-09-22"])
  }

  // MARK: find(days:month:from:)

  @Test func daysInMonthAfterLeapMonth() throws {
    let events = try converter.find(days: [.day1, .day15], month: .shen, from: date(2025, 8, 1))

    #expect(days(events.map(\.date)) == ["2025-08-23", "2025-09-06"])
  }

  /// The regular month with the leap month's number is already over.
  @Test func daysInMonthSharingLeapMonthNumberAreOver() throws {
    let events = try converter.find(days: [.day15, .day30], month: .wei, from: date(2025, 8, 1))

    #expect(events.isEmpty)
  }

  // MARK: find(day:month:inNextYears:from:)

  @Test func yearlyDayFromLeapMonth() throws {
    let events = try converter.find(day: .day15, month: .you, inNextYears: 1, from: date(2025, 8, 1))

    #expect(days(events.map(\.date)) == ["2025-10-06", "2026-09-25"])
  }

  @Test func yearlyDayInLeapMonthNumberFromLeapMonth() throws {
    let events = try converter.find(day: .day15, month: .wei, inNextYears: 1, from: date(2025, 8, 1))

    #expect(days(events.map(\.date)) == ["2026-07-28"])
  }

  // MARK: nextChineseNewYear(from:)

  @Test func nextChineseNewYearFromLeapMonth() throws {
    let after2025 = try #require(try converter.nextChineseNewYear(from: date(2025, 8, 1)))
    let after2028 = try #require(try converter.nextChineseNewYear(from: date(2028, 7, 1)))

    #expect(days([after2025]) == ["2026-02-17"])
    #expect(days([after2028]) == ["2029-02-13"])
  }
}
