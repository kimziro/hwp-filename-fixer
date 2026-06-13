import AppKit
import Foundation
import ServiceManagement
import SwiftUI

private let targetExtensions: Set<String> = ["hwp", "hwpx"]

private let choseongIndex: [String: Int] = [
    "ㄱ": 0, "ㄲ": 1, "ㄴ": 2, "ㄷ": 3, "ㄸ": 4, "ㄹ": 5, "ㅁ": 6,
    "ㅂ": 7, "ㅃ": 8, "ㅅ": 9, "ㅆ": 10, "ㅇ": 11, "ㅈ": 12, "ㅉ": 13,
    "ㅊ": 14, "ㅋ": 15, "ㅌ": 16, "ㅍ": 17, "ㅎ": 18
]
private let choseongByIndex = [
    "ㄱ", "ㄲ", "ㄴ", "ㄷ", "ㄸ", "ㄹ", "ㅁ", "ㅂ", "ㅃ", "ㅅ",
    "ㅆ", "ㅇ", "ㅈ", "ㅉ", "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ"
]

private let jungseongIndex: [String: Int] = [
    "ㅏ": 0, "ㅐ": 1, "ㅑ": 2, "ㅒ": 3, "ㅓ": 4, "ㅔ": 5, "ㅕ": 6,
    "ㅖ": 7, "ㅗ": 8, "ㅘ": 9, "ㅙ": 10, "ㅚ": 11, "ㅛ": 12,
    "ㅜ": 13, "ㅝ": 14, "ㅞ": 15, "ㅟ": 16, "ㅠ": 17, "ㅡ": 18,
    "ㅢ": 19, "ㅣ": 20
]
private let jungseongByIndex = [
    "ㅏ", "ㅐ", "ㅑ", "ㅒ", "ㅓ", "ㅔ", "ㅕ", "ㅖ", "ㅗ", "ㅘ",
    "ㅙ", "ㅚ", "ㅛ", "ㅜ", "ㅝ", "ㅞ", "ㅟ", "ㅠ", "ㅡ", "ㅢ", "ㅣ"
]

private let jongseongIndex: [String: Int] = [
    "": 0, "ㄱ": 1, "ㄲ": 2, "ㄳ": 3, "ㄴ": 4, "ㄵ": 5, "ㄶ": 6,
    "ㄷ": 7, "ㄹ": 8, "ㄺ": 9, "ㄻ": 10, "ㄼ": 11, "ㄽ": 12,
    "ㄾ": 13, "ㄿ": 14, "ㅀ": 15, "ㅁ": 16, "ㅂ": 17, "ㅄ": 18,
    "ㅅ": 19, "ㅆ": 20, "ㅇ": 21, "ㅈ": 22, "ㅊ": 23, "ㅋ": 24,
    "ㅌ": 25, "ㅍ": 26, "ㅎ": 27
]
private let jongseongByIndex = [
    "", "ㄱ", "ㄲ", "ㄳ", "ㄴ", "ㄵ", "ㄶ", "ㄷ", "ㄹ", "ㄺ",
    "ㄻ", "ㄼ", "ㄽ", "ㄾ", "ㄿ", "ㅀ", "ㅁ", "ㅂ", "ㅄ", "ㅅ",
    "ㅆ", "ㅇ", "ㅈ", "ㅊ", "ㅋ", "ㅌ", "ㅍ", "ㅎ"
]

private let doubleJongseong: [String: String] = [
    "ㄱㅅ": "ㄳ", "ㄴㅈ": "ㄵ", "ㄴㅎ": "ㄶ", "ㄹㄱ": "ㄺ", "ㄹㅁ": "ㄻ",
    "ㄹㅂ": "ㄼ", "ㄹㅅ": "ㄽ", "ㄹㅌ": "ㄾ", "ㄹㅍ": "ㄿ", "ㄹㅎ": "ㅀ",
    "ㅂㅅ": "ㅄ"
]

private let compoundVowels: [String: String] = [
    "ㅗㅏ": "ㅘ", "ㅗㅐ": "ㅙ", "ㅗㅣ": "ㅚ", "ㅜㅓ": "ㅝ", "ㅜㅔ": "ㅞ",
    "ㅜㅣ": "ㅟ", "ㅡㅣ": "ㅢ"
]

struct FixEvent: Identifiable, Sendable, Codable {
    let id: UUID
    let date: Date
    let originalPath: String
    let currentPath: String
    let originalName: String
    let fixedName: String
    let result: String
    let detail: String
    var canUndo: Bool

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        originalPath: String,
        currentPath: String,
        originalName: String,
        fixedName: String,
        result: String,
        detail: String,
        canUndo: Bool
    ) {
        self.id = id
        self.date = date
        self.originalPath = originalPath
        self.currentPath = currentPath
        self.originalName = originalName
        self.fixedName = fixedName
        self.result = result
        self.detail = detail
        self.canUndo = canUndo
    }
}

struct RenamePlan: Identifiable, Sendable {
    let id = UUID()
    let source: URL
    let target: URL
    let oldName: String
    let newName: String
}

struct PendingRename: Identifiable, Sendable {
    let id = UUID()
    let sourcePath: String
    let targetPath: String
    let oldName: String
    let newName: String
    let detectedAt: Date

    var plan: RenamePlan {
        RenamePlan(
            source: URL(fileURLWithPath: sourcePath),
            target: URL(fileURLWithPath: targetPath),
            oldName: oldName,
            newName: newName
        )
    }
}

struct WatchedFolder: Identifiable, Sendable, Codable, Equatable {
    let id: UUID
    var path: String
    var bookmarkData: Data
    var isEnabled: Bool

    init(id: UUID = UUID(), path: String, bookmarkData: Data, isEnabled: Bool = true) {
        self.id = id
        self.path = path
        self.bookmarkData = bookmarkData
        self.isEnabled = isEnabled
    }

    var url: URL {
        URL(fileURLWithPath: path)
    }

    var displayName: String {
        let name = url.lastPathComponent
        return name.isEmpty ? path : name
    }
}

enum WindowCloseBehavior: String, CaseIterable, Identifiable {
    case hideToMenuBar
    case askBeforeQuit
    case quitApp

    var id: String { rawValue }

    var title: String {
        switch self {
        case .hideToMenuBar:
            return "창만 닫고 백그라운드 유지"
        case .askBeforeQuit:
            return "종료 여부 확인"
        case .quitApp:
            return "앱 완전 종료"
        }
    }
}

enum FilenameNormalizer {
    static func normalize(_ name: String) -> String {
        let nfcName = (name as NSString).precomposedStringWithCanonicalMapping
        let decomposed = decomposeHangulSyllables(nfcName)
        let composed = composeCompatibilityJamo(decomposed)
        return (composed as NSString).precomposedStringWithCanonicalMapping
    }

    private static func decomposeHangulSyllables(_ text: String) -> [String] {
        var result: [String] = []

        for scalar in text.unicodeScalars {
            let value = Int(scalar.value)

            if value >= 0xAC00, value <= 0xD7A3 {
                let offset = value - 0xAC00
                let initialIndex = offset / 588
                let vowelIndex = (offset % 588) / 28
                let finalIndex = offset % 28

                result.append(choseongByIndex[initialIndex])
                result.append(jungseongByIndex[vowelIndex])

                if finalIndex > 0 {
                    result.append(jongseongByIndex[finalIndex])
                }
            } else {
                result.append(String(scalar))
            }
        }

        return result
    }

    private static func composeCompatibilityJamo(_ chars: [String]) -> String {
        var result: [String] = []
        var index = 0

        while index < chars.count {
            let current = chars[index]
            let next = index + 1 < chars.count ? chars[index + 1] : ""

            if choseongIndex[current] != nil, jungseongIndex[next] != nil {
                let initial = current
                let vowelRead = readVowel(chars, at: index + 1)
                var final = ""
                index += 1 + vowelRead.length

                if index < chars.count, jongseongIndex[chars[index]] != nil {
                    let firstFinal = chars[index]
                    let following = index + 1 < chars.count ? chars[index + 1] : ""

                    if jungseongIndex[following] == nil {
                        let secondFinal = index + 1 < chars.count ? chars[index + 1] : ""
                        let doubleFinal = doubleJongseong[firstFinal + secondFinal]
                        let afterDouble = index + 2 < chars.count ? chars[index + 2] : ""

                        if let doubleFinal, jungseongIndex[afterDouble] == nil {
                            final = doubleFinal
                            index += 2
                        } else {
                            final = firstFinal
                            index += 1
                        }
                    }
                }

                result.append(composeSyllable(initial: initial, vowel: vowelRead.vowel, final: final))
                continue
            }

            result.append(current)
            index += 1
        }

        return result.joined()
    }

