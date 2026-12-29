import XCTest
@testable import Tic

final class TicTests: XCTestCase {
    func testMenuBarBlocksAreUnique() {
        let blocks = MenuBarBlock.allCases.map(\.rawValue)
        XCTAssertEqual(Set(blocks).count, blocks.count)
    }

    func testSolarTermOnLixia2026() {
        XCTAssertEqual(SolarTermSupport.name(for: gregorianDate(2026, 5, 5)), "立夏")
    }

    func testSexagenaryDayFromLunarSwift() {
        // 日柱改由 LunarSwift 计算（原锚点 2026-05-29 = 癸卯）
        let meta = ChineseCalendarSupport.lunarDetailMeta(for: gregorianDate(2026, 5, 29))
        XCTAssertTrue(meta.contains("癸卯日"), "日柱应为癸卯，实际：\(meta)")
    }

    func testSolarTermsCanBeReadByYear() {
        for year in 2025...2027 {
            let terms = SolarTermSupport.terms(in: year)
            XCTAssertEqual(terms.count, 24)
            XCTAssertEqual(terms.first?.name, "小寒")
            XCTAssertEqual(terms.last?.name, "冬至")
        }
    }

    func testWeekOfYearUsesChineseLocale() {
        XCTAssertEqual(ChineseCalendarSupport.weekOfYear(for: gregorianDate(2026, 5, 27)), 21)
    }

    // MARK: - 农历节日（本地推算）

    private func gregorianDate(_ year: Int, _ month: Int, _ day: Int) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Shanghai") ?? .current
        return calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    func testLunarFestivalLanternFestival2026() {
        // 正月十五（元宵）= 2026-03-03，非法定假日，应由农历推算得到
        XCTAssertEqual(CalendarMonthBuilder.cellSubtitle(for: gregorianDate(2026, 3, 3)), "元宵节")
    }

    func testLunarNewYearEve2026() {
        // 除夕 = 2026-02-16（次日为正月初一），应优先于法定「春节」名显示
        XCTAssertEqual(CalendarMonthBuilder.cellSubtitle(for: gregorianDate(2026, 2, 16)), "除夕")
    }

    // MARK: - 法定节假日（HolidayStore 打包数据）

    func testBundledHolidayRestDay() {
        XCTAssertEqual(CalendarMonthBuilder.badge(for: gregorianDate(2026, 10, 1)), .rest)
    }

    func testBundledHolidayWorkDay() {
        XCTAssertEqual(CalendarMonthBuilder.badge(for: gregorianDate(2026, 2, 28)), .work)
    }

    func testNextRestDayCountdownFromWorkDay() {
        let result = CalendarMonthBuilder.nextRestDayCountdown(from: gregorianDate(2026, 6, 2))
        XCTAssertEqual(result?.name, "端午节")
        XCTAssertEqual(result?.days, 17)
        XCTAssertEqual(
            CalendarMonthBuilder.nextRestDayCountdownLabel(from: gregorianDate(2026, 6, 2)),
            "端午节 17天后"
        )
    }

    func testNextRestDayCountdownEve() {
        XCTAssertEqual(CalendarMonthBuilder.nextRestDayCountdown(from: gregorianDate(2026, 6, 18))?.days, 1)
    }

    func testNextRestDayCountdownSkipsCurrentRestPeriod() {
        let result = CalendarMonthBuilder.nextRestDayCountdown(from: gregorianDate(2026, 10, 3))
        XCTAssertEqual(result?.name, "元旦")
        XCTAssertEqual(result?.days, 90)
    }

    // MARK: - 边界与一致性

    func testLeapMonthPrefixInLunarLabel() {
        // 2023 闰二月初一 ≈ 公历 2023-03-22
        XCTAssertTrue(
            ChineseCalendarSupport.lunarMonthDayLabel(for: gregorianDate(2023, 3, 22)).hasPrefix("闰")
        )
    }

    func testSolarTermsInDistantYear() {
        XCTAssertEqual(SolarTermSupport.terms(in: 2030).count, 24)
    }

    func testLunarFestivalWorksInDistantYear() {
        // 2030 年正月初一由农历推算，不依赖调休 JSON
        XCTAssertEqual(CalendarMonthBuilder.cellSubtitle(for: gregorianDate(2030, 2, 3)), "春节")
    }

