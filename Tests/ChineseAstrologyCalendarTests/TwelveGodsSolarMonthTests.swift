import Foundation
import Testing
@testable import ChineseAstrologyCalendar

/// 建除十二神 follow the solar month (月建): in each month opened by a 節, the day whose branch
/// equals the month branch is 建 (《協紀辨方書》 卷四), so the officer repeats on the day a 節 begins.
///
/// Expected values are the 十二值神 printed by the 万年历 at wannianrili.bmcx.com
/// (`https://wannianrili.bmcx.com/YYYY-MM-DD__wannianrili/`, Beijing time, checked 2026-12-13).
@Suite struct TwelveGodsSolarMonthTests {

  private static func calendar(_ timeZone: TimeZone) -> Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = timeZone
    return calendar
  }

  private static func noon(_ year: Int, _ month: Int, _ day: Int, in timeZone: TimeZone = .chinaStandardTime) -> Date {
    calendar(timeZone).date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
  }

  // MARK: - Reference almanac

  @Test(arguments: [
    // 小寒 2027-01-05 22:09: 冬至 (子 month) 癸未 → 危, 小寒 (丑 month) 甲申 → 危 again.
    (2027, 1, 4, TwelveGods.danger),
    (2027, 1, 5, .danger),
    // 己丑 in the 丑 month, before the lunar new year (2027-02-06).
    (2027, 1, 10, .establish),
    // 立春 2027-02-04 09:46: 大寒 癸丑 → 建, 立春 甲寅 → 建 again.
    (2027, 2, 3, .establish),
    (2027, 2, 4, .establish),
    // 正月初一 丙辰 in the 寅 month.
    (2027, 2, 6, .fullness),
    // 立春 2026-02-04 04:01: 大寒 戊申 → 危, 立春 己酉 → 危 again.
    (2026, 2, 3, .danger),
    (2026, 2, 4, .danger),
    // 夏至 甲子 in the 午 month.
    (2025, 6, 24, .destruction),
  ])
  func matchesPrintedAlmanac(year: Int, month: Int, day: Int, god: TwelveGods) {
    let date = Self.noon(year, month, day)
    #expect(date.twelveGod(timeZone: .chinaStandardTime) == god, "\(year)-\(month)-\(day) should be \(god.chinese)")
  }

  @Test func almanacDayUsesSolarMonth() {
    let almanac = ChineseAlmanac(timeZone: .chinaStandardTime, language: .zhHant)
    #expect(almanac.day(for: Self.noon(2027, 1, 10)).twelveGod == .establish)
    #expect(almanac.day(for: Self.noon(2027, 1, 10)).text.twelveGod == "建")
    #expect(almanac.day(for: Self.noon(2027, 1, 5)).twelveGod == .danger)
  }

  // MARK: - Time zone

  /// 立春 2026 begins 2026-02-04 ~04:00 in Beijing, which is still 2026-02-03 in UTC, so the
  /// repeated officer falls a day earlier when days are reckoned in UTC.
  @Test func nodeDayFollowsTimeZone() {
    let utc = TimeZone(identifier: "UTC")!
    // UTC: 2026-02-02 丁未 (丑 month) → 破, 2026-02-03 戊申 (寅 month, 立春) → 破.
    #expect(Self.noon(2026, 2, 2, in: utc).twelveGod(timeZone: utc) == .destruction)
    #expect(Self.noon(2026, 2, 3, in: utc).twelveGod(timeZone: utc) == .destruction)
    #expect(Self.noon(2026, 2, 4, in: utc).twelveGod(timeZone: utc) == .danger)
    // Beijing: 2026-02-03 still 丑 month.
    #expect(Self.noon(2026, 2, 3).twelveGod(timeZone: .chinaStandardTime) == .danger)
  }

  // MARK: - Full-year properties

  /// For every Beijing day of 2025–2027 the officer is (day branch − month branch) mod 12, with the
  /// month taken independently from the exact 節 transit instants (``JieqiTransit``).
  @Test(arguments: [2025, 2026, 2027])
  func formulaHoldsAllYear(year: Int) throws {
    let tz = TimeZone.chinaStandardTime
    let cal = Self.calendar(tz)
    let opener: [(day: Date, branch: Dizhi)] = ((year - 1)...year)
      .flatMap { JieqiTransit.transits(inYear: $0, timeZone: tz) }
      .filter { $0.jieqi.isMonthOpener }
      .map { ($0.day(in: tz), $0.jieqi.monthBranch) }
      .sorted { $0.day < $1.day }

    var day = Self.noon(year, 1, 1)
    var repeats = 0
    var previous: TwelveGods?
    while cal.component(.year, from: day) == year {
      let start = cal.startOfDay(for: day)
      let month = try #require(opener.last { $0.day <= start }).branch
      let dayBranch = try #require(cal.dateComponents([.year, .month, .day], from: day).riZhi)
      let god = try #require(day.twelveGod(timeZone: tz))
      #expect(god.rawValue == ((dayBranch.rawValue - month.rawValue) % 12 + 12) % 12, "\(day)")
      if god == .establish { #expect(dayBranch == month) }

      // Officers advance one per day, except they repeat on the first day of a 節.
      if let previous {
        let isNodeDay = opener.contains { cal.isDate($0.day, inSameDayAs: start) }
        let expected = isNodeDay ? previous : TwelveGods(rawValue: (previous.rawValue + 1) % 12)
        #expect(god == expected, "\(day)")
        if isNodeDay { repeats += 1 }
      }
      previous = god
      day = cal.date(byAdding: .day, value: 1, to: day)!
    }
    #expect(repeats == 12)
  }
}