    private static func readVowel(_ chars: [String], at index: Int) -> (vowel: String, length: Int) {
        let first = chars[index]
        let second = index + 1 < chars.count ? chars[index + 1] : ""

        if let compound = compoundVowels[first + second] {
            return (compound, 2)
        }

        return (first, 1)
    }

    private static func composeSyllable(initial: String, vowel: String, final: String) -> String {
        guard
            let initialIndex = choseongIndex[initial],
            let vowelIndex = jungseongIndex[vowel],
            let finalIndex = jongseongIndex[final],
            let scalar = UnicodeScalar(0xAC00 + ((initialIndex * 21 + vowelIndex) * 28 + finalIndex))
        else {
            return initial + vowel + final
        }

        return String(Character(scalar))
    }
}

@MainActor
final class FilenameFixerModel: ObservableObject {
    static let shared = FilenameFixerModel()

    @Published var watchedFolders: [WatchedFolder] = []
    @Published var includeSubfolders = false
    @Published var autoFixEnabled = false
    @Published var launchAtLoginEnabled = false
    @Published var closeBehavior: WindowCloseBehavior = .hideToMenuBar
    @Published var isMonitoring = false
    @Published var statusText = "폴더를 선택하세요."
    @Published var lastScanText = "-"
    @Published var events: [FixEvent] = []
    @Published var pendingItems: [PendingRename] = []
    @Published var alertText: String?
    @Published var showOnboarding = false
    @Published private(set) var isScanning = false

    private let bookmarkKey = "SelectedFolderBookmark"
    private let watchedFoldersKey = "WatchedFolders"
    private let includeSubfoldersKey = "IncludeSubfolders"
    private let autoFixEnabledKey = "AutoFixEnabled"
    private let closeBehaviorKey = "WindowCloseBehavior"
    private let monitoringEnabledKey = "MonitoringEnabled"
    private let onboardingSeenKey = "OnboardingSeen"
    private let floatingGuideSeenKey = "FloatingUsageGuideSeen_v1"
    private let scanQueue = DispatchQueue(label: "local.filename-fixer.scan", qos: .utility)
    private var folderSources: [WatchedFolder.ID: DispatchSourceFileSystemObject] = [:]
    private var scanTimer: Timer?
    private var pendingScanWorkItem: DispatchWorkItem?
    private var securityScopedURLs: [WatchedFolder.ID: URL] = [:]

    init() {
        includeSubfolders = UserDefaults.standard.bool(forKey: includeSubfoldersKey)
        autoFixEnabled = UserDefaults.standard.bool(forKey: autoFixEnabledKey)
        if let storedCloseBehavior = UserDefaults.standard.string(forKey: closeBehaviorKey),
           let behavior = WindowCloseBehavior(rawValue: storedCloseBehavior) {
            closeBehavior = behavior
        }
        showOnboarding = !UserDefaults.standard.bool(forKey: floatingGuideSeenKey)
        events = Self.loadHistory()
        restoreWatchedFolders()
        refreshLaunchAtLoginStatus()

        if UserDefaults.standard.bool(forKey: monitoringEnabledKey), hasActiveWatchedFolders {
            DispatchQueue.main.async { [weak self] in
                self?.startMonitoring()
            }
        }
    }

    var activeWatchedFolders: [WatchedFolder] {
        watchedFolders.filter(\.isEnabled)
    }

    var hasWatchedFolders: Bool {
        !watchedFolders.isEmpty
    }

    var hasActiveWatchedFolders: Bool {
        !activeWatchedFolders.isEmpty
    }

    var needsInitialWindow: Bool {
        watchedFolders.isEmpty || showOnboarding
    }

    @discardableResult
    func chooseFolder() -> Bool {
        let panel = NSOpenPanel()
        panel.title = "감시할 폴더 추가"
        panel.prompt = "추가"
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = true

        if panel.runModal() == .OK {
            var added = false
            for url in panel.urls {
                added = addWatchedFolder(url, shouldRefresh: false) || added
            }

            if added {
                if isMonitoring {
                    startMonitoring()
                } else {
                    scanNow(trigger: "초기 검사")
                }
            }
            return added
        }

        return false
    }

    func removeWatchedFolder(_ folder: WatchedFolder) {
        let shouldRestartMonitoring = isMonitoring
        stopMonitoringSource(for: folder.id)
        stopSecurityScope(for: folder.id)
        watchedFolders.removeAll { $0.id == folder.id }
        pendingItems.removeAll { item in
            item.sourcePath.hasPrefix(folder.path + "/")
        }
        saveWatchedFolders()

        if watchedFolders.isEmpty {
            stopMonitoring()
            statusText = "폴더를 선택하세요."
        } else if shouldRestartMonitoring, hasActiveWatchedFolders {
            startMonitoring()
        } else if shouldRestartMonitoring {
            stopMonitoring()
            statusText = "활성화된 감시 폴더가 없습니다."
        } else {
            statusText = "감시 폴더 \(watchedFolders.count)개"
        }
    }

    func setWatchedFolderEnabled(_ folder: WatchedFolder, _ value: Bool) {
        guard let index = watchedFolders.firstIndex(where: { $0.id == folder.id }) else { return }
        watchedFolders[index].isEnabled = value
        saveWatchedFolders()

        if isMonitoring, hasActiveWatchedFolders {
            startMonitoring()
        } else if isMonitoring {
            stopMonitoring()
            statusText = "활성화된 감시 폴더가 없습니다."
        } else {
            statusText = value ? "감시 폴더를 활성화했습니다." : "감시 폴더를 비활성화했습니다."
        }
    }

    func setIncludeSubfolders(_ value: Bool) {
        includeSubfolders = value
        UserDefaults.standard.set(value, forKey: includeSubfoldersKey)
        if isMonitoring {
            scheduleScan()
        }
    }

    func setAutoFixEnabled(_ value: Bool) {
        autoFixEnabled = value
        UserDefaults.standard.set(value, forKey: autoFixEnabledKey)
        if value, !pendingItems.isEmpty {
            applyPendingItems()
        }
    }

    func setCloseBehavior(_ value: WindowCloseBehavior) {
        closeBehavior = value
        UserDefaults.standard.set(value.rawValue, forKey: closeBehaviorKey)
    }

    func setLaunchAtLoginEnabled(_ value: Bool) {
        do {
            if value {
                if SMAppService.mainApp.status != .enabled {
                    try SMAppService.mainApp.register()
                }
            } else {
                if SMAppService.mainApp.status == .enabled {
                    try SMAppService.mainApp.unregister()
                }
            }

            refreshLaunchAtLoginStatus()
        } catch {
            launchAtLoginEnabled = SMAppService.mainApp.status == .enabled
            alertText = "로그인 시 실행 설정을 변경하지 못했습니다: \(error.localizedDescription)"
        }
    }

    func refreshLaunchAtLoginStatus() {
        launchAtLoginEnabled = SMAppService.mainApp.status == .enabled
    }

    func dismissOnboarding() {
        showOnboarding = false
        UserDefaults.standard.set(true, forKey: onboardingSeenKey)
        UserDefaults.standard.set(true, forKey: floatingGuideSeenKey)
    }