    func testMonthSlotsUseMondayAsFirstColumn() {
        // 2026-01-01 周四 → 周一首列前应空 3 格
        let slots = CalendarMonthBuilder.monthSlots(for: gregorianDate(2026, 1, 1))
        let firstDayIndex = slots.firstIndex { $0.dayNumber == 1 }
        XCTAssertEqual(firstDayIndex, 3)
    }

    func testNationalDaySubtitleOnlyOnFirstRestDay() {
        let oct1 = CalendarMonthBuilder.cellSubtitles(for: gregorianDate(2026, 10, 1))
        let oct2 = CalendarMonthBuilder.cellSubtitles(for: gregorianDate(2026, 10, 2))
        XCTAssertTrue(oct1.contains("国庆节"))
        XCTAssertFalse(oct2.contains("国庆节"))
    }

    func testCellSubtitleKinds() {
        func subtitle(_ y: Int, _ m: Int, _ d: Int) -> DaySubtitle? {
            let date = gregorianDate(y, m, d)
            return CalendarMonthBuilder.monthSlots(for: date)
                .first { $0.isInDisplayedMonth && Calendar.gregorianChineseLocale.isDate($0.date, inSameDayAs: date) }?
                .subtitles.first
        }
        XCTAssertEqual(subtitle(2026, 10, 1), DaySubtitle(text: "国庆节", kind: .festival))
        XCTAssertEqual(subtitle(2026, 10, 8), DaySubtitle(text: "寒露", kind: .solarTerm))
        XCTAssertEqual(subtitle(2026, 10, 18), DaySubtitle(text: "重阳节", kind: .festival))
        XCTAssertEqual(subtitle(2026, 10, 16), DaySubtitle(text: "初七", kind: .lunarDay))
        // 农历月首显示月名，闰月带「闰」
        XCTAssertEqual(subtitle(2026, 10, 10), DaySubtitle(text: "九月", kind: .lunarMonthStart))
        XCTAssertEqual(subtitle(2023, 3, 22), DaySubtitle(text: "闰二月", kind: .lunarMonthStart))
    }

    func testUpcomingEventKinds() {
        // 2027-02-01 之后：立春（节气）、除夕、春节（节日）
        let events = CalendarMonthBuilder.upcomingEvents(from: gregorianDate(2027, 2, 1), limit: 3)
        XCTAssertEqual(events.map(\.title), ["立春", "除夕", "春节"])
        XCTAssertEqual(events.map(\.kind), [.solarTerm, .festival, .festival])
    }

    func testUpcomingDateLabelShowsGregorianAndLunar() {
        // 公历节日、农历节日、节气统一为「公历 | 农历 | 星期」
        let events = CalendarMonthBuilder.upcomingEvents(from: gregorianDate(2026, 10, 16), limit: .max)
        func label(_ title: String) -> String? { events.first { $0.title == title }?.dateLabel }
        XCTAssertEqual(label("重阳节"), "10月18日 | 九月初九 | 周日")
        XCTAssertEqual(label("霜降"), "10月23日 | 九月十四 | 周五")
        XCTAssertEqual(label("平安夜"), "12月24日 | 冬月十六 | 周四")
        XCTAssertEqual(label("万圣节"), "10月31日 | 九月廿二 | 周六")
    }

    func testHolidayNameNotDuplicatedWithFestival() {
        // 放假数据的「中秋节」「端午节」「清明节」与农历节日 / 节气同日时只显示一次
        XCTAssertEqual(CalendarMonthBuilder.cellSubtitles(for: gregorianDate(2026, 9, 25)), ["中秋节"])
        XCTAssertEqual(CalendarMonthBuilder.cellSubtitles(for: gregorianDate(2026, 6, 19)), ["端午节"])
        XCTAssertEqual(CalendarMonthBuilder.cellSubtitles(for: gregorianDate(2025, 4, 4)), ["清明"])
        // 2025 国庆中秋合并放假，数据名为「国庆节、中秋节」
        XCTAssertEqual(CalendarMonthBuilder.cellSubtitles(for: gregorianDate(2025, 10, 1)), ["国庆节"])
    }

