import Foundation

/// 建、除、滿、平、定、執、破、危、成、收、開、閉
public enum TwelveGods: Int, CaseIterable, TraditionalChineseNaming, Sendable {
  case establish = 0  // 建
  case remove         // 除
  case fullness       // 滿
  case balance        // 平
  case stability      // 定
  case grasp          // 執
  case destruction    // 破
  case danger         // 危
  case completion     // 成
  case harvest        // 收
  case opening        // 開
  case closing        // 閉

  /// Pinyin representation of this god.
  public var pinYinWithoutAccent: String {
    switch self {
    case .establish:   return "jian"
    case .remove:      return "chu"
    case .fullness:    return "man"
    case .balance:     return "ping"
    case .stability:   return "ding"
    case .grasp:       return "zhi"
    case .destruction: return "po"
    case .danger:      return "wei"
    case .completion:  return "cheng"
    case .harvest:     return "shou"
    case .opening:     return "kai"
    case .closing:     return "bi"
    }
  }

  /// Traditional Chinese character for this god.
  public var chinese: String {
    switch self {
    case .establish:   return "建"
    case .remove:      return "除"
    case .fullness:    return "滿"
    case .balance:     return "平"
    case .stability:   return "定"
    case .grasp:       return "執"
    case .destruction: return "破"
    case .danger:      return "危"
    case .completion:  return "成"
    case .harvest:     return "收"
    case .opening:     return "開"
    case .closing:     return "閉"
    }
  }

  /// Traditional Chinese character for this god.
  public var traditionalChineseName: String { chinese }

  /// A folk good/bad grading of the officer, from the 擇日 rhyme
  /// 「建滿平收黑，除危定執黃，成開皆可用，閉破不相當」: 除危定執 → 黃道, 建滿平收 → 黑道,
  /// 成開 → 平日 (usable), 破閉 → 大凶.
  ///
  /// This is not the almanac's 黃道日/黑道日, which comes from the separate 黃道黑道十二神
  /// cycle (青龍, 明堂, 天刑, 朱雀, …) and can disagree with this grading on the same day.
  public var xiongjiL: String {
    switch self {
    case .establish:
      "黑道"
    case .remove:
      "黃道"
    case .fullness:
      "黑道"
    case .balance:
      "黑道"
    case .stability:
      "黃道"
    case .grasp:
      "黃道"
    case .destruction:
      "大凶"
    case .danger:
      "黃道"
    case .completion:
      "平日"
    case .harvest:
      "黑道"
    case .opening:
      "平日"
    case .closing:
      "大凶"
    }
  }

  public var meaning: String {
    switch self {
    case .establish:   return "象徵新的開始、創造和生長的力量。"
    case .remove:      return "象徵去除、清理與清掃的意義，適合除舊布新。"
    case .fullness:    return "象徵圓滿、完成與滿足，吉利之意。"
    case .balance:     return "象徵平和、穩定與調和，利於平安合和。"
    case .stability:   return "象徵安定、確立與決定，利於定契立約。"
    case .grasp:       return "象徵執著、約束與收攏，適合收拾、收斂。"
    case .destruction: return "象徵破除、毀壞與決裂，利於破土、拆卸。"
    case .danger:      return "象徵危險、試煉與挑戰，適合冒險行事。"
    case .completion:  return "象徵成就、成功與收穫，吉利之日。"
    case .harvest:     return "象徵收藏、收取與集中，利於搬移收納。"
    case .opening:     return "象徵開啟、開放與始動，適合開工開業。"
    case .closing:     return "象徵閉合、結束與封藏，利於安葬與結束儀式。"
    }
  }

  public var `do`: String {
    switch self {
    case .establish:   return "祈福、祈禱、求嗣、破土、安葬、修造、上樑、求財、置業、入學、考試、結婚、動土、簽約、交涉、出行"
    case .remove:      return "祭祀、祈福、嫁娶、出行、入伙、搬遷、出貨、動土、求醫、交易"
    case .fullness:    return "祈福、移徙、開市、交易、求財、立契、祭祀、出行、牧養"
    case .balance:     return "嫁娶、修造、破土、安葬、牧養、開市、安床、動土、求嗣"
    case .stability:   return "祭祀、祈福、嫁娶、造屋、裝修、修路、開市、入學、上任、入伙"
    case .grasp:       return "造屋、裝修、嫁娶、收納、立契、祭祀"
    case .destruction: return "破土、拆卸、求醫"
    case .danger:      return "祭祀、祈福、安床、拆卸、破土"
    case .completion:  return "結婚、開市、修造、動土、安床、安葬、搬遷、交易、求財、出行、立契"
    case .harvest:     return "祈福、求嗣、赴任、嫁娶、安床、修造、動土、求學、開市、交易、買賣、立契"
    case .opening:     return "祭祀、祈福、入學、上任、修造、動土、開市、安床、交易、出行"
    case .closing:     return "祭祀、祈福、築堤、造葬、填井、修屋"
    }
  }

  public var dontDo: String {
    switch self {
    case .establish:   return "動土、開倉、掘井、乘船、新險下水、新車下地、維修電器"
    case .remove:      return "結婚、赴任、遠行、簽約"
    case .fullness:    return "造葬、赴任、求醫、嫁娶"
    case .balance:     return "祈福、求嗣、赴任、嫁娶、開市、安葬"
    case .stability:   return "訴訟、出行、交涉"
    case .grasp:       return "開市、求財、出行、搬遷"
    case .destruction: return "娶嫁，簽約，交涉，出行，搬遷"
    case .danger:      return "登山、乘船、出行、嫁娶、造葬、征徙"
    case .completion:  return "訴訟"
    case .harvest:     return "放債、新險下水、新車下地、破土、安葬"
    case .opening:     return "放債、訴訟、安葬"
    case .closing:     return "開市、出行、求醫、手術、嫁娶"
    }
  }

}

public extension Date {
  /// Returns the "建除十二神" day officer for this date.
  ///
  /// Follows the traditional solar-month rule (《協紀辨方書》 卷四 建除十二神):
  /// within each solar month (月建), opened by a 節 (立春, 驚蟄, 清明, 立夏, 芒種, 小暑,
  /// 立秋, 白露, 寒露, 立冬, 大雪, 小寒), the day whose earthly branch equals the month
  /// branch is 建 and the officers follow in order. So the officer index is
  /// `(day branch − month branch) mod 12`, and the officer of the day before a 節 repeats
  /// on the day the 節 begins.
  ///
  /// The month branch is the ``Jieqi/monthBranch`` of the solar term in effect on this
  /// date's calendar day in `timeZone` (see ``Date/jieqi(in:)``), and the day branch is
  /// that day's ``Foundation/DateComponents/riZhi``.
  ///
  /// - Parameter timeZone: The time zone whose calendar day is used. Defaults
  ///   to the device's time zone; pass China Standard Time to match printed almanacs.
  func twelveGod(timeZone: TimeZone = .current) -> TwelveGods? {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = timeZone
    guard
      let monthBranch = jieqi(in: timeZone)?.monthBranch,
      let dayBranch = calendar.dateComponents([.year, .month, .day], from: self).riZhi
    else {
      return nil
    }
    return TwelveGods(rawValue: ((dayBranch.rawValue - monthBranch.rawValue) % 12 + 12) % 12)
  }
}
