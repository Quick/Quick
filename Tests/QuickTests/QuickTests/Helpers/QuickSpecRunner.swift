import Foundation
import XCTest
@testable import Quick

#if !canImport(Darwin)
protocol TestCaseProvider: XCTestCase {
    static var allTests: [(String, (Self) -> () throws -> Void)] { get }
}

extension QuickSpec: TestCaseProvider {}
extension AsyncSpec: TestCaseProvider {}

// Based on https://github.com/apple/swift-corelibs-xctest/blob/51afda0bc782b2d6a2f00fbdca58943faf6ccecd/Sources/XCTest/Private/XCTestCaseSuite.swift#L14-L42
private final class TestCaseSuite<T: TestCaseProvider>: XCTestSuite {
    let specClass: T.Type

    init(specClass: T.Type) {
        self.specClass = specClass
        super.init(name: String(describing: specClass))

        for (testName, testClosure) in specClass.allTests {
            let testCase = specClass.init(name: testName, testClosure: { testCase in
                // swiftlint:disable:next force_cast
                try testClosure(testCase as! T)()
            })
            addTest(testCase)
        }
    }

    override func setUp() {
        specClass.setUp()
    }

    override func tearDown() {
        specClass.tearDown()
    }
}
#endif

/**
 Runs an XCTestSuite instance containing only the given QuickSpec subclass.
 Use this to run QuickSpec subclasses from within a set of unit tests.

 Due to implicit dependencies in _XCTFailureHandler, this function raises an
 exception when used in Swift to run a failing test case.

 @param specClass The class of the spec to be run.
 @return An XCTestRun instance that contains information such as the number of failures, etc.
 */
@discardableResult
func qck_runSpec(_ specClass: QuickSpec.Type) -> XCTestRun? {
    return qck_runSpecs([specClass])
}

/**
 Runs an XCTestSuite instance containing only the given QuickSpec subclass.
 Use this to run QuickSpec subclasses from within a set of unit tests.

 Due to implicit dependencies in _XCTFailureHandler, this function raises an
 exception when used in Swift to run a failing test case.

 @param specClass The class of the spec to be run.
 @return An XCTestRun instance that contains information such as the number of failures, etc.
 */
@discardableResult
func qck_runSpec(_ specClass: AsyncSpec.Type) -> XCTestRun? {
    qck_runSpecs([specClass])
}

/**
 Runs an XCTestSuite instance containing the given QuickSpec subclasses, in the order provided.
 See the documentation for `qck_runSpec` for more details.

 @param specClasses An array of QuickSpec classes, in the order they should be run.
 @return An XCTestRun instance that contains information such as the number of failures, etc.
 */
@discardableResult
func qck_runSpecs(_ specClasses: [QuickSpec.Type]) -> XCTestRun? {
    return World.anotherWorld { world -> XCTestRun? in
        QuickConfiguration.configureSubclassesIfNeeded(world: world)

        world.isRunningAdditionalSuites = true
        defer { world.isRunningAdditionalSuites = false }

        #if !SWIFT_PACKAGE
        // Gather examples first
        specClasses.forEach { specClass in
            // This relies on `_QuickSpecInternal`.
            (specClass as AnyClass).buildExamplesIfNeeded()
        }
        #endif

        let suite = XCTestSuite(name: "MySpecs")
        for specClass in specClasses {
            #if canImport(Darwin)
            let test = specClass.defaultTestSuite
            #else
            let test = TestCaseSuite(specClass: specClass)
            #endif
            suite.addTest(test)
        }

        let result: XCTestRun? = XCTestObservationCenter.shared.qck_suspendObservation {
            suite.run()
            return suite.testRun
        }
        return result
    }
}

/**
 Runs an XCTestSuite instance containing the given AsyncSpec subclasses, in the order provided.
 See the documentation for `qck_runSpec` for more details.

 @param specClasses An array of AsyncSpec classes, in the order they should be run.
 @return An XCTestRun instance that contains information such as the number of failures, etc.
 */
@discardableResult
func qck_runSpecs(_ specClasses: [AsyncSpec.Type]) -> XCTestRun? {
    return AsyncWorld.anotherWorld { world -> XCTestRun? in
        world.isRunningAdditionalSuites = true
        defer { world.isRunningAdditionalSuites = false }

        #if !SWIFT_PACKAGE
        // Gather examples first
        specClasses.forEach { specClass in
            // This relies on `_QuickSpecInternal`.
            (specClass as AnyClass).buildExamplesIfNeeded()
        }
        #endif

        let suite = XCTestSuite(name: "MySpecs")
        for specClass in specClasses {
            #if canImport(Darwin)
            let test = specClass.defaultTestSuite
            #else
            let test = TestCaseSuite(specClass: specClass)
            #endif
            suite.addTest(test)
        }

        let result: XCTestRun? = XCTestObservationCenter.shared.qck_suspendObservation {
            suite.run()
            return suite.testRun
        }
        return result
    }
}

/**
 Runs an XCTestSuite containing the given QuickSpec and/or AsyncSpec subclasses in an isolated
 World and AsyncWorld with suite hooks (including `afterSuite`) enabled.
 */
@discardableResult
func qck_runSuite(_ specClasses: [XCTestCase.Type]) -> XCTestRun? {
    return AsyncWorld.anotherWorld { _ -> XCTestRun? in
        QuickConfiguration.configureSubclassesIfNeeded(world: World.sharedWorld)

        #if !SWIFT_PACKAGE
        specClasses.forEach { specClass in
            (specClass as AnyClass).buildExamplesIfNeeded()
        }
        #endif

        let suite = XCTestSuite(name: "MySpecs")
        for specClass in specClasses {
            #if canImport(Darwin)
            let test = specClass.defaultTestSuite
            #else
            if let syncSpec = specClass as? QuickSpec.Type {
                suite.addTest(TestCaseSuite(specClass: syncSpec))
            } else if let asyncSpec = specClass as? AsyncSpec.Type {
                suite.addTest(TestCaseSuite(specClass: asyncSpec))
            }
            #endif
            #if canImport(Darwin)
            suite.addTest(test)
            #endif
        }

        let result: XCTestRun? = XCTestObservationCenter.shared.qck_suspendObservation {
            suite.run()
            return suite.testRun
        }
        return result
    }
}

#if canImport(Darwin) && !SWIFT_PACKAGE
@objc(QCKSpecRunner)
@objcMembers
class QuickSpecRunner: NSObject {
    static func runSpec(_ specClass: QuickSpec.Type) -> XCTestRun? {
        return qck_runSpec(specClass)
    }

    static func runSpecs(_ specClasses: [QuickSpec.Type]) -> XCTestRun? {
        return qck_runSpecs(specClasses)
    }
}
#endif