    func testFestivalTiers() {
        XCTAssertTrue(CalendarMonthBuilder.cellSubtitles(for: gregorianDate(2026, 10, 31)).contains("万圣节"))
        XCTAssertTrue(CalendarMonthBuilder.cellSubtitles(for: gregorianDate(2026, 3, 12)).contains("植树节"))
        XCTAssertTrue(CalendarMonthBuilder.cellSubtitles(for: gregorianDate(2026, 7, 1)).contains("建党节"))
        // 2026 农历三月初三 = 4 月 19 日；11 月第 4 个周四 = 11 月 26 日
        XCTAssertTrue(CalendarMonthBuilder.cellSubtitles(for: gregorianDate(2026, 4, 19)).contains("上巳节"))
        XCTAssertTrue(CalendarMonthBuilder.cellSubtitles(for: gregorianDate(2026, 11, 26)).contains("感恩节"))
        // 已移除的国际日
        XCTAssertFalse(CalendarMonthBuilder.cellSubtitles(for: gregorianDate(2026, 5, 8)).contains("微笑日"))

        // 关闭西方节日：月历与后续提醒都不再出现，官方节日不受影响
        XCTAssertFalse(CalendarMonthBuilder.cellSubtitles(
            for: gregorianDate(2026, 10, 31), options: .init(showWesternFestivals: false)
        ).contains("万圣节"))
        XCTAssertFalse(CalendarMonthBuilder.cellSubtitles(
            for: gregorianDate(2026, 11, 26), options: .init(showWesternFestivals: false)
        ).contains("感恩节"))
        let titles = CalendarMonthBuilder.upcomingEvents(
            from: gregorianDate(2026, 10, 26), limit: .max, options: .init(showSolarTerms: false, showWesternFestivals: false)
        ).map(\.title)
        XCTAssertFalse(titles.contains("万圣节"))
        XCTAssertFalse(titles.contains("圣诞节"))
        XCTAssertTrue(titles.contains("元旦"))
    }

    // MARK: - 版本比较（检查更新）

    // MARK: - 检查更新：API 限流降级

    private var repoPath: String { "\(TrustedDownloadPolicy.repoOwner)/\(TrustedDownloadPolicy.repoName)" }

    private func httpResponse(_ status: Int, headers: [String: String] = [:]) -> HTTPURLResponse {
        HTTPURLResponse(url: URL(string: "https://api.github.com/")!, statusCode: status, httpVersion: nil, headerFields: headers)!
    }

    func testUpdateRateLimitDetection() {
        XCTAssertTrue(UpdateService.isRateLimited(httpResponse(429)))
        XCTAssertTrue(UpdateService.isRateLimited(httpResponse(403, headers: ["X-RateLimit-Remaining": "0"])))
        XCTAssertTrue(UpdateService.isRateLimited(httpResponse(403)))
        XCTAssertFalse(UpdateService.isRateLimited(httpResponse(403, headers: ["X-RateLimit-Remaining": "42"])))
        XCTAssertFalse(UpdateService.isRateLimited(httpResponse(200)))
        let reset = UpdateService.rateLimitResetDate(httpResponse(403, headers: ["X-RateLimit-Reset": "1792056056"]))
        XCTAssertEqual(reset, Date(timeIntervalSince1970: 1792056056))
    }

    func testReleaseFromLatestPageURLBuildsTrustedDMG() throws {
        let service = UpdateService()
        let url = URL(string: "https://github.com/\(repoPath)/releases/tag/v1.3.5")!
        let release = try XCTUnwrap(service.releaseFromLatestPageURL(url))
        XCTAssertEqual(release.tagName, "v1.3.5")
        XCTAssertEqual(release.body, "")
        XCTAssertEqual(
            release.dmgDownloadURL?.absoluteString,
            "https://github.com/\(repoPath)/releases/download/v1.3.5/Tic-v1.3.5-macOS.dmg"
        )
        XCTAssertTrue(TrustedDownloadPolicy.isTrustedReleaseAssetURL(release.dmgDownloadURL!, expectedVersion: "1.3.5"))
    }

    func testReleaseFromLatestPageURLRejectsUnexpectedURLs() {
        let service = UpdateService()
        XCTAssertNil(service.releaseFromLatestPageURL(URL(string: "https://github.com/\(repoPath)/releases")!))
        XCTAssertNil(service.releaseFromLatestPageURL(URL(string: "https://github.com/someone/else/releases/tag/v9.9.9")!))
        XCTAssertNil(service.releaseFromLatestPageURL(URL(string: "https://evil.example.com/\(repoPath)/releases/tag/v1.3.5")!))
        XCTAssertNil(service.releaseFromLatestPageURL(URL(string: "https://github.com/\(repoPath)/releases/tag/nightly")!))
    }

