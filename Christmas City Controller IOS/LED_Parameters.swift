//
//  LED_Parameters.swift
//  Christmas City Controller
//
//  Created by Terry Burdett on 12/13/25.
//  Screen built in code (the storyboard was lost); same controls and behavior.
//

import UIKit

class LED_Parameters: UIViewController {

    // MARK: - UI

    private let previewView = UIView()
    private let house_Outlet = UISegmentedControl(items: ["Background", "House"])
    private let redSlider_Outlet = UISlider()
    private let greenSlider_Outlet = UISlider()
    private let blueSlider_Outlet = UISlider()
    private let update_Outlet = UIButton(type: .system)

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        if ledsInfo_Array[led_Selected].house == 0 {
            title = "LED  \(led_Selected + 1) Background"
        } else {
            title = "LED  \(led_Selected + 1) House"
        }
        view.backgroundColor = .systemBackground
        buildUI()
        update_Outlet.isEnabled = false
        setupUI()
        updatePreview()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        setupUI()
        updatePreview()
    }

    // MARK: - Actions

    @objc private func house_Action() {
        // Switching a House LED to Background: start from the default background colour
        if house_Outlet.selectedSegmentIndex == 0 && ledsInfo_Array[led_Selected].house == 1 {
            redSlider_Outlet.value = Float(BackgroundDefault.ledRed)
            greenSlider_Outlet.value = Float(BackgroundDefault.ledGreen)
            blueSlider_Outlet.value = Float(BackgroundDefault.ledBlue)
            updatePreview()
        }
        updateSliderState()
        refreshUpdateButton()
    }

    /// Sliders set the colour of a Background LED; House LEDs use the candle flicker.
    private func updateSliderState() {
        let isBackground = house_Outlet.selectedSegmentIndex == 0
        [redSlider_Outlet, greenSlider_Outlet, blueSlider_Outlet].forEach { $0.isEnabled = isBackground }
    }

    private func refreshUpdateButton() {
        let led = ledsInfo_Array[led_Selected]
        let houseChanged = Int(led.house) != house_Outlet.selectedSegmentIndex
        let colorChanged = house_Outlet.selectedSegmentIndex == 0 &&
            (Int32(redSlider_Outlet.value.rounded()) != led.candleRed ||
             Int32(greenSlider_Outlet.value.rounded()) != led.candleGreen ||
             UInt32(blueSlider_Outlet.value.rounded()) != led.candleBlue)
        update_Outlet.isEnabled = houseChanged || colorChanged
    }

    @objc private func upDate() {
        ledsInfo_Array[led_Selected].house = UInt8(house_Outlet.selectedSegmentIndex)
        if house_Outlet.selectedSegmentIndex == 0 {      // Background: save slider colour
            ledsInfo_Array[led_Selected].candleRed   = Int32(redSlider_Outlet.value.rounded())
            ledsInfo_Array[led_Selected].candleGreen = Int32(greenSlider_Outlet.value.rounded())
            ledsInfo_Array[led_Selected].candleBlue  = UInt32(blueSlider_Outlet.value.rounded())
        }
        title = house_Outlet.selectedSegmentIndex == 0
            ? "LED  \(led_Selected + 1) Background"
            : "LED  \(led_Selected + 1) House"
        update_Outlet.isEnabled = false
        setupUI()
        updateArray()
    }

    func updateArray() {
        NotificationCenter.default.post(name: Notification.Name(rawValue: "upDateESPArray"), object: nil)
    }

    @objc private func sliderChanged() {
        updatePreview()
        refreshUpdateButton()
    }

    private func updatePreview() {
        previewView.backgroundColor = UIColor(
            red: CGFloat(redSlider_Outlet.value) / 255,
            green: CGFloat(greenSlider_Outlet.value) / 255,
            blue: CGFloat(blueSlider_Outlet.value) / 255,
            alpha: 1
        )
    }
}

private extension LED_Parameters {

    func buildUI() {
        previewView.layer.cornerRadius = 12
        previewView.layer.borderWidth = 1
        previewView.layer.borderColor = UIColor.secondaryLabel.cgColor
        previewView.heightAnchor.constraint(equalToConstant: 120).isActive = true

        house_Outlet.addTarget(self, action: #selector(house_Action), for: .valueChanged)

        [redSlider_Outlet, greenSlider_Outlet, blueSlider_Outlet].forEach {
            $0.minimumValue = 0
            $0.maximumValue = 255
            $0.addTarget(self, action: #selector(sliderChanged), for: .valueChanged)
        }
        redSlider_Outlet.tintColor = .systemRed
        greenSlider_Outlet.tintColor = .systemGreen
        blueSlider_Outlet.tintColor = .systemBlue

        update_Outlet.setTitle("Update", for: .normal)
        update_Outlet.titleLabel?.font = .systemFont(ofSize: 22, weight: .semibold)
        update_Outlet.addTarget(self, action: #selector(upDate), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [
            previewView, house_Outlet,
            redSlider_Outlet, greenSlider_Outlet, blueSlider_Outlet,
            update_Outlet
        ])
        stack.axis = .vertical
        stack.spacing = 24
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24)
        ])
    }

    func setupUI() {
        redSlider_Outlet.value = Float(ledsInfo_Array[led_Selected].candleRed)
        greenSlider_Outlet.value = Float(ledsInfo_Array[led_Selected].candleGreen)
        blueSlider_Outlet.value = Float(ledsInfo_Array[led_Selected].candleBlue)
        house_Outlet.selectedSegmentIndex = ledsInfo_Array[led_Selected].house == 1 ? 1 : 0
        updateSliderState()
    }
}
