import XCTest
@testable import SheetFlow

@MainActor
final class SheetDetentTests: XCTestCase {
    func testResolvedHeights() {
        let container: CGFloat = 800
        XCTAssertEqual(SheetDetent.small.resolvedHeight(containerHeight: container), 200)
        XCTAssertEqual(SheetDetent.medium.resolvedHeight(containerHeight: container), 400)
        XCTAssertEqual(SheetDetent.large.resolvedHeight(containerHeight: container), 720)
        XCTAssertEqual(SheetDetent.fullScreen.resolvedHeight(containerHeight: container), 800)
        XCTAssertEqual(SheetDetent.fixed(320).resolvedHeight(containerHeight: container), 320)
        XCTAssertEqual(SheetDetent.fraction(0.4).resolvedHeight(containerHeight: container), 320)
    }

    func testIntrinsicCapsToMaxFraction() {
        let height = SheetDetent.intrinsic(maxFraction: 0.5)
            .resolvedHeight(containerHeight: 1000, contentHeight: 800)
        XCTAssertEqual(height, 500)
    }

    func testFractionClamped() {
        XCTAssertEqual(
            SheetDetent.fraction(2).resolvedHeight(containerHeight: 100),
            100
        )
    }
}

@MainActor
final class SnapCalculatorTests: XCTestCase {
    private let calculator = SnapCalculator()

    func testSnapPointsSorted() {
        let points = calculator.snapPoints(
            for: [.large, .small, .medium],
            containerHeight: 800,
            contentHeight: nil
        )
        XCTAssertEqual(points.map(\.detent), [.small, .medium, .large])
    }

    func testNearestSnapOnSlowDrag() {
        let points = calculator.snapPoints(
            for: [.small, .medium, .large],
            containerHeight: 800,
            contentHeight: nil
        )
        let decision = calculator.resolveTarget(
            currentHeight: 400,
            proposedHeight: 430,
            velocity: 40,
            snapPoints: points,
            gesture: .default,
            isDismissible: true
        )
        guard case .snap(let point) = decision else {
            return XCTFail("Expected snap")
        }
        XCTAssertEqual(point.detent, .medium)
    }

    func testFastSwipeDownDismisses() {
        let points = calculator.snapPoints(
            for: [.medium, .large],
            containerHeight: 800,
            contentHeight: nil
        )
        let decision = calculator.resolveTarget(
            currentHeight: 400,
            proposedHeight: 300,
            velocity: 1200,
            snapPoints: points,
            gesture: .default,
            isDismissible: true
        )
        XCTAssertEqual(decision, .dismiss)
    }

    func testRubberBandBelowMinimum() {
        let value = calculator.applyRubberBand(
            height: 100,
            minHeight: 200,
            maxHeight: 700,
            coefficient: 0.55,
            upwardResistance: 0.35
        )
        XCTAssertGreaterThan(value, 100)
        XCTAssertLessThan(value, 200)
    }
}

@MainActor
final class SheetMemoryStoreTests: XCTestCase {
    func testRememberAndRecall() {
        let defaults = UserDefaults(suiteName: "SheetFlowTests.Memory")!
        defaults.removePersistentDomain(forName: "SheetFlowTests.Memory")
        let store = SheetMemoryStore(defaults: defaults)

        store.remember(sheetID: "profile", detent: .large)
        let recalled = store.recalledDetent(
            sheetID: "profile",
            from: [.medium, .large]
        )
        XCTAssertEqual(recalled, .large)
    }

    func testForget() {
        let defaults = UserDefaults(suiteName: "SheetFlowTests.Forget")!
        defaults.removePersistentDomain(forName: "SheetFlowTests.Forget")
        let store = SheetMemoryStore(defaults: defaults)
        store.remember(sheetID: "a", detent: .medium)
        store.forget(sheetID: "a")
        XCTAssertNil(store.recalledDetent(sheetID: "a", from: [.medium]))
    }
}