    func startMonitoring() {
        let folders = activeWatchedFolders
        guard !folders.isEmpty else {
            alertText = watchedFolders.isEmpty ? "먼저 감시할 폴더를 추가하세요." : "활성화된 감시 폴더가 없습니다."
            return
        }

        stopMonitoring(persistPreference: false)
        var startedCount = 0
        var failures: [String] = []

        for folder in folders {
            if let message = startMonitoringSource(for: folder) {
                failures.append("\(folder.displayName): \(message)")
            } else {
                startedCount += 1
            }
        }

        guard startedCount > 0 else {
            isMonitoring = false
            statusText = "감시 시작 실패"
            alertText = failures.isEmpty ? "폴더 감시를 시작하지 못했습니다." : failures.joined(separator: "\n")
            UserDefaults.standard.set(false, forKey: monitoringEnabledKey)
            return
        }

        scanTimer = Timer.scheduledTimer(withTimeInterval: includeSubfolders ? 30.0 : 15.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.scanNow(trigger: "자동 감시")
            }
        }

        isMonitoring = true
        UserDefaults.standard.set(true, forKey: monitoringEnabledKey)
        statusText = "감시 중: \(startedCount)개 폴더"
        if !failures.isEmpty {
            alertText = "일부 폴더 감시를 시작하지 못했습니다.\n" + failures.joined(separator: "\n")
        }
        scanNow(trigger: "감시 시작")
    }

    func stopMonitoring(persistPreference: Bool = true) {
        for id in Array(folderSources.keys) {
            stopMonitoringSource(for: id)
        }
        scanTimer?.invalidate()
        scanTimer = nil
        isMonitoring = false
        if persistPreference {
            UserDefaults.standard.set(false, forKey: monitoringEnabledKey)
        }

        if hasWatchedFolders {
            statusText = "감시가 중지되었습니다."
        }
    }

    func scanNow(trigger: String = "수동 검사") {
        guard !isScanning else { return }
        let folders = activeWatchedFolders
        guard !folders.isEmpty else {
            alertText = watchedFolders.isEmpty ? "먼저 감시할 폴더를 추가하세요." : "활성화된 감시 폴더가 없습니다."
            return
        }

        isScanning = true
        statusText = "\(trigger) 중..."

        let recursive = includeSubfolders
        let shouldApplyAutomatically = autoFixEnabled
        let urls = folders.map(\.url)
        scanQueue.async { [weak self] in
            let result: (events: [FixEvent], changed: Int, skipped: Int, failed: Int, pending: [RenamePlan])
            if shouldApplyAutomatically {
                let applied = Self.scanAndFix(folders: urls, recursive: recursive)
                result = (applied.events, applied.changed, applied.skipped, applied.failed, [])
            } else {
                let planned = Self.scanForPlans(folders: urls, recursive: recursive)
                result = (planned.skippedEvents, 0, planned.skippedEvents.count, 0, planned.plans)
            }

            DispatchQueue.main.async {
                guard let self else { return }
                self.isScanning = false
                self.lastScanText = Self.dateFormatter.string(from: Date())

                if !result.events.isEmpty {
                    self.addEvents(result.events)
                }

                if !result.pending.isEmpty {
                    self.mergePendingPlans(result.pending)
                }

                if result.events.isEmpty, result.pending.isEmpty {
                    self.statusText = self.isMonitoring ? "감시 중: 변경할 파일명 없음 (\(folders.count)개 폴더)" : "검사 완료: 변경할 파일명 없음"
                } else if !shouldApplyAutomatically, !result.pending.isEmpty {
                    self.statusText = "확인 대기 \(self.pendingItems.count)개"
                } else {
                    self.statusText = "완료 \(result.changed)개, 건너뜀 \(result.skipped)개, 실패 \(result.failed)개"
                }
            }
        }
    }

    func clearEvents() {
        events.removeAll()
        persistHistory()
    }

    func applyPendingItems() {
        guard !pendingItems.isEmpty else {
            statusText = "확인 대기 중인 항목이 없습니다."
            return
        }

        let items = pendingItems
        let plans = items.map(\.plan)
        pendingItems.removeAll()
        isScanning = true
        statusText = "확인한 항목 수정 중..."

        scanQueue.async { [weak self] in
            let applied = Self.applyRenamePlans(plans)
            DispatchQueue.main.async {
                guard let self else { return }
                self.isScanning = false
                self.lastScanText = Self.dateFormatter.string(from: Date())
                self.addEvents(applied.events)
                self.restoreFailedPendingItems(from: applied.events, originalItems: items)
                self.statusText = applied.failed > 0
                    ? "완료 \(applied.changed)개, 실패 \(applied.failed)개 - 실패 항목은 대기에 유지됨"
                    : "완료 \(applied.changed)개"
            }
        }
    }

    func applyPendingItem(_ item: PendingRename) {
        pendingItems.removeAll { $0.id == item.id }
        isScanning = true
        statusText = "\(item.oldName) 수정 중..."

        scanQueue.async { [weak self] in
            let applied = Self.applyRenamePlans([item.plan])
            DispatchQueue.main.async {
                guard let self else { return }
                self.isScanning = false
                self.lastScanText = Self.dateFormatter.string(from: Date())
                self.addEvents(applied.events)
                self.restoreFailedPendingItems(from: applied.events, originalItems: [item])
                self.statusText = applied.failed > 0
                    ? "수정 실패 - 항목을 대기에 유지했습니다."
                    : "완료 \(applied.changed)개"
            }
        }
    }

    func ignorePendingItem(_ item: PendingRename) {
        pendingItems.removeAll { $0.id == item.id }
        statusText = "\(item.oldName) 항목을 무시했습니다."
    }

    func clearPendingItems() {
        pendingItems.removeAll()
        statusText = "확인 대기 항목을 지웠습니다."
    }

    func undoLastChange() {
        guard let index = events.firstIndex(where: { $0.canUndo }) else {
            alertText = "되돌릴 수 있는 최근 수정이 없습니다."
            return
        }

        undoEvent(at: index)
    }

    func undoEvent(id: FixEvent.ID) {
        guard let index = events.firstIndex(where: { $0.id == id }) else {
            alertText = "선택한 기록을 찾을 수 없습니다."
            return
        }

        guard events[index].canUndo else {
            alertText = "선택한 기록은 되돌릴 수 없습니다."
            return
        }

        undoEvent(at: index)
    }

    private func undoEvent(at index: Int) {
        let event = events[index]

        do {
            try Self.undo(event)
            events[index].canUndo = false
            let undoEvent = FixEvent(
                originalPath: event.currentPath,
                currentPath: event.originalPath,
                originalName: event.fixedName,
                fixedName: event.originalName,
                result: "되돌림",
                detail: "\(event.fixedName) → \(event.originalName)",
                canUndo: false
            )
            events.insert(undoEvent, at: 0)
            trimHistory()
            persistHistory()
            statusText = "최근 변경을 되돌렸습니다."
        } catch {
            alertText = "되돌리기에 실패했습니다: \(error.localizedDescription)"
        }
    }

    private func scheduleScan() {
        pendingScanWorkItem?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            Task { @MainActor in
                self?.scanNow(trigger: "변경 감지")
            }
        }
        pendingScanWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: workItem)
    }

    private func addWatchedFolder(_ url: URL, shouldRefresh: Bool = true) -> Bool {
        let normalizedPath = url.path.precomposedStringWithCanonicalMapping
        if watchedFolders.contains(where: { $0.path.precomposedStringWithCanonicalMapping == normalizedPath }) {
            statusText = "이미 추가된 폴더입니다."
            return false
        }

        do {
            let data = try url.bookmarkData(options: [.withSecurityScope], includingResourceValuesForKeys: nil, relativeTo: nil)
            let folder = WatchedFolder(path: url.path, bookmarkData: data)
            watchedFolders.append(folder)
            saveWatchedFolders()
            _ = startSecurityScope(for: folder)
            statusText = "감시 폴더 추가됨: \(url.path)"

            if shouldRefresh {
                if isMonitoring {
                    startMonitoring()
                } else {
                    scanNow(trigger: "초기 검사")
                }
            }

            return true
        } catch {
            alertText = "폴더 권한 저장에 실패했습니다: \(error.localizedDescription)"
            return false
        }
    }

    private func setSelectedFolder(_ url: URL) {
        let shouldRestartMonitoring = isMonitoring
        stopMonitoring(persistPreference: false)
        stopAllSecurityScopes()
        watchedFolders.removeAll()
        saveWatchedFolders()

        guard addWatchedFolder(url) else {
            return
        }

        if shouldRestartMonitoring, !isMonitoring {
            startMonitoring()
        }
    }

    private func saveWatchedFolders() {
        do {
            let data = try JSONEncoder().encode(watchedFolders)
            UserDefaults.standard.set(data, forKey: watchedFoldersKey)
        } catch {
            alertText = "감시 폴더 목록 저장에 실패했습니다: \(error.localizedDescription)"
        }
    }

    private func restoreWatchedFolders() {
        if let data = UserDefaults.standard.data(forKey: watchedFoldersKey),
           let decoded = try? JSONDecoder().decode([WatchedFolder].self, from: data) {
            watchedFolders = decoded
            restoreSecurityScopesForWatchedFolders()
            statusText = watchedFolders.isEmpty ? "폴더를 선택하세요." : "이전 감시 폴더 \(watchedFolders.count)개가 선택되었습니다."
            return
        }

        guard let data = UserDefaults.standard.data(forKey: bookmarkKey) else { return }

        do {
            var isStale = false
            let url = try URL(resolvingBookmarkData: data, options: [.withSecurityScope], relativeTo: nil, bookmarkDataIsStale: &isStale)
            let bookmarkData = isStale
                ? try url.bookmarkData(options: [.withSecurityScope], includingResourceValuesForKeys: nil, relativeTo: nil)
                : data
            let folder = WatchedFolder(path: url.path, bookmarkData: bookmarkData)
            watchedFolders = [folder]
            saveWatchedFolders()

            if startSecurityScope(for: folder) {
                statusText = "이전 감시 폴더가 선택되었습니다."
            } else {
                statusText = "저장된 폴더 권한을 다시 선택해야 합니다."
            }
        } catch {
            statusText = "저장된 폴더 권한을 다시 선택해야 합니다."
        }
    }

    private func restoreSecurityScopesForWatchedFolders() {
        for folder in watchedFolders {
            _ = startSecurityScope(for: folder)
        }
    }

    private func resolveURL(for folder: WatchedFolder) -> URL? {
        do {
            var isStale = false
            let url = try URL(
                resolvingBookmarkData: folder.bookmarkData,
                options: [.withSecurityScope],
                relativeTo: nil,
                bookmarkDataIsStale: &isStale
            )

            if isStale, let index = watchedFolders.firstIndex(where: { $0.id == folder.id }) {
                watchedFolders[index].path = url.path
                watchedFolders[index].bookmarkData = try url.bookmarkData(options: [.withSecurityScope], includingResourceValuesForKeys: nil, relativeTo: nil)
                saveWatchedFolders()
            }

            return url
        } catch {
            return nil
        }
    }

    private func startSecurityScope(for folder: WatchedFolder) -> Bool {
        if securityScopedURLs[folder.id] != nil {
            return true
        }

        guard let url = resolveURL(for: folder), url.startAccessingSecurityScopedResource() else {
            return false
        }

        securityScopedURLs[folder.id] = url
        return true
    }

    private func stopSecurityScope(for id: WatchedFolder.ID) {
        securityScopedURLs[id]?.stopAccessingSecurityScopedResource()
        securityScopedURLs[id] = nil
    }

    private func stopAllSecurityScopes() {
        for id in Array(securityScopedURLs.keys) {
            stopSecurityScope(for: id)
        }
    }

    private func startMonitoringSource(for folder: WatchedFolder) -> String? {
        guard startSecurityScope(for: folder) else {
            return "폴더 접근 권한을 열지 못했습니다."
        }

        let url = securityScopedURLs[folder.id] ?? folder.url
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory), isDirectory.boolValue else {
            return "폴더를 찾을 수 없습니다."
        }

        let fileDescriptor = open(url.path, O_EVTONLY)
        guard fileDescriptor >= 0 else {
            return String(cString: strerror(errno))
        }

        let source = DispatchSource.makeFileSystemObjectSource(
            fileDescriptor: fileDescriptor,
            eventMask: [.write, .rename, .delete, .extend, .attrib],
            queue: scanQueue
        )

        source.setEventHandler { [weak self] in
            Task { @MainActor in
                self?.scheduleScan()
            }
        }

        source.setCancelHandler { [fileDescriptor] in
            if fileDescriptor >= 0 {
                close(fileDescriptor)
            }
        }

        folderSources[folder.id] = source
        source.resume()
        return nil
    }

    private func stopMonitoringSource(for id: WatchedFolder.ID) {
        folderSources[id]?.cancel()
        folderSources[id] = nil
    }

    private func mergePendingPlans(_ plans: [RenamePlan]) {
        let existingKeys = Set(pendingItems.map { "\($0.sourcePath)\n\($0.targetPath)" })
        let newItems = plans.compactMap { plan -> PendingRename? in
            let key = "\(plan.source.path)\n\(plan.target.path)"
            guard !existingKeys.contains(key) else { return nil }
            return PendingRename(
                sourcePath: plan.source.path,
                targetPath: plan.target.path,
                oldName: plan.oldName,
                newName: plan.newName,
                detectedAt: Date()
            )
        }

        pendingItems.append(contentsOf: newItems)
        pendingItems.removeAll { item in
            !FileManager.default.fileExists(atPath: item.sourcePath)
        }
    }

    private func restoreFailedPendingItems(from events: [FixEvent], originalItems: [PendingRename]) {
        let failedSourcePaths = Set(events.filter { $0.result == "실패" }.map(\.originalPath))
        let existingKeys = Set(pendingItems.map { "\($0.sourcePath)\n\($0.targetPath)" })
        let retryItems = originalItems.filter { item in
            let key = "\(item.sourcePath)\n\(item.targetPath)"
            return failedSourcePaths.contains(item.sourcePath)
                && !existingKeys.contains(key)
                && FileManager.default.fileExists(atPath: item.sourcePath)
        }

        pendingItems.append(contentsOf: retryItems)
    }

    private func addEvents(_ newEvents: [FixEvent]) {
        events.insert(contentsOf: newEvents, at: 0)
        trimHistory()
        persistHistory()
    }

    private func trimHistory() {
        if events.count > 500 {
            events.removeLast(events.count - 500)
        }
    }

    private func persistHistory() {
        Self.saveHistory(events)
    }

    nonisolated fileprivate static func scanAndFix(folder: URL, recursive: Bool) -> (events: [FixEvent], changed: Int, skipped: Int, failed: Int) {
        let planned = scanForPlans(folder: folder, recursive: recursive)
        let applied = applyRenamePlans(planned.plans)
        return (
            planned.skippedEvents + applied.events,
            applied.changed,
            planned.skippedEvents.count,
            applied.failed
        )
    }

    nonisolated fileprivate static func scanAndFix(folders: [URL], recursive: Bool) -> (events: [FixEvent], changed: Int, skipped: Int, failed: Int) {
        let planned = scanForPlans(folders: folders, recursive: recursive)
        let applied = applyRenamePlans(planned.plans)
        return (
            planned.skippedEvents + applied.events,
            applied.changed,
            planned.skippedEvents.count,
            applied.failed
        )
    }

    nonisolated fileprivate static func scanForPlans(folder: URL, recursive: Bool) -> (plans: [RenamePlan], skippedEvents: [FixEvent]) {
        let fileManager = FileManager.default
        let urls = targetFiles(in: folder, recursive: recursive)
        var skippedEvents: [FixEvent] = []
        var targetCounts: [String: Int] = [:]
        var validPlans: [RenamePlan] = []

        let plans = urls.compactMap { url -> RenamePlan? in
            let fixedName = FilenameNormalizer.normalize(url.lastPathComponent)
            guard fixedName != url.lastPathComponent else { return nil }
            let target = url.deletingLastPathComponent().appendingPathComponent(fixedName)
            let key = target.path.precomposedStringWithCanonicalMapping.lowercased()
            targetCounts[key, default: 0] += 1
            return RenamePlan(source: url, target: target, oldName: url.lastPathComponent, newName: fixedName)
        }

        for plan in plans {
            let targetKey = plan.target.path.precomposedStringWithCanonicalMapping.lowercased()

            if targetCounts[targetKey, default: 0] > 1 {
                skippedEvents.append(FixEvent(
                    originalPath: plan.source.path,
                    currentPath: plan.source.path,
                    originalName: plan.oldName,
                    fixedName: plan.newName,
                    result: "건너뜀",
                    detail: "변경 후 파일명이 다른 대상과 겹칩니다.",
                    canUndo: false
                ))
                continue
            }

            if fileManager.fileExists(atPath: plan.target.path), !sameFile(plan.source, plan.target) {
                skippedEvents.append(FixEvent(
                    originalPath: plan.source.path,
                    currentPath: plan.source.path,
                    originalName: plan.oldName,
                    fixedName: plan.newName,
                    result: "건너뜀",
                    detail: "\(plan.newName) 파일이 이미 있습니다.",
                    canUndo: false
                ))
                continue
            }

            validPlans.append(plan)
        }

        return (validPlans, skippedEvents)
    }

    nonisolated fileprivate static func scanForPlans(folders: [URL], recursive: Bool) -> (plans: [RenamePlan], skippedEvents: [FixEvent]) {
        var allPlans: [RenamePlan] = []
        var allSkippedEvents: [FixEvent] = []
        var seenPlanKeys = Set<String>()

        for folder in folders {
            let result = scanForPlans(folder: folder, recursive: recursive)
            allSkippedEvents.append(contentsOf: result.skippedEvents)

            for plan in result.plans {
                let key = "\(plan.source.path)\n\(plan.target.path)"
                guard !seenPlanKeys.contains(key) else { continue }
                seenPlanKeys.insert(key)
                allPlans.append(plan)
            }
        }

        return (allPlans, allSkippedEvents)
    }

    nonisolated fileprivate static func applyRenamePlans(_ plans: [RenamePlan]) -> (events: [FixEvent], changed: Int, failed: Int) {
        var events: [FixEvent] = []
        var changed = 0
        var failed = 0

        for plan in plans {
            do {
                try renameViaTemporaryURL(source: plan.source, target: plan.target)
                changed += 1
                events.append(FixEvent(
                    originalPath: plan.source.path,
                    currentPath: plan.target.path,
                    originalName: plan.oldName,
                    fixedName: plan.newName,
                    result: "수정",
                    detail: "\(plan.oldName) → \(plan.newName)",
                    canUndo: true
                ))
            } catch {
                failed += 1
                events.append(FixEvent(
                    originalPath: plan.source.path,
                    currentPath: plan.target.path,
                    originalName: plan.oldName,
                    fixedName: plan.newName,
                    result: "실패",
                    detail: error.localizedDescription,
                    canUndo: false
                ))
            }
        }

        return (events, changed, failed)
    }

    nonisolated private static func targetFiles(in folder: URL, recursive: Bool) -> [URL] {
        let fileManager = FileManager.default

        if recursive {
            guard let enumerator = fileManager.enumerator(
                at: folder,
                includingPropertiesForKeys: [.isRegularFileKey],
                options: [.skipsHiddenFiles, .skipsPackageDescendants]
            ) else {
                return []
            }

            return enumerator.compactMap { item in
                guard let url = item as? URL else { return nil }
                return isTargetFile(url) ? url : nil
            }
        }

        let contents = (try? fileManager.contentsOfDirectory(
            at: folder,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        )) ?? []

        return contents.filter(isTargetFile)
    }

    nonisolated private static func isTargetFile(_ url: URL) -> Bool {
        guard targetExtensions.contains(url.pathExtension.lowercased()) else {
            return false
        }

        guard let values = try? url.resourceValues(forKeys: [.isRegularFileKey]) else {
            return false
        }

        return values.isRegularFile == true
    }

    nonisolated private static func sameFile(_ left: URL, _ right: URL) -> Bool {
        guard
            let leftValues = try? left.resourceValues(forKeys: [.fileResourceIdentifierKey, .volumeIdentifierKey]),
            let rightValues = try? right.resourceValues(forKeys: [.fileResourceIdentifierKey, .volumeIdentifierKey])
        else {
            return false
        }

        return "\(String(describing: leftValues.volumeIdentifier)):\(String(describing: leftValues.fileResourceIdentifier))"
            == "\(String(describing: rightValues.volumeIdentifier)):\(String(describing: rightValues.fileResourceIdentifier))"
    }

    nonisolated private static func renameViaTemporaryURL(source: URL, target: URL) throws {
        let fileManager = FileManager.default
        let temporaryName = ".filename_fixer_\(UUID().uuidString)_\(source.lastPathComponent)"
        let temporaryURL = source.deletingLastPathComponent().appendingPathComponent(temporaryName)

        try fileManager.moveItem(at: source, to: temporaryURL)

        do {
            try fileManager.moveItem(at: temporaryURL, to: target)
        } catch {
            if fileManager.fileExists(atPath: temporaryURL.path), !fileManager.fileExists(atPath: source.path) {
                try? fileManager.moveItem(at: temporaryURL, to: source)
            }
            throw error
        }
    }

    nonisolated fileprivate static func undo(_ event: FixEvent) throws {
        let fileManager = FileManager.default
        let currentURL = URL(fileURLWithPath: event.currentPath)
        let originalURL = URL(fileURLWithPath: event.originalPath)

        guard fileManager.fileExists(atPath: currentURL.path) else {
            throw NSError(
                domain: "HWPFilenameFixer",
                code: 1,
                userInfo: [NSLocalizedDescriptionKey: "되돌릴 파일을 찾을 수 없습니다."]
            )
        }

        guard !fileManager.fileExists(atPath: originalURL.path) else {
            throw NSError(
                domain: "HWPFilenameFixer",
                code: 2,
                userInfo: [NSLocalizedDescriptionKey: "원래 파일명과 같은 파일이 이미 있습니다."]
            )
        }

        try renameViaTemporaryURL(source: currentURL, target: originalURL)
    }

    nonisolated private static func loadHistory() -> [FixEvent] {
        guard let url = historyURL(), let data = try? Data(contentsOf: url) else {
            return []
        }

        return (try? JSONDecoder().decode([FixEvent].self, from: data)) ?? []
    }

    nonisolated private static func saveHistory(_ events: [FixEvent]) {
        guard let url = historyURL() else { return }

        do {
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(events)
            try data.write(to: url, options: .atomic)
        } catch {
            // History is useful but should not block filename fixing.
        }
    }

    nonisolated private static func historyURL() -> URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("HWP Filename Fixer", isDirectory: true)
            .appendingPathComponent("history.json")
    }

    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .medium
        return formatter
    }()
}

