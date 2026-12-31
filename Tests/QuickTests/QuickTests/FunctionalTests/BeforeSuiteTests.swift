import XCTest
import Quick
import Nimble

var beforeSuiteWasExecuted = false

var afterSuiteTestingActive = false
var afterSuiteSpecCallCount = 0
var afterSuiteConfigCallCount = 0
var afterSuiteCountsObservedDuringExamples: [(spec: Int, config: Int)] = []

class FunctionalTests_AfterSuite_Configuration: QuickConfiguration {
    override class func configure(_ configuration: QCKConfiguration) {
        configuration.afterSuite {
            if afterSuiteTestingActive {
                afterSuiteConfigCallCount += 1
            }
        }
    }
}

class FunctionalTests_AfterSuite_AsyncSpec: AsyncSpec {
    override class func spec() {
        guard afterSuiteTestingActive else { return }

        afterSuite {
            afterSuiteSpecCallCount += 1
        }

        it("runs first async example before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }

        it("runs second async example before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }

        it("runs third async example before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }
    }
}

class FunctionalTests_AfterSuite_MultiAsyncSpecA: AsyncSpec {
    override class func spec() {
        guard afterSuiteTestingActive else { return }

        afterSuite {
            afterSuiteSpecCallCount += 1
        }

        it("runs first example in multi async spec A before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }

        it("runs second example in multi async spec A before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }
    }
}

class FunctionalTests_AfterSuite_MultiAsyncSpecB: AsyncSpec {
    override class func spec() {
        guard afterSuiteTestingActive else { return }

        it("runs first example in multi async spec B before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }

        it("runs second example in multi async spec B before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }
    }
}

class FunctionalTests_AfterSuite_MixedSyncFirst_SyncSpec: QuickSpec {
    override class func spec() {
        guard afterSuiteTestingActive else { return }

        it("runs first sync example before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }

        it("runs second sync example before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }
    }
}

class FunctionalTests_AfterSuite_MixedSyncFirst_AsyncSpec: AsyncSpec {
    override class func spec() {
        guard afterSuiteTestingActive else { return }

        afterSuite {
            afterSuiteSpecCallCount += 1
        }

        it("runs first async example before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }

        it("runs second async example before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }
    }
}

class FunctionalTests_AfterSuite_MixedAsyncFirst_AsyncSpec: AsyncSpec {
    override class func spec() {
        guard afterSuiteTestingActive else { return }

        afterSuite {
            afterSuiteSpecCallCount += 1
        }

        it("runs first async example before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }

        it("runs second async example before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }
    }
}

class FunctionalTests_AfterSuite_MixedAsyncFirst_SyncSpec: QuickSpec {
    override class func spec() {
        guard afterSuiteTestingActive else { return }

        it("runs first sync example before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }

        it("runs second sync example before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }
    }
}

class FunctionalTests_AfterSuite_PendingAsyncSpec: AsyncSpec {
    override class func spec() {
        guard afterSuiteTestingActive else { return }

        afterSuite {
            afterSuiteSpecCallCount += 1
        }

        it("runs first async example before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }

        it("runs second async example before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }

        xit("is pending and skipped") {
            fail("pending example should not run")
        }
    }
}

class FunctionalTests_AfterSuite_FocusedAsyncSpec: AsyncSpec {
    override class func spec() {
        guard afterSuiteTestingActive else { return }

        afterSuite {
            afterSuiteSpecCallCount += 1
        }

        fit("runs focused async example before afterSuite") {
            afterSuiteCountsObservedDuringExamples.append((afterSuiteSpecCallCount, afterSuiteConfigCallCount))
        }

        it("runs unfocused async example that should be skipped") {
            fail("unfocused example should not run")
        }

        xit("is pending and skipped") {
            fail("pending example should not run")
        }
    }
}

class FunctionalTests_BeforeSuite_BeforeSuiteSpec: QuickSpec {
    override class func spec() {
        beforeSuite {
            beforeSuiteWasExecuted = true
        }
    }
}

class FunctionalTests_BeforeSuite_Spec: QuickSpec {
    override class func spec() {
        it("is executed after beforeSuite") {
            expect(beforeSuiteWasExecuted).to(beTruthy())
        }
    }
}

final class BeforeSuiteTests: XCTestCase, XCTestCaseProvider {
    static var allTests: [(String, (BeforeSuiteTests) -> () throws -> Void)] {
        return [
            ("testBeforeSuiteIsExecutedBeforeAnyExamples", testBeforeSuiteIsExecutedBeforeAnyExamples),
            ("testAfterSuiteRunsOnceForAsyncSpec", testAfterSuiteRunsOnceForAsyncSpec),
            ("testAfterSuiteRunsOnceAcrossMultipleAsyncSpecs", testAfterSuiteRunsOnceAcrossMultipleAsyncSpecs),
            ("testAfterSuiteRunsOnceForMixedSyncAndAsyncSpecs", testAfterSuiteRunsOnceForMixedSyncAndAsyncSpecs),
            ("testAfterSuiteRunsOnceForMixedAsyncAndSyncSpecs", testAfterSuiteRunsOnceForMixedAsyncAndSyncSpecs),
            ("testAfterSuiteRunsOnceWithPendingAsyncExamples", testAfterSuiteRunsOnceWithPendingAsyncExamples),
            ("testAfterSuiteRunsOnceWithFocusedAsyncExamples", testAfterSuiteRunsOnceWithFocusedAsyncExamples),
        ]
    }

    private func resetAfterSuiteTracking() {
        afterSuiteSpecCallCount = 0
        afterSuiteConfigCallCount = 0
        afterSuiteCountsObservedDuringExamples = []
    }

    func testBeforeSuiteIsExecutedBeforeAnyExamples() {
        // Execute the spec with an assertion before the one with a beforeSuite
        let result = qck_runSpecs([
            FunctionalTests_BeforeSuite_Spec.self,
            FunctionalTests_BeforeSuite_BeforeSuiteSpec.self,
        ])

        XCTAssert(result!.hasSucceeded)
    }

    func testAfterSuiteRunsOnceForAsyncSpec() {
        resetAfterSuiteTracking()
        afterSuiteTestingActive = true
        defer { afterSuiteTestingActive = false }

        let result = qck_runSuite([FunctionalTests_AfterSuite_AsyncSpec.self])

        XCTAssertTrue(result?.hasSucceeded ?? false)
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.count, 3)
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.map(\.spec), [0, 0, 0])
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.map(\.config), [0, 0, 0])
        XCTAssertEqual(afterSuiteSpecCallCount, 1)
        XCTAssertEqual(afterSuiteConfigCallCount, 1)
    }

    func testAfterSuiteRunsOnceAcrossMultipleAsyncSpecs() {
        resetAfterSuiteTracking()
        afterSuiteTestingActive = true
        defer { afterSuiteTestingActive = false }

        let result = qck_runSuite([
            FunctionalTests_AfterSuite_MultiAsyncSpecA.self,
            FunctionalTests_AfterSuite_MultiAsyncSpecB.self,
        ])

        XCTAssertTrue(result?.hasSucceeded ?? false)
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.count, 4)
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.map(\.spec), [0, 0, 0, 0])
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.map(\.config), [0, 0, 0, 0])
        XCTAssertEqual(afterSuiteSpecCallCount, 1)
        XCTAssertEqual(afterSuiteConfigCallCount, 1)
    }

    func testAfterSuiteRunsOnceForMixedSyncAndAsyncSpecs() {
        resetAfterSuiteTracking()
        afterSuiteTestingActive = true
        defer { afterSuiteTestingActive = false }

        let result = qck_runSuite([
            FunctionalTests_AfterSuite_MixedSyncFirst_SyncSpec.self,
            FunctionalTests_AfterSuite_MixedSyncFirst_AsyncSpec.self,
        ])

        XCTAssertTrue(result?.hasSucceeded ?? false)
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.count, 4)
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.map(\.spec), [0, 0, 0, 0])
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.map(\.config), [0, 0, 0, 0])
        XCTAssertEqual(afterSuiteSpecCallCount, 1)
        XCTAssertEqual(afterSuiteConfigCallCount, 1)
    }

    func testAfterSuiteRunsOnceForMixedAsyncAndSyncSpecs() {
        resetAfterSuiteTracking()
        afterSuiteTestingActive = true
        defer { afterSuiteTestingActive = false }

        let result = qck_runSuite([
            FunctionalTests_AfterSuite_MixedAsyncFirst_AsyncSpec.self,
            FunctionalTests_AfterSuite_MixedAsyncFirst_SyncSpec.self,
        ])

        XCTAssertTrue(result?.hasSucceeded ?? false)
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.count, 4)
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.map(\.spec), [0, 0, 0, 0])
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.map(\.config), [0, 0, 0, 0])
        XCTAssertEqual(afterSuiteSpecCallCount, 1)
        XCTAssertEqual(afterSuiteConfigCallCount, 1)
    }

    func testAfterSuiteRunsOnceWithPendingAsyncExamples() {
        resetAfterSuiteTracking()
        afterSuiteTestingActive = true
        defer { afterSuiteTestingActive = false }

        let result = qck_runSuite([FunctionalTests_AfterSuite_PendingAsyncSpec.self])

        XCTAssertTrue(result?.hasSucceeded ?? false)
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.count, 2)
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.map(\.spec), [0, 0])
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.map(\.config), [0, 0])
        XCTAssertEqual(afterSuiteSpecCallCount, 1)
        XCTAssertEqual(afterSuiteConfigCallCount, 1)
    }

    func testAfterSuiteRunsOnceWithFocusedAsyncExamples() {
        resetAfterSuiteTracking()
        afterSuiteTestingActive = true
        defer { afterSuiteTestingActive = false }

        let result = qck_runSuite([FunctionalTests_AfterSuite_FocusedAsyncSpec.self])

        XCTAssertTrue(result?.hasSucceeded ?? false)
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.count, 1)
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.map(\.spec), [0])
        XCTAssertEqual(afterSuiteCountsObservedDuringExamples.map(\.config), [0])
        XCTAssertEqual(afterSuiteSpecCallCount, 1)
        XCTAssertEqual(afterSuiteConfigCallCount, 1)
    }
}
