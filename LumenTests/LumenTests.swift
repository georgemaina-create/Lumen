import XCTest
@testable import Lumen

final class StageTests: XCTestCase {
    func testStageBoundaries() {
        XCTAssertEqual(FastingStage.stage(at: 0).name, "Digesting")
        XCTAssertEqual(FastingStage.stage(at: 3.99).name, "Digesting")
        XCTAssertEqual(FastingStage.stage(at: 12).name, "Fat burning")
        XCTAssertEqual(FastingStage.stage(at: 18.5).name, "Ketosis")
        XCTAssertEqual(FastingStage.stage(at: 200).name, "Renewal")
    }

    func testStagesAreInOrder() {
        let hours = FastingStage.all.map(\.startHour)
        XCTAssertEqual(hours, hours.sorted())
        XCTAssertEqual(FastingStage.all.map(\.id), Array(0..<FastingStage.all.count))
    }

    func testRatioLabels() {
        let byID = Dictionary(uniqueKeysWithValues: FastingPlan.presets.map { ($0.id, $0) })
        XCTAssertEqual(byID["16-8"]?.ratioLabel, "16:8")
        XCTAssertEqual(byID["5-2"]?.ratioLabel, "5:2")
        XCTAssertEqual(byID["36h"]?.ratioLabel, "36h")
    }

    func testClockFormatting() {
        XCTAssertEqual(TimeInterval(5 * 3600 + 7 * 60 + 42).clock, "5:07:42")
        XCTAssertEqual(TimeInterval(16 * 3600 + 5 * 60).short, "16h 5m")
        XCTAssertEqual(TimeInterval(45 * 60).short, "45m")
    }
}

final class StoreTests: XCTestCase {
    private var store: FastingStore!
    private let file = "lumen-tests.json"

    override func setUp() {
        super.setUp()
        removeFile()
        store = FastingStore(fileName: file)
        store.liveActivity = false
    }

    override func tearDown() {
        store = nil
        removeFile()
        super.tearDown()
    }

    private func removeFile() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.removeItem(at: dir.appendingPathComponent(file))
    }

    func testStartAndEndFast() {
        store.startFast(at: .now.addingTimeInterval(-17 * 3600))
        XCTAssertNotNil(store.activeFast)
        let record = store.endFast()
        XCTAssertNil(store.activeFast)
        XCTAssertEqual(store.history.count, 1)
        XCTAssertEqual(record?.reachedGoal, true)
        XCTAssertEqual(record?.deepestStage.name, "Fat burning")
    }

    func testDataSurvivesReload() {
        store.startFast(at: .now.addingTimeInterval(-3600))
        store.endFast()
        store.selectedPlanID = "18-6"
        let reloaded = FastingStore(fileName: file)
        XCTAssertEqual(reloaded.history.count, 1)
        XCTAssertEqual(reloaded.selectedPlanID, "18-6")
    }

    func testOldSaveFilesStillLoad() throws {
        // A file from v1, before the live timer setting existed.
        let json = #"{"history":[],"selectedPlanID":"14-10","customPlans":[],"weeklyFastDays":[2,5],"notifyStages":true,"notifyGoal":true,"notifyEatingWindow":true,"hasOnboarded":true}"#
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try Data(json.utf8).write(to: dir.appendingPathComponent(file))
        let reloaded = FastingStore(fileName: file)
        XCTAssertEqual(reloaded.selectedPlanID, "14-10")
        XCTAssertTrue(reloaded.hasOnboarded)
        XCTAssertTrue(reloaded.liveActivity)
    }

    func testStreak() {
        let cal = Calendar.current
        for daysAgo in 0..<3 {
            let end = cal.date(byAdding: .day, value: -daysAgo, to: .now)!
            store.addPastFast(FastRecord(start: end.addingTimeInterval(-16 * 3600), end: end,
                                         targetHours: 16, planName: "16:8"))
        }
        XCTAssertEqual(store.currentStreak, 3)
    }

    func testImportWebBackup() throws {
        let start = Date.now.addingTimeInterval(-40 * 3600).timeIntervalSince1970 * 1000
        let end = start + 16 * 3600 * 1000
        let running = Date.now.addingTimeInterval(-2 * 3600).timeIntervalSince1970 * 1000
        let json = """
        {"v":1,"activeFast":{"start":\(running),"targetHours":16,"planId":"16-8","planName":"Classic 16:8"},
         "history":[{"id":"a1","start":\(start),"end":\(end),"targetHours":16,"planName":"Classic 16:8","mood":"good","note":"easy"}],
         "selectedPlanId":"24w",
         "customPlans":[{"id":"custom-x","name":"Workday 15:9","fast":15,"eat":9,"kind":"daily","diff":2,"summary":"Fast 15h","custom":true}],
         "weeklyFastDays":[1,4],"acceptedSafety":true,"updatedAt":0}
        """
        let result = try store.importWebBackup(json)
        XCTAssertEqual(result.fasts, 1)
        XCTAssertEqual(result.plans, 1)
        XCTAssertTrue(result.startedFast)
        XCTAssertEqual(store.history.first?.mood, .good)
        XCTAssertEqual(store.selectedPlanID, "eat-stop-eat")
        XCTAssertEqual(store.weeklyFastDays, [2, 5])
        XCTAssertNotNil(store.activeFast)

        // Importing the same backup again adds nothing.
        let again = try store.importWebBackup(json)
        XCTAssertEqual(again.fasts, 0)
        XCTAssertEqual(again.plans, 0)
        XCTAssertEqual(store.history.count, 1)
    }

    func testImportRejectsJunk() {
        XCTAssertThrowsError(try store.importWebBackup("hello"))
    }
}
