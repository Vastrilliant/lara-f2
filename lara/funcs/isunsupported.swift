//
//  isunsupported.swift
//  lara
//
//  Created by ruter on 30.03.26.
//

import UIKit
import Darwin

func devicemachine() -> String {
    var sysinfo = utsname()
    uname(&sysinfo)

    let mirror = Mirror(reflecting: sysinfo.machine)
    return mirror.children.reduce("") { identifier, element in
        guard let value = element.value as? Int8, value != 0 else { return identifier }
        return identifier + String(UnicodeScalar(UInt8(value)))
    }
}

func osbuild() -> String {
    var size = 0
    if sysctlbyname("kern.osversion", nil, &size, nil, 0) != 0 || size <= 0 {
        return ""
    }
    var buf = [CChar](repeating: 0, count: size)
    if sysctlbyname("kern.osversion", &buf, &size, nil, 0) != 0 {
        return ""
    }
    return String(cString: buf)
}

func hasmie() -> Bool {
    let machine = devicemachine()
    
    if machine.contains("iPhone18,") {
        return true
    }
    
    return false
}

func isunsupported() -> Bool {
    let v = ProcessInfo.processInfo.operatingSystemVersion
    
    if v.majorVersion < 16 {
        return true
    }
    
    // libkrw research port: iOS 27.0.0 only.
    //   iPhone17,5 (H16/T8140): original 27.0 profile (24A435)
    //   iPhone14,3 (H11/T8110): 27.0 build 24A437 only (static-only profile)
    if v.majorVersion == 27 {
        if v.minorVersion != 0 || v.patchVersion != 0 { return true }
        let machine = devicemachine()
        if machine == "iPhone17,5" {
            // Original profile: no build restriction beyond 27.0.0.
        } else if machine == "iPhone14,3" {
            if osbuild() != "24A437" { return true }
        } else {
            return true
        }
    }
    
    if v.majorVersion > 27 {
        return true
    }
    
    if v.majorVersion == 26 {
        if v.minorVersion > 0 { return true }
        if v.minorVersion == 0 && v.patchVersion > 1 { return true }
    }
    
    if hasmie() {
        return true
    }
    
    if isdebugged() {
        return true
    }
    
    return false
}
