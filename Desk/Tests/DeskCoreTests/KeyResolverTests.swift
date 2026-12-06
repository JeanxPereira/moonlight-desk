import XCTest
@testable import DeskCore

final class KeyResolverTests: XCTestCase {
    private let r = KeyResolver(hostLayout: .abnt2)

    /// Each modifier tapped once, far apart in time: all one-shot.
    private func st(_ mods: Modifier...) -> ModifierState {
        var s = ModifierState()
        var t = 0.0
        for m in mods {
            s.tap(m, at: t)
            t += 10
        }
        return s
    }

    private func down(_ code: Int16, _ mods: UInt8) -> OutputEvent { .key(code: code, down: true, modifiers: mods) }
    private func up(_ code: Int16, _ mods: UInt8) -> OutputEvent { .key(code: code, down: false, modifiers: mods) }

    func testPlainCharIsText() {
        XCTAssertEqual(r.resolve(.char("a"), state: st()), [.text("a")])
    }

    func testShiftCharIsUppercaseText() {
        XCTAssertEqual(r.resolve(.char("a"), state: st(.shift)), [.text("A")])
    }

    func testAccentedCharIsText() {
        XCTAssertEqual(r.resolve(.char("ç"), state: st()), [.text("ç")])
    }

    func testSpaceIsText() {
        XCTAssertEqual(r.resolve(.char(" "), state: st()), [.text(" ")])
    }

    func testCtrlC() {
        XCTAssertEqual(r.resolve(.char("c"), state: st(.ctrl)), [
            down(0xA2, 0x02), down(0x43, 0x02), up(0x43, 0x02), up(0xA2, 0),
        ])
    }

    func testCtrlShiftLetterUsesVirtualKeyWithShift() {
        XCTAssertEqual(r.resolve(.char("t"), state: st(.ctrl, .shift)), [
            down(0xA2, 0x02), down(0xA0, 0x03), down(0x54, 0x03), up(0x54, 0x03), up(0xA0, 0x02), up(0xA2, 0),
        ])
    }

    func testWinDigit() {
        XCTAssertEqual(r.resolve(.char("1"), state: st(.win)), [
            down(0x5B, 0x08), down(0x31, 0x08), up(0x31, 0x08), up(0x5B, 0),
        ])
    }

    func testCtrlAltOrder() {
        XCTAssertEqual(r.resolve(.char("a"), state: st(.alt, .ctrl)), [
            down(0xA2, 0x02), down(0xA4, 0x06), down(0x41, 0x06), up(0x41, 0x06), up(0xA4, 0x02), up(0xA2, 0),
        ])
    }

    func testCtrlShiftEsc() {
        XCTAssertEqual(r.resolve(.key(.esc), state: st(.ctrl, .shift)), [
            down(0xA2, 0x02), down(0xA0, 0x03), down(0x1B, 0x03), up(0x1B, 0x03), up(0xA0, 0x02), up(0xA2, 0),
        ])
    }

    func testShiftTab() {
        XCTAssertEqual(r.resolve(.key(.tab), state: st(.shift)), [
            down(0xA0, 0x01), down(0x09, 0x01), up(0x09, 0x01), up(0xA0, 0),
        ])
    }

    func testPlainEnter() {
        XCTAssertEqual(r.resolve(.key(.enter), state: st()), [down(0x0D, 0), up(0x0D, 0)])
    }

    func testCtrlSlashDependsOnLayout() {
        func code(_ layout: HostLayout) -> Int16? {
            let events = KeyResolver(hostLayout: layout).resolve(.char("/"), state: st(.ctrl))
            guard events.count == 4, case let .key(c, true, _) = events[1] else { return nil }
            return c
        }
        XCTAssertEqual(code(.abnt2), 0xC1)
        XCTAssertEqual(code(.us), 0xBF)
    }

    func testCtrlBracketDependsOnLayout() {
        func code(_ layout: HostLayout) -> Int16? {
            let events = KeyResolver(hostLayout: layout).resolve(.char("["), state: st(.ctrl))
            guard events.count == 4, case let .key(c, true, _) = events[1] else { return nil }
            return c
        }
        XCTAssertEqual(code(.abnt2), 0xDD)
        XCTAssertEqual(code(.us), 0xDB)
    }

    func testModifiedSymbolWithoutVirtualKeyFallsBackToText() {
        XCTAssertEqual(r.resolve(.char("{"), state: st(.ctrl)), [.text("{")])
    }

    func testCtrlAltDel() {
        let expected = [down(0xA2, 0x02), down(0xA4, 0x06), down(0x2E, 0x06), up(0x2E, 0x06), up(0xA4, 0x02), up(0xA2, 0)]
        XCTAssertEqual(r.resolve(.ctrlAltDel, state: st()), expected)
        XCTAssertEqual(r.resolve(.ctrlAltDel, state: st(.shift, .win)), expected)
    }

    func testFnIsNeverSent() {
        XCTAssertEqual(r.resolve(.key(.f5), state: st(.fn)), [down(0x74, 0), up(0x74, 0)])
        XCTAssertEqual(r.resolve(.char("a"), state: st(.fn)), [.text("a")])
    }

    func testModifierAndLayerToggleSendNothing() {
        XCTAssertEqual(r.resolve(.modifier(.ctrl), state: st()), [])
        XCTAssertEqual(r.resolve(.layerToggle, state: st(.ctrl)), [])
    }

    func testLockedModifierBehavesLikeOneShot() {
        var s = ModifierState()
        s.tap(.ctrl, at: 0)
        s.tap(.ctrl, at: 0.1)
        XCTAssertEqual(r.resolve(.char("c"), state: s), r.resolve(.char("c"), state: st(.ctrl)))
    }

    /// Every key down has a matching key up, in every layout, mode, layer and modifier combination.
    func testEveryKeyInEveryStateIsBalanced() {
        let mods: [Modifier] = [.shift, .ctrl, .alt, .win, .fn]
        for layout in [HostLayout.abnt2, .us] {
            let resolver = KeyResolver(hostLayout: layout)
            for mode in [KeyboardMode.full, .split] {
                for layer in [KeyboardLayer.letters, .symbols, .fn] {
                    let specs = KeyboardLayouts.panels(mode: mode, layer: layer).flatMap { $0.rows.flatMap { $0 } }
                    for spec in specs {
                        for mask in 0..<32 {
                            var s = ModifierState()
                            for (i, m) in mods.enumerated() where mask & (1 << i) != 0 {
                                s.tap(m, at: Double(i) * 10)
                                if i % 2 == 0 { s.tap(m, at: Double(i) * 10 + 0.1) }
                            }
                            var held: [Int16] = []
                            for event in resolver.resolve(spec.action, state: s) {
                                guard case let .key(code, isDown, _) = event else { continue }
                                if isDown {
                                    held.append(code)
                                } else {
                                    XCTAssertEqual(held.popLast(), code, "\(spec.label) mask \(mask)")
                                }
                            }
                            XCTAssertTrue(held.isEmpty, "\(spec.label) mask \(mask) left \(held)")
                        }
                    }
                }
            }
        }
    }
}