#if !TEST
struct ContentView: View {
    @EnvironmentObject private var model: FilenameFixerModel
    @State private var selectedEventIDs = Set<FixEvent.ID>()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Label(statusBadgeText, systemImage: statusBadgeIcon)
                    .font(.headline)
                    .foregroundStyle(statusBadgeColor)

                Spacer()

                Text(model.statusText)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)

            Divider()

            Form {
                Section {
                    HStack {
                        Label("감시 폴더 \(model.activeWatchedFolders.count)/\(model.watchedFolders.count)개", systemImage: "folder")
                            .font(.headline)

                        Spacer()

                        Button("폴더 추가") {
                            model.chooseFolder()
                        }
                    }

                    if model.watchedFolders.isEmpty {
                        Text("선택된 폴더 없음")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(model.watchedFolders) { folder in
                            HStack(spacing: 12) {
                                Image(systemName: folder.isEnabled ? "folder.fill" : "folder")
                                    .font(.title3)
                                    .foregroundStyle(folder.isEnabled ? Color.accentColor : Color.secondary)
                                    .frame(width: 28)

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(folder.displayName)
                                        .font(.headline)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                    Text(folder.path)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                        .truncationMode(.middle)
                                }

                                Spacer()

                                Toggle("", isOn: Binding(
                                    get: { model.watchedFolders.first(where: { $0.id == folder.id })?.isEnabled ?? false },
                                    set: { model.setWatchedFolderEnabled(folder, $0) }
                                ))
                                .labelsHidden()

                                Button {
                                    model.removeWatchedFolder(folder)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.borderless)
                                .help("감시 폴더 제거")
                            }
                        }
                    }
                }

                Section {
                    Toggle("감지 즉시 자동 수정", isOn: Binding(
                        get: { model.autoFixEnabled },
                        set: { model.setAutoFixEnabled($0) }
                    ))

                    Toggle("로그인 시 자동 실행", isOn: Binding(
                        get: { model.launchAtLoginEnabled },
                        set: { model.setLaunchAtLoginEnabled($0) }
                    ))

                    Picker("창 닫기 버튼", selection: Binding(
                        get: { model.closeBehavior },
                        set: { model.setCloseBehavior($0) }
                    )) {
                        ForEach(WindowCloseBehavior.allCases) { behavior in
                            Text(behavior.title).tag(behavior)
                        }
                    }
                    .pickerStyle(.menu)

                    Toggle("하위 폴더 포함", isOn: Binding(
                        get: { model.includeSubfolders },
                        set: { model.setIncludeSubfolders($0) }
                    ))

                    Toggle("앱 실행 중 자동 감시", isOn: Binding(
                        get: { model.isMonitoring },
                        set: { enabled in
                            enabled ? model.startMonitoring() : model.stopMonitoring()
                        }
                    ))
                }

                Section {
                    HStack {
                        Button("지금 검사") {
                            model.scanNow()
                        }
                        .disabled(!model.hasActiveWatchedFolders)

                        Button("기록 지우기") {
                            model.clearEvents()
                        }
                        .disabled(model.events.isEmpty)

                        Button("최근 수정 되돌리기") {
                            model.undoLastChange()
                        }
                        .disabled(!model.events.contains { $0.canUndo })

                        Button("선택 항목 되돌리기") {
                            if let id = selectedEventIDs.first {
                                model.undoEvent(id: id)
                                selectedEventIDs.removeAll()
                            }
                        }
                        .disabled(!canUndoSelectedEvent)

                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            Text("마지막 검사: \(model.lastScanText)")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                    }
                }

                if !model.pendingItems.isEmpty {
                    Section {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("확인 대기 \(model.pendingItems.count)개")
                                        .font(.headline)
                                    Text("자동 수정이 꺼져 있어 파일명을 바로 바꾸지 않았습니다.")
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Button("모두 수정") {
                                    model.applyPendingItems()
                                }

                                Button("대기 항목 지우기") {
                                    model.clearPendingItems()
                                }
                            }

                            ForEach(model.pendingItems.prefix(8)) { item in
                                HStack(spacing: 10) {
                                    Image(systemName: "doc")
                                        .foregroundStyle(.secondary)

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.oldName)
                                            .lineLimit(1)
                                            .truncationMode(.middle)
                                        Text("→ \(item.newName)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(1)
                                            .truncationMode(.middle)
                                    }

                                    Spacer()

                                    Button("수정") {
                                        model.applyPendingItem(item)
                                    }

                                    Button("무시") {
                                        model.ignorePendingItem(item)
                                    }
                                }
                            }

                            if model.pendingItems.count > 8 {
                                Text("외 \(model.pendingItems.count - 8)개 항목")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }

                Section {
                    if model.events.isEmpty {
                        ContentUnavailableView(
                            "수정 기록 없음",
                            systemImage: "doc.badge.gearshape",
                            description: Text("자동 감시 중 파일명이 깨진 HWP/HWPX 파일을 발견하면 여기에 기록됩니다.")
                        )
                        .frame(maxWidth: .infinity, minHeight: 300)
                    } else {
                        VStack(spacing: 0) {
                            ForEach(model.events) { event in
                                Button {
                                    selectedEventIDs = [event.id]
                                } label: {
                                    HistoryEventRow(
                                        event: event,
                                        isSelected: selectedEventIDs.contains(event.id)
                                    )
                                }
                                .buttonStyle(.plain)

                                if event.id != model.events.last?.id {
                                    Divider()
                                }
                            }
                        }
                    }
                }
            }
            .formStyle(.grouped)
            .padding(.horizontal, 12)
            .padding(.top, 12)
        }
        .frame(minWidth: 760, minHeight: 520)
        .alert("알림", isPresented: Binding(
            get: { model.alertText != nil },
            set: { if !$0 { model.alertText = nil } }
        )) {
            Button("확인", role: .cancel) {}
        } message: {
            Text(model.alertText ?? "")
        }
        .overlay {
            if model.showOnboarding {
                Color.black.opacity(0.18)
                    .ignoresSafeArea()

                OnboardingView {
                    if model.chooseFolder() {
                        model.dismissOnboarding()
                    }
                } onDismiss: {
                    model.dismissOnboarding()
                }
                .shadow(radius: 28, y: 12)
                .transition(.scale(scale: 0.96).combined(with: .opacity))
            }
        }
        .animation(.easeOut(duration: 0.18), value: model.showOnboarding)
    }

    private var canUndoSelectedEvent: Bool {
        guard selectedEventIDs.count == 1, let id = selectedEventIDs.first else {
            return false
        }

        return model.events.first(where: { $0.id == id })?.canUndo == true
    }

    private var statusBadgeText: String {
        if model.isScanning { return "검사 중" }
        if model.isMonitoring { return "감시 중" }
        return "중지됨"
    }

    private var statusBadgeIcon: String {
        if model.isScanning { return "arrow.triangle.2.circlepath" }
        if model.isMonitoring { return "checkmark.circle.fill" }
        return "pause.circle"
    }

    private var statusBadgeColor: Color {
        if model.isScanning { return .blue }
        if model.isMonitoring { return .green }
        return .secondary
    }
}

