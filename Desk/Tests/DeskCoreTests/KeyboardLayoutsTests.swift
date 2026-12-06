import XCTest
@testable import DeskCore

final class KeyboardLayoutsTests: XCTestCase {
    private let modes: [KeyboardMode] = [.full, .split]
    private let layers: [KeyboardLayer] = [.letters, .symbols, .fn]

    private func actions(_ panels: [PanelLayout]) -> [KeyAction] {
        panels.flatMap { $0.rows.flatMap { $0 } }.map(\.action)
    }

    func testFullHasOnePanelWithStick() {
        let p = KeyboardLayouts.panels(mode: .full, layer: .letters)
        XCTAssertEqual(p.count, 1)
        XCTAssertEqual(p[0].side, .full)
        XCTAssertTrue(p[0].hasStick)
    }

    func testSplitHasLeftAndRightStickOnRight() {
        let p = KeyboardLayouts.panels(mode: .split, layer: .letters)
        XCTAssertEqual(p.map(\.side), [.left, .right])
        XCTAssertFalse(p[0].hasStick)
        XCTAssertTrue(p[1].hasStick)
    }

    func testLettersLayerHasDesktopRowInBothModes() {
        for mode in modes {
            let a = actions(KeyboardLayouts.panels(mode: mode, layer: .letters))
            let needed: [KeyAction] = [
                .key(.esc), .key(.tab), .modifier(.ctrl), .modifier(.alt), .modifier(.win),
                .modifier(.fn), .modifier(.shift), .ctrlAltDel, .key(.backspace), .key(.enter),
                .char(" "), .layerToggle,
            ]
            for need in needed {
                XCTAssertTrue(a.contains(need), "\(mode) missing \(need)")
            }
            for c in "abcdefghijklmnopqrstuvwxyz" {
                XCTAssertTrue(a.contains(.char(String(c))), "\(mode) missing \(c)")
            }
        }
    }

    func testSymbolsLayerHasDigitsAndProgrammingSymbols() {
        for mode in modes {
            let a = actions(KeyboardLayouts.panels(mode: mode, layer: .symbols))
            for c in "1234567890/\\|-_=+[]{}()<>;:'\"`~@#$%&*" {
                XCTAssertTrue(a.contains(.char(String(c))), "\(mode) missing \(c)")
            }
            for need: KeyAction in [.layerToggle, .key(.backspace), .key(.enter), .char(" "), .key(.esc), .key(.tab), .modifier(.ctrl)] {
                XCTAssertTrue(a.contains(need), "\(mode) missing \(need)")
            }
        }
    }

    func testFnLayerHasFunctionKeys() {
        for mode in modes {
            let a = actions(KeyboardLayouts.panels(mode: mode, layer: .fn))
            let keys: [VirtualKey] = [.f1, .f2, .f3, .f4, .f5, .f6, .f7, .f8, .f9, .f10, .f11, .f12, .insert, .delete, .printScreen]
            for k in keys {
                XCTAssertTrue(a.contains(.key(k)), "\(mode) missing \(k)")
            }
            XCTAssertTrue(a.contains(.modifier(.fn)), "\(mode) cannot leave fn layer")
            XCTAssertTrue(a.contains(.modifier(.ctrl)))
        }
    }

    func testSplitRowsFitMinimumTarget() {
        for layer in layers {
            let panels = KeyboardLayouts.panels(mode: .split, layer: layer)
            for panel in panels {
                XCTAssertLessThanOrEqual(panel.rows.count, 6, "\(layer)")
                for row in panel.rows {
                    XCTAssertLessThanOrEqual(row.reduce(0) { $0 + $1.weight }, 6.5, "\(layer) \(row.map(\.label))")
                }
            }
        }
    }

    func testNoEmptyRowsAndPositiveWeights() {
        for mode in modes {
            for layer in layers {
                for panel in KeyboardLayouts.panels(mode: mode, layer: layer) {
                    XCTAssertFalse(panel.rows.isEmpty)
                    for row in panel.rows {
                        XCTAssertFalse(row.isEmpty)
                        for key in row {
                            XCTAssertGreaterThan(key.weight, 0)
                            XCTAssertTrue(!key.label.isEmpty || key.symbol != nil)
                        }
                    }
                }
            }
        }
    }

    func testNoDuplicateCharKeysWithinALayer() {
        for mode in modes {
            for layer in layers {
                let chars = actions(KeyboardLayouts.panels(mode: mode, layer: layer)).compactMap { a -> String? in
                    if case let .char(c) = a { return c }
                    return nil
                }
                XCTAssertEqual(chars.count, Set(chars).count, "\(mode) \(layer)")
            }
        }
    }

    func testVirtualKeyCodes() {
        XCTAssertEqual(VirtualKey.f1.rawValue, 0x70)
        XCTAssertEqual(VirtualKey.f12.rawValue, 0x7B)
        XCTAssertEqual(VirtualKey.lCtrl.rawValue, 0xA2)
        XCTAssertEqual(VirtualKey.delete.rawValue, 0x2E)
    }
}