    func testUpdateServiceComparesSemVer() {
        let service = UpdateService()
        XCTAssertTrue(service.isNewer(latest: "1.3.0", current: "1.2.6"))
        XCTAssertFalse(service.isNewer(latest: "1.2.6", current: "1.2.6"))
        XCTAssertFalse(service.isNewer(latest: "1.2.5", current: "1.2.6"))
        XCTAssertTrue(service.isNewer(latest: "1.2.10", current: "1.2.9"))
    }

    func testUpdateServiceStripsVersionPrefix() {
        let service = UpdateService()
        XCTAssertEqual(service.stripVersionPrefix("v1.2.4"), "1.2.4")
        XCTAssertEqual(service.stripVersionPrefix("1.2.4"), "1.2.4")
    }

    func testUpdateServiceParsesFullRelease() throws {
        let json = Data("""
        {"tag_name":"v1.3.0","name":"Tic 1.3.0","body":"修复若干问题",\
        "html_url":"https://github.com/NicCraver/tic/releases/tag/v1.3.0",\
        "published_at":"2026-06-10T08:00:00Z"}
        """.utf8)
        let release = try UpdateService().parseRelease(data: json)
        XCTAssertEqual(release.tagName, "v1.3.0")
        XCTAssertEqual(release.name, "Tic 1.3.0")
        XCTAssertEqual(release.body, "修复若干问题")
        XCTAssertEqual(release.htmlURL.absoluteString, "https://github.com/NicCraver/tic/releases/tag/v1.3.0")
        XCTAssertNotNil(release.publishedAt)
    }