struct OnboardingView: View {
    let onChooseFolder: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: "doc.badge.gearshape")
                    .font(.system(size: 36))
                    .foregroundStyle(.blue)

                VStack(alignment: .leading, spacing: 6) {
                    Text("처음 사용하기")
                        .font(.largeTitle.bold())

                    Text("HWP/HWPX 파일명이 자음과 모음으로 깨질 때 자동으로 감지하고 고칩니다.")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                Button {
                    onDismiss()
                } label: {
                    Image(systemName: "xmark")
                }
                .buttonStyle(.borderless)
                .help("닫기")
            }

            VStack(alignment: .leading, spacing: 12) {
                Label("1. 감시할 폴더를 선택합니다.", systemImage: "folder")
                Label("2. 앱 실행 중 자동 감시를 켜면 새 HWP/HWPX 파일을 계속 확인합니다.", systemImage: "eye")
                Label("3. 기본값은 감지 후 확인입니다. 원하면 감지 즉시 자동 수정을 켭니다.", systemImage: "checklist")
                Label("4. 창을 닫아도 메뉴 막대에서 계속 실행하고, 더블클릭하면 다시 열립니다.", systemImage: "menubar.rectangle")
            }
            .font(.body)

            Divider()

            HStack(alignment: .center) {
                Text("이 안내는 최초 설치 후 한 번만 표시됩니다.")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Button("나중에 설정") {
                    onDismiss()
                }

                Button("폴더 선택하고 시작") {
                    onChooseFolder()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(28)
        .frame(width: 620)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(.quaternary)
        }
        .padding(32)
    }
}

