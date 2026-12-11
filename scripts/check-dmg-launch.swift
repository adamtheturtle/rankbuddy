//
//  check-dmg-launch.swift
//  rankbuddy-macos
//

import AppKit

/// Run a fresh process so an already-running installation cannot satisfy the check.
let bundle = Bundle(path: CommandLine.arguments[1])
guard let executable = bundle?.executableURL else {
    throw CocoaError(.executableNotLoadable)
}

let process = Process()
process.executableURL = executable
process.environment = ["RANKBUDDY_DEMO": "1", "HOME": NSHomeDirectory()]
try process.run()
defer {
    if process.isRunning {
        process.terminate()
        let deadline = Date().addingTimeInterval(5)
        while process.isRunning, Date() < deadline {
            Thread.sleep(forTimeInterval: 0.1)
        }
        if process.isRunning {
            kill(process.processIdentifier, SIGKILL)
        }
    }
    process.waitUntilExit()
}

let deadline = Date().addingTimeInterval(30)
while process.isRunning, Date() < deadline {
    if NSRunningApplication(processIdentifier: process.processIdentifier)?.isFinishedLaunching == true {
        break
    }
    RunLoop.current.run(until: Date().addingTimeInterval(0.1))
}

guard process.isRunning,
      NSRunningApplication(processIdentifier: process.processIdentifier)?.isFinishedLaunching == true
else {
    throw CocoaError(.executableLoad)
}
