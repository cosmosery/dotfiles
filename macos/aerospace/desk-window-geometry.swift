import AppKit
import ApplicationServices
import Foundation

let options: CGWindowListOption = [.optionOnScreenOnly]
let windows = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] ?? []
let arguments = Array(CommandLine.arguments.dropFirst())

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}

if arguments.first == "restore-minimized" {
    guard arguments.count == 3 else { fail("Expected an app bundle ID and window title.") }
    let applications = NSRunningApplication.runningApplications(withBundleIdentifier: arguments[1])
    if applications.isEmpty { exit(0) }
    guard AXIsProcessTrusted() else { fail("Cannot inspect minimized windows without Accessibility access.") }

    for application in applications {
        let app = AXUIElementCreateApplication(application.processIdentifier)
        AXUIElementSetMessagingTimeout(app, 1)
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(app, kAXWindowsAttribute as CFString, &value) == .success,
              let appWindows = value as? [AXUIElement] else { continue }
        for window in appWindows {
            var minimized: CFTypeRef?
            guard AXUIElementCopyAttributeValue(window, kAXMinimizedAttribute as CFString, &minimized) == .success,
                  minimized as? Bool == true else { continue }
            if !arguments[2].isEmpty {
                var title: CFTypeRef?
                guard AXUIElementCopyAttributeValue(window, kAXTitleAttribute as CFString, &title) == .success,
                      title as? String == arguments[2] else { continue }
            }
            guard AXUIElementSetAttributeValue(window, kAXMinimizedAttribute as CFString, kCFBooleanFalse) == .success
            else { fail("Could not restore the minimized window.") }
            print("restored")
            exit(0)
        }
    }
    exit(0)
}

if arguments.first == "place" {
    guard arguments.count == 7, let id = Int(arguments[1]),
          let window = windows.first(where: { $0[kCGWindowNumber as String] as? Int == id }),
          let pid = window[kCGWindowOwnerPID as String] as? Int32,
          let x = Double(arguments[3]), let y = Double(arguments[4]),
          let width = Double(arguments[5]), let height = Double(arguments[6]) else {
        fail("떠 있는 창을 찾을 수 없어요.")
    }
    guard AXIsProcessTrusted() else { fail("떠 있는 창을 옮기려면 손쉬운 사용 권한이 필요해요.") }

    let app = AXUIElementCreateApplication(pid)
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(app, kAXWindowsAttribute as CFString, &value) == .success,
          let appWindows = value as? [AXUIElement] else { fail("Token Monitor 창 목록을 읽을 수 없어요.") }

    let matches = appWindows.filter { window in
        var title: CFTypeRef?
        return AXUIElementCopyAttributeValue(window, kAXTitleAttribute as CFString, &title) == .success
            && (title as? String) == arguments[2]
    }
    guard matches.count == 1, let target = matches.first else {
        fail("Token Monitor 내역 창을 식별할 수 없어요.")
    }

    var size = CGSize(width: width, height: height)
    var point = CGPoint(x: x, y: y)
    guard let axSize = AXValueCreate(.cgSize, &size), let axPoint = AXValueCreate(.cgPoint, &point) else {
        fail("Token Monitor 내역 창의 좌표를 변환할 수 없어요.")
    }
    let sizeResult = AXUIElementSetAttributeValue(target, kAXSizeAttribute as CFString, axSize)
    guard AXUIElementSetAttributeValue(target, kAXPositionAttribute as CFString, axPoint) == .success else {
        fail("Token Monitor 내역 창의 위치를 설정할 수 없어요.")
    }

    // This utility window can reject resizing even when it already has the desired width.
    let bounds = window[kCGWindowBounds as String] as? [String: NSNumber]
    if sizeResult != .success && bounds?["Width"]?.doubleValue != width {
        fail("Token Monitor 내역 창의 너비를 설정할 수 없어요.")
    }
    exit(0)
}

let requested = Set(arguments.compactMap(Int.init))
var frames: [[Int]] = []
for window in windows {
    guard let id = window[kCGWindowNumber as String] as? Int, requested.contains(id),
          let bounds = window[kCGWindowBounds as String] as? [String: NSNumber],
          let x = bounds["X"], let y = bounds["Y"],
          let width = bounds["Width"], let height = bounds["Height"] else { continue }
    frames.append([id, x.intValue, y.intValue, width.intValue, height.intValue])
}
let data = try JSONSerialization.data(withJSONObject: frames)
print(String(decoding: data, as: UTF8.self))