struct HistoryEventRow: View {
    let event: FixEvent
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: eventIcon)
                .font(.title3)
                .foregroundStyle(eventColor)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(event.originalName)
                        .font(.headline)
                        .lineLimit(1)
                        .truncationMode(.middle)

                    Text(event.result)
                        .font(.caption)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(eventColor.opacity(0.12), in: Capsule())
                        .foregroundStyle(eventColor)
                }

                Text(event.detail)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(event.date, style: .time)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(event.canUndo ? "되돌리기 가능" : "-")
                    .font(.caption)
                    .foregroundStyle(event.canUndo ? Color.blue : Color.secondary)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 6)
        .background {
            if isSelected {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.accentColor.opacity(0.12))
            }
        }
        .contentShape(Rectangle())
    }

    private var eventIcon: String {
        switch event.result {
        case "수정":
            return "checkmark.circle.fill"
        case "실패":
            return "exclamationmark.triangle.fill"
        case "되돌림":
            return "arrow.uturn.backward.circle.fill"
        default:
            return "minus.circle.fill"
        }
    }

    private var eventColor: Color {
        switch event.result {
        case "수정":
            return .green
        case "실패":
            return .red
        case "되돌림":
            return .blue
        default:
            return .secondary
        }
    }
}

@MainActor
final class MainWindowPresenter: NSObject, NSWindowDelegate {
    static let shared = MainWindowPresenter()

