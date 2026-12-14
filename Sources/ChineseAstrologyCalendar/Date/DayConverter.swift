import Foundation

// MARK: - DayConverter

/// Utility for locating specific lunar days within a range of dates.
///
/// `DayConverter` provides methods to search for occurrences of specific lunar days,
/// either by scanning upcoming months or years. This is useful for calculating
/// festival dates, moon phases, or recurring lunar events.
///
/// ## Leap months
///
/// Lookups search regular months only, so a day of a leap month (閏月) is never
/// returned. This follows the custom of keeping a festival in the regular month.
/// The start date may be inside a leap month: the regular month with the same
/// number is then over, and the search goes on from the month after it.
///
/// Example:
/// ```swift
/// let converter = DayConverter()
///
/// // Find next three months of new moons and full moons
/// let events = converter.find(days: [.day1, .day15], inNextMonths: 3)
/// for event in events {
///     print("\(event.day.name): \(event.date)")
/// }
/// ```
public final class DayConverter {

  // MARK: Lifecycle

  /// Creates a converter using the specified calendar.
  ///
  /// - Parameter calendar: The calendar system to use for date calculations.
  ///   Defaults to the Chinese calendar.
  public init(calendar: Calendar = .chineseCalendar) {
    self.calendar = calendar
  }

  // MARK: Public

  /// The calendar system used for date calculations.
  public let calendar: Calendar

  /// Finds upcoming occurrences of the given days in the next number of months.
  ///
  /// This method searches for all occurrences of the specified lunar days
  /// within the specified number of months from the start date.
  ///
  /// Example:
  /// ```swift
  /// let converter = DayConverter()
  /// // Find all 15th days (full moons) in the next 6 months
  /// let fullMoons = converter.find(days: [.day15], inNextMonths: 6)
  /// ```
  ///
  /// - Parameters:
  ///   - days: Array of lunar days to search for.
  ///   - inNextMonths: Number of regular months to search, starting with the month
  ///     of `date`. If `date` is in a leap month, they start with the month after it.
  ///   - date: Starting date for the search. Defaults to the current date.
  /// - Returns: Array of events matching the criteria, sorted chronologically.
  public func find(days: [Day], inNextMonths: Int, from date: Date = Date()) -> [EventModel] {
    let (components, isInLeapMonth) = regularMonthComponents(from: date)
    // In a leap month, the regular month with the same number is already over.
    let firstOffset = isInLeapMonth ? 1 : 0

    return Array(firstOffset..<firstOffset + inNextMonths).reduce(into: [EventModel]()) { result, month in

      for d in days {
        var copy = components

        guard let currentMonth = copy.month, let currentYear = copy.year else { continue }
        let newMonth = currentMonth + month
        let newYear: Float = (Float(newMonth) / 13.0).rounded(.towardZero)

        copy.month = newMonth <= 12 ? newMonth : newMonth - 12
        copy.year = currentYear + Int(newYear)
        copy.day = d.rawValue

        guard
          let targetDate = calendar.date(from: copy),
          isValid(component: copy, targetDate: targetDate, originDate: date)
        else {
          continue
        }

        result.append(EventModel(date: targetDate, name: d, dateComponents: copy))
      }
    }
  }

  /// Finds future occurrences of a specific day and month over several years.
  ///
  /// This method is useful for finding recurring annual events, such as
  /// festivals that occur on a specific lunar day and month each year.
  ///
  /// Example:
  /// ```swift
  /// let converter = DayConverter()
  /// // Find next 5 occurrences of the Mid-Autumn Festival (15th day of 8th month)
  /// let midAutumn = converter.find(day: .day15, month: .shen, inNextYears: 5)
  /// ```
  ///
  /// - Parameters:
  ///   - day: The lunar day to search for.
  ///   - month: The lunar month (as an Earthly Branch).
  ///   - inNextYears: Number of years to search ahead (inclusive of current year).
  ///   - date: Starting date for the search. Defaults to the current date.
  /// - Returns: Array of events matching the criteria, sorted chronologically.
  public func find(day: Day, month: Dizhi, inNextYears: Int, from date: Date = Date()) -> [EventModel] {
    let components = regularMonthComponents(from: date).components
    let monthConverted = (Dizhi.orderedMonthAlCases.firstIndex(of: month) ?? 0) + 1
    return Array(0...inNextYears).reduce(into: [EventModel]()) { result, year in

      var copy = components
      guard let currentYear = copy.year else { return }
      copy.month = monthConverted
      copy.year = currentYear + Int(year)
      copy.day = day.rawValue

      guard
        let targetDate = calendar.date(from: copy),
        isValid(component: copy, targetDate: targetDate, originDate: date)
      else {
        return
      }

      result.append(EventModel(date: targetDate, name: day, dateComponents: copy))
    }
  }