    func testUpdateServiceParseFallsBackWhenOptionalFieldsMissing() throws {
        // 缺 name / body / published_at：name 回退 tag_name，body 为空串，publishedAt 为 nil
        let json = Data(#"{"tag_name":"v1.2.7","html_url":"https://github.com/NicCraver/tic/releases/tag/v1.2.7"}"#.utf8)
        let release = try UpdateService().parseRelease(data: json)
        XCTAssertEqual(release.name, "v1.2.7")
        XCTAssertEqual(release.body, "")
        XCTAssertNil(release.publishedAt)
    }

    func testUpdateServiceParseThrowsWhenTagMissing() {
        let json = Data(#"{"html_url":"https://github.com/NicCraver/tic/releases"}"#.utf8)
        XCTAssertThrowsError(try UpdateService().parseRelease(data: json)) { error in
            guard case UpdateError.parseError = error else {
                return XCTFail("期望 parseError，实际：\(error)")
            }
        }
    }

    func testUpdateServiceResponseSizeLimit() {
        let service = UpdateService()
        let small = Data(count: 1024)
        let huge = Data(count: 600 * 1024)
        XCTAssertTrue(service.isWithinLimit(contentLength: 1024, data: small))
        XCTAssertTrue(service.isWithinLimit(contentLength: nil, data: small))
        XCTAssertFalse(service.isWithinLimit(contentLength: nil, data: huge))          // 实际体积超限
        XCTAssertFalse(service.isWithinLimit(contentLength: 600 * 1024, data: small))  // 声明长度超限
    }

    // MARK: - 更新下载安全策略

    func testTrustedReleaseAssetURLAcceptsOfficialDMG() {
        let url = URL(string: "https://github.com/shguo/tic/releases/download/v1.2.4/Tic-v1.2.4-macOS.dmg")!
        XCTAssertTrue(TrustedDownloadPolicy.isTrustedReleaseAssetURL(url, expectedVersion: "1.2.4"))
    }

    func testTrustedReleaseAssetURLRejectsWrongVersion() {
        let url = URL(string: "https://github.com/shguo/tic/releases/download/v1.2.4/Tic-v9.9.9-macOS.dmg")!
        XCTAssertFalse(TrustedDownloadPolicy.isTrustedReleaseAssetURL(url, expectedVersion: "1.2.4"))
    }

    func testTrustedReleaseAssetURLRejectsForeignHost() {
        let url = URL(string: "https://evil.example.com/shguo/tic/releases/download/v1.2.4/Tic-v1.2.4-macOS.dmg")!
        XCTAssertFalse(TrustedDownloadPolicy.isTrustedReleaseAssetURL(url, expectedVersion: "1.2.4"))
    }

    func testTrustedReleaseAssetURLAcceptsGitHubCDNRedirect() {
        let url = URL(string: "https://release-assets.githubusercontent.com/github-production-release-asset/1252199363/abc?response-content-disposition=attachment%3B%20filename%3DTic-v1.2.5-macOS.dmg")!
        XCTAssertTrue(TrustedDownloadPolicy.isTrustedReleaseAssetURL(url, expectedVersion: "1.2.5"))
    }

    func testSafeDestinationURLRejectsPathTraversal() {
        let downloads = FileManager.default.temporaryDirectory
        XCTAssertNil(TrustedDownloadPolicy.safeDestinationURL(filename: "../Tic-v1.0.0-macOS.dmg", in: downloads))
        XCTAssertNil(TrustedDownloadPolicy.safeDestinationURL(filename: "foo/bar.dmg", in: downloads))
    }

    // MARK: - 菜单栏文案拼装（MenuBarDisplayComposer）

    func testMenuBarWideningDigitsReplacesNumbersOnly() {
        // 阿拉伯数字替换为占位最宽字形 8；汉字（月 / 日）与字母原样保留
        XCTAssertEqual(MenuBarDisplayComposer.wideningDigits(in: "12:30"), "88:88")
        XCTAssertEqual(MenuBarDisplayComposer.wideningDigits(in: "5月27日"), "8月88日")
        XCTAssertEqual(MenuBarDisplayComposer.wideningDigits(in: "AM"), "AM")
    }

    func testMenuBarShowsIconRequiresOrderAndEnabled() {
        XCTAssertTrue(MenuBarDisplayComposer.showsIcon(order: [.icon, .time], enabled: [.icon, .time]))
        XCTAssertFalse(MenuBarDisplayComposer.showsIcon(order: [.icon, .time], enabled: [.time]))
        XCTAssertFalse(MenuBarDisplayComposer.showsIcon(order: [.time], enabled: [.icon, .time]))
    }

    func testNormalizedBlockOrderAppendsMissingBlocksKeepingUserOrder() {
        // 旧版迁移只写入 date,time；图标等缺失块需补到末尾，否则勾选图标后状态栏不显示
        XCTAssertEqual(
            AppSettings.normalizedBlockOrder([.date, .time]),
            [.date, .time, .icon, .weekday, .weekNumber, .lunar]
        )
        XCTAssertEqual(AppSettings.normalizedBlockOrder([.time, .time, .date]).prefix(2), [.time, .date])
    }

    func testMenuBarTickAlignsToWallClock() {
        // 12:00:30.5 → 下一整分钟 12:01:00；下一整秒 12:00:31（各加 0.05s 余量）
        let base = Date(timeIntervalSinceReferenceDate: 60 * 60 * 24 * 1000 + 30.5)
        XCTAssertEqual(MenuBarDateLabel.delayUntilNextTick(interval: 60, now: base), 29.55, accuracy: 0.001)
        XCTAssertEqual(MenuBarDateLabel.delayUntilNextTick(interval: 1, now: base), 0.55, accuracy: 0.001)
        // 恰在整分钟时等满一个周期，不会立刻重复触发
        let onMinute = Date(timeIntervalSinceReferenceDate: 60 * 60 * 24 * 1000)
        XCTAssertEqual(MenuBarDateLabel.delayUntilNextTick(interval: 60, now: onMinute), 60.05, accuracy: 0.001)
    }

    func testMenuBarIconOnlyHasNoFallbackText() {
        let defaults = UserDefaults.standard
        let keys = [AppSettings.menuBarBlockOrderKey, AppSettings.menuBarEnabledBlocksKey]
        let saved = keys.map { defaults.object(forKey: $0) }
        defer { zip(keys, saved).forEach { defaults.set($1, forKey: $0) } }

        defaults.set("date,time", forKey: AppSettings.menuBarBlockOrderKey)
        defaults.set("icon", forKey: AppSettings.menuBarEnabledBlocksKey)
        let metrics = MenuBarLabelMetrics.current(date: middayDate(2026, 5, 27))
        XCTAssertTrue(metrics.showsIcon)
        XCTAssertEqual(metrics.displayText, "")
        XCTAssertEqual(metrics.textSlotWidth, 0)
        XCTAssertEqual(metrics.labelWidth, MenuBarDisplayComposer.menuBarIconWidth)
    }

    func testMenuBarFallsBackToAppNameWithoutIconOrText() {
        XCTAssertEqual(
            MenuBarDisplayComposer.sizingText(order: [.date], enabled: [], showSeconds: false, use24Hour: true),
            MenuBarDisplayComposer.fallbackText
        )
        XCTAssertEqual(
            MenuBarDisplayComposer.sizingText(order: [.icon], enabled: [.icon], showSeconds: false, use24Hour: true),
            ""
        )
    }

    func testMenuBarComposeJoinsEnabledBlocksInOrder() {
        let date = middayDate(2026, 5, 27)  // 周三
        XCTAssertEqual(
            MenuBarDisplayComposer.compose(
                date: date,
                order: [.date, .weekday, .time],
                enabled: [.date, .weekday],
                showSeconds: false,
                use24Hour: true
            ),
            "5月27日 周三"  // time 未启用，不出现
        )
        XCTAssertEqual(
            MenuBarDisplayComposer.compose(
                date: date,
                order: [.date, .time],
                enabled: [.date, .time],
                showSeconds: false,
                use24Hour: true
            ),
            "5月27日 12:00"
        )
    }

    func testMenuBarComposeExcludesIconBlock() {
        let date = middayDate(2026, 5, 27)
        XCTAssertEqual(
            MenuBarDisplayComposer.compose(
                date: date,
                order: [.icon, .date],
                enabled: [.icon, .date],
                showSeconds: false,
                use24Hour: true
            ),
            "5月27日"  // icon 不计入文本
        )
    }

    // MARK: - HolidayStore 覆盖年份

    func testHolidayStoreReportsBundledCoverage() {
        XCTAssertEqual(HolidayStore.shared.maxCoveredYear, 2027)
        XCTAssertFalse(HolidayStore.shared.isYearUncovered(2027))
        XCTAssertTrue(HolidayStore.shared.isYearUncovered(2028))
        XCTAssertTrue(HolidayStore.shared.isYearUncovered(2023))
    }

    // MARK: - 联网调休数据校验与替换

    private func holidayJSON(year: Int, days: [(String, String, Bool)]) -> Data {
        let items = days.map { "{\"name\":\"\($0.0)\",\"date\":\"\($0.1)\",\"isOffDay\":\($0.2)}" }
        return Data("{\"year\":\(year),\"days\":[\(items.joined(separator: ","))]}".utf8)
    }

    private func offDays(_ year: Int, count: Int) -> [(String, String, Bool)] {
        (1...count).map { ("国庆节", "\(year)-10-\($0 < 10 ? "0" : "")\($0)", true) }
    }

    func testHolidayValidationRejectsBadData() {
        XCTAssertNil(HolidayStore.validatedDays(Data("{}".utf8), year: 2028))
        XCTAssertNil(HolidayStore.validatedDays(holidayJSON(year: 2028, days: []), year: 2028), "空数据（上游未发布）")
        XCTAssertNil(HolidayStore.validatedDays(holidayJSON(year: 2028, days: offDays(2028, count: 8)), year: 2029), "年份不符")
        XCTAssertNil(HolidayStore.validatedDays(holidayJSON(year: 2028, days: offDays(2028, count: 3)), year: 2028), "放假天数过少")
        XCTAssertNil(
            HolidayStore.validatedDays(holidayJSON(year: 2028, days: offDays(2028, count: 7) + [("元旦", "2028-02-30", true)]), year: 2028),
            "非法日期"
        )
        XCTAssertNotNil(HolidayStore.validatedDays(holidayJSON(year: 2028, days: offDays(2028, count: 8)), year: 2028))
    }

    func testBundledHolidayFilesPassValidation() throws {
        for year in 2024...2027 {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "\(year)", withExtension: "json"))
            XCTAssertNotNil(HolidayStore.validatedDays(try Data(contentsOf: url), year: year), "\(year)")
        }
    }