    private var window: NSWindow?

    func show(model: FilenameFixerModel) {
        if let window {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let contentView = ContentView()
            .environmentObject(model)

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 860, height: 620),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "HWP Filename Fixer"
        window.contentView = NSHostingView(rootView: contentView)
        window.center()
        window.setFrameAutosaveName("MainWindow")
        window.delegate = self
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        self.window = window
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool {
        switch FilenameFixerModel.shared.closeBehavior {
        case .hideToMenuBar:
            sender.orderOut(nil)
        case .askBeforeQuit:
            showQuitConfirmation(for: sender)
        case .quitApp:
            NSApp.terminate(nil)
        }

        return false
    }

    private func showQuitConfirmation(for window: NSWindow) {
        let alert = NSAlert()
        alert.messageText = "앱을 종료할까요?"
        alert.informativeText = "종료하면 폴더 감시도 함께 중지됩니다. 백그라운드 유지를 선택하면 창만 닫고 메뉴 막대에서 계속 실행됩니다."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "종료")
        alert.addButton(withTitle: "백그라운드 유지")
        alert.addButton(withTitle: "취소")

        let response = alert.runModal()
        if response == .alertFirstButtonReturn {
            NSApp.terminate(nil)
        } else if response == .alertSecondButtonReturn {
            window.orderOut(nil)
        }
    }
}

@MainActor
final class StatusItemController: NSObject {
    static let shared = StatusItemController()

    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var pendingSingleClick: DispatchWorkItem?
    private weak var model: FilenameFixerModel?

    func configure(model: FilenameFixerModel) {
        self.model = model

        if let button = statusItem.button {
            button.image = Self.makeMenuBarIcon()
            button.imagePosition = .imageOnly
            button.imageScaling = .scaleProportionallyDown
            button.target = self
            button.action = #selector(statusItemClicked(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        }
    }

    private static func makeMenuBarIcon() -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size)

        image.lockFocus()

        NSColor.black.setStroke()
        NSColor.black.setFill()

        let documentPath = NSBezierPath()
        documentPath.lineWidth = 1.45
        documentPath.lineJoinStyle = .round
        documentPath.lineCapStyle = .round
        documentPath.move(to: NSPoint(x: 4.4, y: 2.2))
        documentPath.line(to: NSPoint(x: 13.6, y: 2.2))
        documentPath.line(to: NSPoint(x: 13.6, y: 11.0))
        documentPath.line(to: NSPoint(x: 10.3, y: 15.8))
        documentPath.line(to: NSPoint(x: 4.4, y: 15.8))
        documentPath.close()
        documentPath.stroke()

