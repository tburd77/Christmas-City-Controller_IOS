//
//  Globals.swift
//  Christmas Light Controller
//
//  Created by Terry Burdett on 12/13/25.
//

import Foundation
import UIKit
import CoreBluetooth


let TEXT_RX_UUID = CBUUID(string: "12345678-1234-1234-1234-1234567890CF")
let DATA_RX_UUID = CBUUID(string: "12345678-1234-1234-1234-1234567890CD")
let TEXT_TX_UUID = CBUUID(string: "12345678-1234-1234-1234-1234567890BB")
let DATA_TX_UUID = CBUUID(string: "12345678-1234-1234-1234-1234567890BA")
let ID_CHAR_UUID = CBUUID(string: "12345678-1234-1234-1234-1234567890CE")
let SERVICE_UUID = CBUUID(string: "12345678-1234-1234-1234-1234567890CA")

var bleSendText = ""

struct BLEDevice {
    let id: String
    var peripheral: CBPeripheral
    var isConnected: Bool
}

struct LedsInfo {
    var interval: UInt32
    var candleBlue: UInt32
    var baseBrightness: UInt8
    var house: UInt8
    var candleRed: Int32
    var candleGreen: Int32
}

let ledsInfoSize = MemoryLayout<LedsInfo>.size  // = 18
var ledsInfo_Array = [LedsInfo]()
var led_Selected = 0

/// Default colour + dimming for Background LEDs, saved on this phone.
/// Set on the Background Color screen (All Gray button).
enum BackgroundDefault {
    private static let store = UserDefaults.standard

    static var red: Int {
        get { store.object(forKey: "bgRed") as? Int ?? 211 }
        set { store.set(newValue, forKey: "bgRed") }
    }
    static var green: Int {
        get { store.object(forKey: "bgGreen") as? Int ?? 211 }
        set { store.set(newValue, forKey: "bgGreen") }
    }
    static var blue: Int {
        get { store.object(forKey: "bgBlue") as? Int ?? 211 }
        set { store.set(newValue, forKey: "bgBlue") }
    }
    /// 1...100 %
    static var dimPercent: Int {
        get { store.object(forKey: "bgDim") as? Int ?? 10 }
        set { store.set(newValue, forKey: "bgDim") }
    }

    /// A colour value after dimming, rounded
    static func scale(_ value: Int, _ percent: Int) -> Int {
        (value * percent + 50) / 100
    }

    /// Values sent to the ESP32 for a Background LED
    static var ledRed: Int32   { Int32(scale(red, dimPercent)) }
    static var ledGreen: Int32 { Int32(scale(green, dimPercent)) }
    static var ledBlue: UInt32 { UInt32(scale(blue, dimPercent)) }
}