    func testHolidayStoreInstallReplacesYearAndBumpsRevision() {
        let store = HolidayStore(loadCache: false)
        let revision = store.revision
        XCTAssertTrue(store.isYearUncovered(2028))
        let data = holidayJSON(year: 2028, days: offDays(2028, count: 7) + [("国庆节", "2028-10-08", false)])
        XCTAssertTrue(store.install(year: 2028, data: data))
        XCTAssertFalse(store.install(year: 2028, data: data), "内容相同不重复生效")
        XCTAssertEqual(store.revision, revision + 1)
        XCTAssertEqual(store.maxCoveredYear, 2028)
        XCTAssertEqual(store.annotation(forKey: "2028-10-01")?.badge, .rest)
        XCTAssertEqual(store.annotation(forKey: "2028-10-08")?.badge, .work)

        XCTAssertTrue(store.install(year: 2028, data: holidayJSON(year: 2028, days: offDays(2028, count: 8))))
        XCTAssertEqual(store.annotation(forKey: "2028-10-08")?.badge, .rest, "整年替换，旧补班日不再保留")
    }

    func testHolidayRemoteURLsPointAtReleaseRepo() {
        let urls = HolidayRemoteUpdater.urls(year: 2028).map(\.absoluteString)
        XCTAssertEqual(urls, [
            "https://raw.githubusercontent.com/shguo/tic/custom/Tic/Resources/holidays/2028.json",
            "https://cdn.jsdelivr.net/gh/shguo/tic@custom/Tic/Resources/holidays/2028.json",
        ])
    }