        let foldPath = NSBezierPath()
        foldPath.lineWidth = 1.35
        foldPath.lineJoinStyle = .round
        foldPath.lineCapStyle = .round
        foldPath.move(to: NSPoint(x: 10.3, y: 15.8))
        foldPath.line(to: NSPoint(x: 10.3, y: 11.0))
        foldPath.line(to: NSPoint(x: 13.6, y: 11.0))
        foldPath.stroke()

        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 8.8, weight: .bold),
            .foregroundColor: NSColor.black,
            .paragraphStyle: paragraph
        ]
        ("한" as NSString).draw(
            in: NSRect(x: 4.4, y: 3.5, width: 9.2, height: 9.0),
            withAttributes: attributes
        )

        image.unlockFocus()
        image.isTemplate = true
        image.accessibilityDescription = "HWP Filename Fixer"
        return image
    }

    @objc private func statusItemClicked(_ sender: NSStatusBarButton) {
        let event = NSApp.currentEvent

        if event?.type == .rightMouseUp {
            pendingSingleClick?.cancel()
            showMenu()
            return
        }

        if (event?.clickCount ?? 1) >= 2 {
            pendingSingleClick?.cancel()
            if let model {
                MainWindowPresenter.shared.show(model: model)
            }
            return
        }

        pendingSingleClick?.cancel()
        let workItem = DispatchWorkItem { [weak self] in
            self?.showMenu()
        }
        pendingSingleClick = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + NSEvent.doubleClickInterval, execute: workItem)
    }

    private func showMenu() {
        guard let model else { return }

        statusItem.menu = buildMenu(model: model)
        statusItem.button?.performClick(nil)
        DispatchQueue.main.async { [weak self] in
            self?.statusItem.menu = nil
        }
    }

    private func buildMenu(model: FilenameFixerModel) -> NSMenu {
        let menu = NSMenu()

        let titleItem = NSMenuItem(title: "HWP Filename Fixer", action: nil, keyEquivalent: "")
        titleItem.isEnabled = false
        menu.addItem(titleItem)

        let statusItem = NSMenuItem(title: menuStatusText(model: model), action: nil, keyEquivalent: "")
        statusItem.isEnabled = false
        menu.addItem(statusItem)

        menu.addItem(.separator())

        menu.addItem(menuItem("창 열기", action: #selector(openWindow)))
        menu.addItem(menuItem(model.isMonitoring ? "감시 중지" : "감시 시작", action: #selector(toggleMonitoring)))

        let scanItem = menuItem("지금 검사", action: #selector(scanNow))
        scanItem.isEnabled = model.hasActiveWatchedFolders
        menu.addItem(scanItem)

        if !model.pendingItems.isEmpty {
            menu.addItem(menuItem("확인 대기 \(model.pendingItems.count)개 모두 수정", action: #selector(applyPendingItems)))
        }

        if model.events.contains(where: { $0.canUndo }) {
            menu.addItem(menuItem("최근 수정 되돌리기", action: #selector(undoLastChange)))
        }

        menu.addItem(.separator())

        let autoFixItem = menuItem("감지 즉시 자동 수정", action: #selector(toggleAutoFix))
        autoFixItem.state = model.autoFixEnabled ? .on : .off
        menu.addItem(autoFixItem)

        let loginItem = menuItem("로그인 시 자동 실행", action: #selector(toggleLaunchAtLogin))
        loginItem.state = model.launchAtLoginEnabled ? .on : .off
        menu.addItem(loginItem)

        menu.addItem(closeBehaviorMenu(model: model))

        menu.addItem(.separator())
        menu.addItem(menuItem("종료", action: #selector(quit)))

        return menu
    }

    private func menuItem(_ title: String, action: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        return item
    }

    private func closeBehaviorMenu(model: FilenameFixerModel) -> NSMenuItem {
        let item = NSMenuItem(title: "창 닫기 버튼", action: nil, keyEquivalent: "")
        let submenu = NSMenu()

        let hideItem = menuItem(WindowCloseBehavior.hideToMenuBar.title, action: #selector(setCloseBehaviorHideToMenuBar))
        hideItem.state = model.closeBehavior == .hideToMenuBar ? .on : .off
        submenu.addItem(hideItem)

        let askItem = menuItem(WindowCloseBehavior.askBeforeQuit.title, action: #selector(setCloseBehaviorAskBeforeQuit))
        askItem.state = model.closeBehavior == .askBeforeQuit ? .on : .off
        submenu.addItem(askItem)

        let quitItem = menuItem(WindowCloseBehavior.quitApp.title, action: #selector(setCloseBehaviorQuitApp))
        quitItem.state = model.closeBehavior == .quitApp ? .on : .off
        submenu.addItem(quitItem)

        item.submenu = submenu
        return item
    }

    private func menuStatusText(model: FilenameFixerModel) -> String {
        if model.isScanning {
            return "검사 중"
        }

        if model.isMonitoring {
            return "감시 중 \(model.activeWatchedFolders.count)개 폴더"
        }

        return "중지됨"
    }

    @objc private func openWindow() {
        if let model {
            MainWindowPresenter.shared.show(model: model)
        }
    }

    @objc private func toggleMonitoring() {
        guard let model else { return }
        model.isMonitoring ? model.stopMonitoring() : model.startMonitoring()
    }

    @objc private func scanNow() {
        model?.scanNow()
    }

    @objc private func applyPendingItems() {
        model?.applyPendingItems()
    }

    @objc private func undoLastChange() {
        model?.undoLastChange()
    }

    @objc private func toggleAutoFix() {
        guard let model else { return }
        model.setAutoFixEnabled(!model.autoFixEnabled)
    }

    @objc private func toggleLaunchAtLogin() {
        guard let model else { return }
        model.setLaunchAtLoginEnabled(!model.launchAtLoginEnabled)
    }

    @objc private func setCloseBehaviorHideToMenuBar() {
        model?.setCloseBehavior(.hideToMenuBar)
    }

    @objc private func setCloseBehaviorAskBeforeQuit() {
        model?.setCloseBehavior(.askBeforeQuit)
    }

    @objc private func setCloseBehaviorQuitApp() {
        model?.setCloseBehavior(.quitApp)
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        let model = FilenameFixerModel.shared
        StatusItemController.shared.configure(model: model)

        if model.needsInitialWindow {
            MainWindowPresenter.shared.show(model: model)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        false
    }
}
#endif

#if TEST
@main
struct FilenameNormalizerTestRunner {
    static func main() {
        let samples = [
            "ㄱㅗㅏㅈㅔ.hwp": "과제.hwp",
            "ㄱㅗㅏㄴㄱㅖ.hwpx": "관계.hwpx",
            "ㅇㅗㅣㄴㅉㅗㄱ.hwp": "왼쪽.hwp",
            "ㅅㅜㅣㅇㅜㄴ.hwpx": "쉬운.hwpx",
            "ㄱㅏㅂㅅ.hwpx": "값.hwpx",
            "ㅎㅏㄴㄱㅡㄹㅂㅗㄱㅗㅅㅓ.hwp": "한글보고서.hwp",
            "ㅇㅏㄹㅡㅁㄷㅏ우ㄴ세ㅅㅏㅇ.hwp": "아름다운세상.hwp",
            "아름다우ㄴ세사ㅇ.hwpx": "아름다운세상.hwpx"
        ]

        for (source, expected) in samples {
            let fixed = FilenameNormalizer.normalize(source)
            print("\(source) -> \(fixed)")
            precondition(fixed == expected, "\(source) expected \(expected), got \(fixed)")
        }

        let tempFolder = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("HWPFilenameFixerTest-\(UUID().uuidString)", isDirectory: true)
        try! FileManager.default.createDirectory(at: tempFolder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: tempFolder) }

        for name in ["ㄱㅗㅏㅈㅔ.hwp", "ㅇㅗㅣㄴㅉㅗㄱ.hwpx", "ㅇㅏㄹㅡㅁㄷㅏ우ㄴ세ㅅㅏㅇ.hwp", "ㅎㅏㄴㄱㅡㄹ.txt"] {
            FileManager.default.createFile(
                atPath: tempFolder.appendingPathComponent(name).path,
                contents: Data(),
                attributes: nil
            )
        }

        let result = FilenameFixerModel.scanAndFix(folder: tempFolder, recursive: false)
        precondition(result.changed == 3, "expected 3 changes, got \(result.changed)")
        precondition(FileManager.default.fileExists(atPath: tempFolder.appendingPathComponent("과제.hwp").path))
        precondition(FileManager.default.fileExists(atPath: tempFolder.appendingPathComponent("왼쪽.hwpx").path))
        precondition(FileManager.default.fileExists(atPath: tempFolder.appendingPathComponent("아름다운세상.hwp").path))
        precondition(FileManager.default.fileExists(atPath: tempFolder.appendingPathComponent("ㅎㅏㄴㄱㅡㄹ.txt").path))

        let hwpNamedFolder = tempFolder.appendingPathComponent("ㄱㅗㅏㅈㅔ폴더.hwp", isDirectory: true)
        try! FileManager.default.createDirectory(at: hwpNamedFolder, withIntermediateDirectories: true)
        let folderPlan = FilenameFixerModel.scanForPlans(folder: tempFolder, recursive: false)
        precondition(folderPlan.plans.isEmpty, "folders with hwp/hwpx extensions should not be renamed")
        precondition(FileManager.default.fileExists(atPath: hwpNamedFolder.path))

        let undoFolder = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("HWPFilenameFixerUndoTest-\(UUID().uuidString)", isDirectory: true)
        try! FileManager.default.createDirectory(at: undoFolder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: undoFolder) }

        FileManager.default.createFile(
            atPath: undoFolder.appendingPathComponent("ㄱㅗㅏㅈㅔ.hwp").path,
            contents: Data(),
            attributes: nil
        )

        let planned = FilenameFixerModel.scanForPlans(folder: undoFolder, recursive: false)
        precondition(planned.plans.count == 1, "expected one pending plan")
        precondition(FileManager.default.fileExists(atPath: undoFolder.appendingPathComponent("ㄱㅗㅏㅈㅔ.hwp").path))
        let applied = FilenameFixerModel.applyRenamePlans(planned.plans)
        precondition(applied.changed == 1, "expected one applied rename")
        precondition(FileManager.default.fileExists(atPath: undoFolder.appendingPathComponent("과제.hwp").path))
        try! FilenameFixerModel.undo(applied.events[0])
        precondition(FileManager.default.fileExists(atPath: undoFolder.appendingPathComponent("ㄱㅗㅏㅈㅔ.hwp").path))

        let conflictFolder = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("HWPFilenameFixerConflictTest-\(UUID().uuidString)", isDirectory: true)
        try! FileManager.default.createDirectory(at: conflictFolder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: conflictFolder) }

        for name in ["ㄱㅗㅏㅈㅔ.hwp", "과제.hwp"] {
            FileManager.default.createFile(
                atPath: conflictFolder.appendingPathComponent(name).path,
                contents: Data(),
                attributes: nil
            )
        }

        let conflict = FilenameFixerModel.scanForPlans(folder: conflictFolder, recursive: false)
        precondition(conflict.plans.isEmpty, "conflicting target should not become pending")
        precondition(conflict.skippedEvents.count == 1, "expected one skipped conflict")

        let multiFolderRoot = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("HWPFilenameFixerMultiFolderTest-\(UUID().uuidString)", isDirectory: true)
        let firstFolder = multiFolderRoot.appendingPathComponent("First", isDirectory: true)
        let secondFolder = multiFolderRoot.appendingPathComponent("Second", isDirectory: true)
        try! FileManager.default.createDirectory(at: firstFolder, withIntermediateDirectories: true)
        try! FileManager.default.createDirectory(at: secondFolder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: multiFolderRoot) }

        FileManager.default.createFile(
            atPath: firstFolder.appendingPathComponent("ㄱㅗㅏㅈㅔ.hwp").path,
            contents: Data(),
            attributes: nil
        )
        FileManager.default.createFile(
            atPath: secondFolder.appendingPathComponent("ㅇㅗㅣㄴㅉㅗㄱ.hwpx").path,
            contents: Data(),
            attributes: nil
        )

        let multiFolderPlan = FilenameFixerModel.scanForPlans(folders: [firstFolder, secondFolder], recursive: false)
        precondition(multiFolderPlan.plans.count == 2, "expected two plans across watched folders")
        let multiFolderApplied = FilenameFixerModel.applyRenamePlans(multiFolderPlan.plans)
        precondition(multiFolderApplied.changed == 2, "expected two applied changes across watched folders")
        precondition(FileManager.default.fileExists(atPath: firstFolder.appendingPathComponent("과제.hwp").path))
        precondition(FileManager.default.fileExists(atPath: secondFolder.appendingPathComponent("왼쪽.hwpx").path))

        let historyData = try! JSONEncoder().encode(applied.events)
        let decodedHistory = try! JSONDecoder().decode([FixEvent].self, from: historyData)
        precondition(decodedHistory.first?.originalName == "ㄱㅗㅏㅈㅔ.hwp")
        print("filesystem rename test passed")
    }
}
#endif

#if !TEST
@main
struct HWPFilenameFixerApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var model = FilenameFixerModel.shared

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}
#endif
