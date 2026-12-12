//
//  LEDTest_ViewController.swift
//  Christmas City Controller
//
//  Steps through every LED: lights the current one on the ESP32 ("test N"),
//  lets you mark it House or Background, then saves the whole array back.
//

import UIKit
import CoreBluetooth

class LEDTest_ViewController: UIViewController {

    private var index = 0
    private var autoTimer: Timer?

    private let ledLabel = UILabel()
    private let typeControl = UISegmentedControl(items: ["Background", "House"])
    private let prevButton = UIButton(type: .system)
    private let nextButton = UIButton(type: .system)
    private let autoButton = UIButton(type: .system)
    private let saveButton = UIButton(type: .system)

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Test LEDs"
        view.backgroundColor = .systemBackground
        index = min(led_Selected, max(ledsInfo_Array.count - 1, 0))
        buildUI()
        showLED()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopAuto()
        sendText("test stop")          // put the LED back to normal on the ESP32
    }

    // MARK: - UI

    private func buildUI() {
        ledLabel.font = .systemFont(ofSize: 34, weight: .bold)
        ledLabel.textAlignment = .center

        typeControl.addTarget(self, action: #selector(typeChanged), for: .valueChanged)

        prevButton.setTitle("◀︎ Prev", for: .normal)
        nextButton.setTitle("Next ▶︎", for: .normal)
        autoButton.setTitle("Auto Run", for: .normal)
        saveButton.setTitle("Save to ESP32", for: .normal)
        [prevButton, nextButton, autoButton, saveButton].forEach {
            $0.titleLabel?.font = .systemFont(ofSize: 22, weight: .semibold)
        }
        saveButton.isEnabled = false

        prevButton.addTarget(self, action: #selector(prevTapped), for: .touchUpInside)
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
        autoButton.addTarget(self, action: #selector(autoTapped), for: .touchUpInside)
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)

        let hint = UILabel()
        hint.text = "The LED being tested is lit red."
        hint.textColor = .secondaryLabel
        hint.textAlignment = .center

        let navRow = UIStackView(arrangedSubviews: [prevButton, nextButton])
        navRow.axis = .horizontal
        navRow.distribution = .fillEqually

        let stack = UIStackView(arrangedSubviews: [ledLabel, hint, typeControl, navRow, autoButton, saveButton])
        stack.axis = .vertical
        stack.spacing = 28
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40)
        ])
    }

    private func showLED() {
        guard !ledsInfo_Array.isEmpty else {
            ledLabel.text = "No LED data"
            [typeControl, prevButton, nextButton, autoButton].forEach { $0.isEnabled = false }
            return
        }
        ledLabel.text = "LED \(index + 1) of \(ledsInfo_Array.count)"
        typeControl.selectedSegmentIndex = ledsInfo_Array[index].house == 1 ? 1 : 0
        prevButton.isEnabled = index > 0
        nextButton.isEnabled = index < ledsInfo_Array.count - 1
        sendText("test \(index)")     // ESP32 lights this LED red
    }

    // MARK: - Actions

    @objc private func typeChanged() {
        // House -> Background: give it the default background colour
        if typeControl.selectedSegmentIndex == 0 && ledsInfo_Array[index].house == 1 {
            ledsInfo_Array[index].candleRed = BackgroundDefault.ledRed
            ledsInfo_Array[index].candleGreen = BackgroundDefault.ledGreen
            ledsInfo_Array[index].candleBlue = BackgroundDefault.ledBlue
        }
        ledsInfo_Array[index].house = UInt8(typeControl.selectedSegmentIndex)
        saveButton.isEnabled = true
    }

    @objc private func prevTapped() {
        guard index > 0 else { return }
        index -= 1
        showLED()
    }

    @objc private func nextTapped() {
        guard index < ledsInfo_Array.count - 1 else { stopAuto(); return }
        index += 1
        showLED()
    }

    @objc private func autoTapped() {
        if autoTimer != nil {
            stopAuto()
        } else {
            autoButton.setTitle("Pause", for: .normal)
            autoTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
                self?.nextTapped()
            }
        }
    }

    private func stopAuto() {
        autoTimer?.invalidate()
        autoTimer = nil
        autoButton.setTitle("Auto Run", for: .normal)
    }

    @objc private func saveTapped() {
        stopAuto()
        sendText("test stop")
        // AvailableDevices_ViewController uploads the whole ledsInfo_Array
        NotificationCenter.default.post(name: Notification.Name(rawValue: "upDateESPArray"), object: nil)
        saveButton.isEnabled = false
    }

    // MARK: - BLE

    private func sendText(_ message: String) {
        guard let textRxChar = textRxChar,
              let peripheral = connectedPeripheral else { return }
        print("➡️ TEXT:", message)
        let data = message.data(using: .utf8)!
        peripheral.writeValue(data, for: textRxChar, type: .withResponse)
    }
}