@MainActor
final class SheetQueueManagerTests: XCTestCase {
    func testFIFOActivation() {
        let queue = SheetQueueManager()
        queue.enqueue(sheetID: "login")
        queue.enqueue(sheetID: "payment")
        XCTAssertEqual(queue.activeSheetID, "login")
        queue.complete(sheetID: "login")
        XCTAssertEqual(queue.activeSheetID, "payment")
    }

    func testPriorityOrdering() {
        let queue = SheetQueueManager()
        queue.enqueue(sheetID: "low", priority: .low)
        queue.enqueue(sheetID: "high", priority: .high)
        XCTAssertEqual(queue.activeSheetID, "low")
        XCTAssertEqual(queue.queue.first?.sheetID, "high")
        queue.complete(sheetID: "low")
        XCTAssertEqual(queue.activeSheetID, "high")
    }

    func testCriticalPreempts() {
        let queue = SheetQueueManager()
        queue.enqueue(sheetID: "normal", priority: .normal)
        queue.enqueue(sheetID: "alert", priority: .critical, preempt: true)
        XCTAssertEqual(queue.activeSheetID, "alert")
    }
}

@MainActor
final class SheetCoordinatorTests: XCTestCase {
    func testPresentSetsDetent() {
        let config = SheetConfiguration(
            sheetID: "coord",
            detents: [.medium, .large],
            initialDetent: .medium,
            remembersPosition: false
        )
        let coordinator = SheetCoordinator(configuration: config)
        let adaptive = PlatformAdaptive(
            horizontalSizeClass: .compact,
            verticalSizeClass: .regular,
            containerSize: CGSize(width: 390, height: 844)
        )
        coordinator.updateContainerHeight(844, adaptive: adaptive)
        coordinator.present()
        XCTAssertEqual(coordinator.state.phase, .presented)
        XCTAssertEqual(coordinator.state.currentDetent, .medium)
        XCTAssertGreaterThan(coordinator.state.presentedHeight, 0)
    }

    func testMorphUpdatesDetent() {
        let config = SheetConfiguration(
            sheetID: "morph",
            detents: [.medium, .large],
            remembersPosition: false
        )
        let coordinator = SheetCoordinator(configuration: config)
        let adaptive = PlatformAdaptive(
            horizontalSizeClass: .compact,
            verticalSizeClass: .regular,
            containerSize: CGSize(width: 390, height: 844)
        )
        coordinator.updateContainerHeight(844, adaptive: adaptive)
        coordinator.present()
        coordinator.morph(to: .large)
        XCTAssertEqual(coordinator.state.currentDetent, .large)
    }
}

@MainActor
final class PlatformAdaptiveTests: XCTestCase {
    func testPadPreferredWidth() {
        let adaptive = PlatformAdaptive(
            horizontalSizeClass: .regular,
            verticalSizeClass: .regular,
            containerSize: CGSize(width: 1024, height: 768)
        )
        XCTAssertTrue(adaptive.isPadLike)
        XCTAssertLessThan(adaptive.preferredSheetMaxWidth, 1024)
    }

    func testLandscapeCompactDetentAdjustment() {
        let adaptive = PlatformAdaptive(
            horizontalSizeClass: .compact,
            verticalSizeClass: .compact,
            containerSize: CGSize(width: 800, height: 360)
        )
        let adjusted = adaptive.adjustedDetents([.small, .medium])
        XCTAssertEqual(adjusted[0], .fraction(0.45))
        XCTAssertEqual(adjusted[1], .fraction(0.7))
    }
}

@MainActor
final class SheetPriorityTests: XCTestCase {
    func testOrdering() {
        XCTAssertLessThan(SheetPriority.low, SheetPriority.normal)
        XCTAssertLessThan(SheetPriority.normal, SheetPriority.high)
        XCTAssertLessThan(SheetPriority.high, SheetPriority.critical)
    }
}
