import CoreGraphics
import Testing
@testable import HiTechCloudMail

@MainActor
struct PhoneLayoutTests {
    // MARK: Compose button

    @Test func composeShowsItsWordAtTheTopAndScrollingUp() {
        #expect(!ComposeButtonScroll.isExtended(from: 0, to: 1))
        #expect(!ComposeButtonScroll.isExtended(from: 4, to: 5))
        #expect(ComposeButtonScroll.isExtended(from: 5, to: 4))
        #expect(ComposeButtonScroll.isExtended(from: 1, to: 0))
    }

    @Test func bouncingPastEitherEndIsNotScrolling() {
        #expect(ComposeButtonScroll.step(offset: -60, most: 900) == 0)
        #expect(ComposeButtonScroll.step(offset: 960, most: 900) == ComposeButtonScroll.step(offset: 900, most: 900))
        // A list shorter than the screen.
        #expect(ComposeButtonScroll.step(offset: 40, most: -200) == 0)
    }

    // MARK: Drawer

    @Test func drawerGoesTheWayTheFingerDid() {
        #expect(PhoneDrawerState.opens(wasOpen: false, progress: 0.5, velocity: 0))
        #expect(!PhoneDrawerState.opens(wasOpen: false, progress: 0.2, velocity: 0))
        #expect(!PhoneDrawerState.opens(wasOpen: true, progress: 0.5, velocity: 0))
        #expect(PhoneDrawerState.opens(wasOpen: true, progress: 0.8, velocity: 0))
        // A flick wins over how far it got.
        #expect(PhoneDrawerState.opens(wasOpen: false, progress: 0.1, velocity: 900))
        #expect(!PhoneDrawerState.opens(wasOpen: true, progress: 0.9, velocity: -900))
    }

    @Test func drawerFollowsTheFingerNoFurtherThanOpen() {
        let drawer = PhoneDrawerState()
        #expect(!drawer.isShown)
        drawer.drag(by: 0)
        #expect(drawer.offset == -drawer.width)
        drawer.drag(by: drawer.width + 80)
        #expect(drawer.offset == 0)
        #expect(!drawer.isOpen)
        drawer.release(velocity: 0)
        #expect(drawer.isOpen)
        drawer.drag(by: 50)
        #expect(drawer.offset == 0)
        drawer.cancel()
        #expect(drawer.isOpen)
        drawer.drag(by: -drawer.width)
        drawer.release(velocity: 0)
        #expect(!drawer.isShown)
    }
}