    // MARK: - 日历弹窗选中态重置（Issue #2）

    func testCalendarPopoverSelectionTodayUsesStartOfDay() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "zh_CN")
        let afternoon = calendar.date(from: DateComponents(year: 2026, month: 7, day: 10, hour: 15, minute: 30))!
        let selection = CalendarPopoverSelection.today(now: afternoon, localCalendar: calendar)
        let expected = calendar.startOfDay(for: afternoon)
        XCTAssertEqual(selection.selectedDate, expected)
        XCTAssertEqual(selection.displayedMonth, expected)
    }

    func testCalendarPopoverSelectionTodayDiffersFromPreviousSelection() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "zh_CN")
        let today = calendar.date(from: DateComponents(year: 2026, month: 7, day: 10, hour: 9))!
        let previous = calendar.date(from: DateComponents(year: 2026, month: 6, day: 1))!
        let reset = CalendarPopoverSelection.today(now: today, localCalendar: calendar)
        XCTAssertFalse(calendar.isDate(reset.selectedDate, inSameDayAs: previous))
        XCTAssertTrue(calendar.isDate(reset.selectedDate, inSameDayAs: today))
    }

    // MARK: - 弹窗钉住（会话拦截规则）

    @MainActor
    func testPinnedPopoverBlocksOutsideDismissalReasons() {
        for reason in ["global mouse down", "background tap", "client requested cancel", nil] {
            XCTAssertTrue(
                MenuBarPopoverPin.shouldBlockSessionCancel(
                    isPinned: true,
                    isPopoverVisible: true,
                    isEndingFromStatusItem: false,
                    reason: reason,
                    isUserCloseEvent: false
                ),
                "钉住且可见时应拦下 \(reason ?? "nil")"
            )
        }
    }

    @MainActor
    func testPinnedPopoverAllowsExplicitCloseAndUnpinnedDismissal() {
        // 取消钉住后立即放行
        XCTAssertFalse(MenuBarPopoverPin.shouldBlockSessionCancel(
            isPinned: false,
            isPopoverVisible: true,
            isEndingFromStatusItem: false,
            reason: "global mouse down",
            isUserCloseEvent: false
        ))
        // 弹窗不可见时不拦
        XCTAssertFalse(MenuBarPopoverPin.shouldBlockSessionCancel(
            isPinned: true,
            isPopoverVisible: false,
            isEndingFromStatusItem: false,
            reason: "global mouse down",
            isUserCloseEvent: false
        ))
        // 点击状态栏图标主动结束会话时放行
        XCTAssertFalse(MenuBarPopoverPin.shouldBlockSessionCancel(
            isPinned: true,
            isPopoverVisible: true,
            isEndingFromStatusItem: true,
            reason: "client requested cancel",
            isUserCloseEvent: false
        ))
        // 按 Esc 或点击状态栏窗口时放行
        XCTAssertFalse(MenuBarPopoverPin.shouldBlockSessionCancel(
            isPinned: true,
            isPopoverVisible: true,
            isEndingFromStatusItem: false,
            reason: "client requested cancel",
            isUserCloseEvent: true
        ))
        // dealloc 永不拦截
        XCTAssertFalse(MenuBarPopoverPin.shouldBlockSessionCancel(
            isPinned: true,
            isPopoverVisible: true,
            isEndingFromStatusItem: false,
            reason: "dealloc",
            isUserCloseEvent: false
        ))
    }

    /// 系统时区当地中午，避免 `DateFormatter`（默认系统时区）在 UTC CI 上跨日。
    private func middayDate(_ year: Int, _ month: Int, _ day: Int) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }
}