  /// Finds events for the provided days in a fixed month of the current year.
  ///
  /// This method searches for specific days within a single lunar month.
  ///
  /// Example:
  /// ```swift
  /// let converter = DayConverter()
  /// // Find the 1st and 15th days of the first lunar month
  /// let springFestival = converter.find(days: [.day1, .day15], month: .yin)
  /// ```
  ///
  /// - Parameters:
  ///   - days: Array of lunar days to search for.
  ///   - month: The lunar month (as an Earthly Branch).
  ///   - date: Starting date for the search. Defaults to the current date.
  /// - Returns: Array of events matching the criteria, sorted chronologically.
  public func find(days: [Day], month: Dizhi, from date: Date = Date()) -> [EventModel] {
    let components = regularMonthComponents(from: date).components
    let monthConverted = (Dizhi.orderedMonthAlCases.firstIndex(of: month) ?? 0) + 1

    return days.reduce(into: [EventModel]()) { result, day in

      var copy = components
      copy.month = monthConverted
      copy.day = day.rawValue

      guard
        let targetDate = calendar.date(from: copy),
        isValid(component: copy, targetDate: targetDate, originDate: date)
      else {
        return
      }

      result.append(EventModel(date: targetDate, name: day, dateComponents: copy))
    }
  }

  /// Returns the date of the next Chinese New Year (Spring Festival) on or after the given date.
  ///
  /// Chinese New Year falls on the first day of the first lunar month (初一 of 寅月).
  ///
  /// Example:
  /// ```swift
  /// let converter = DayConverter()
  /// if let cny = converter.nextChineseNewYear(from: Date()) {
  ///     print("Next Chinese New Year: \(cny)")
  /// }
  /// ```
  ///
  /// - Parameter date: The reference date. Defaults to the current date.
  /// - Returns: The Gregorian date of the next Chinese New Year, or `nil` if it cannot be determined.
  public func nextChineseNewYear(from date: Date = Date()) -> Date? {
    find(day: .day1, month: .yin, inNextYears: 1, from: date).first?.date
  }

  /// Returns whether the given date falls within the specified number of calendar months
  /// before the next Chinese New Year.
  ///
  /// This is useful for showing countdown UI, promotions, or cultural reminders
  /// leading up to the Spring Festival.
  ///
  /// Example:
  /// ```swift
  /// let converter = DayConverter()
  /// if converter.isWithinMonths(3, beforeChineseNewYearFrom: Date()) {
  ///     print("Chinese New Year is coming soon!")
  /// }
  /// ```
  ///
  /// - Parameters:
  ///   - months: The number of calendar months to look back from Chinese New Year.
  ///   - date: The date to check. Defaults to the current date.
  /// - Returns: `true` if `date` is within `months` calendar months before the next Chinese New Year.
  public func isWithinMonths(_ months: Int, beforeChineseNewYearFrom date: Date = Date()) -> Bool {
    guard let cny = nextChineseNewYear(from: date) else { return false }
    guard let windowStart = Calendar.current.date(byAdding: .month, value: -months, to: cny) else { return false }
    return date >= windowStart && date < cny
  }

  // MARK: Internal

  /// Validates that the constructed date matches the expected components.
  ///
  /// This ensures that the date created from components accurately represents
  /// the intended lunar date, and that it's not in the past.
  func isValid(component: DateComponents, targetDate: Date, originDate: Date) -> Bool {
    targetDate >= originDate && calendar
      .dateComponents([.era, .year, .month, .day], from: targetDate) == component
  }

  // MARK: Private

  /// The lunar era, year, month and day of `date`, with the leap flag cleared.
  ///
  /// The lookups change the month of these components. A leap flag left on would
  /// ask for a leap month that does not exist, and `isValid` would reject the result.
  private func regularMonthComponents(from date: Date) -> (components: DateComponents, isInLeapMonth: Bool) {
    var components = calendar.dateComponents([.era, .year, .month, .day], from: date)
    let isInLeapMonth = components.isLeapMonth == true
    if isInLeapMonth {
      components.isLeapMonth = false
    }
    return (components, isInLeapMonth)
  }

}
