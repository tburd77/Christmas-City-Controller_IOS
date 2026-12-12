//
//  BackgroundColor_ViewController.swift
//  Christmas City Controller
//
//  Sets one colour + dimming for ALL Background LEDs, and saves it as the
//  default used whenever an LED is switched to Background.
//

import UIKit

class BackgroundColor_ViewController: UIViewController {

    private let previewView = UIView()
    private let valuesLabel = UILabel()
    private let redSlider = UISlider()
    private let greenSlider = UISlider()
    private let blueSlider = UISlider()
    private let dimSlider = UISlider()
    private let dimLabel = UILabel()
    private let applyButton = UIButton(type: .system)

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Background Color"
        view.backgroundColor = .systemBackground
        buildUI()

        redSlider.value = Float(BackgroundDefault.red)
        greenSlider.value = Float(BackgroundDefault.green)
        blueSlider.value = Float(BackgroundDefault.blue)
        dimSlider.value = Float(BackgroundDefault.dimPercent)
        refresh()
    }

    // MARK: - UI

    private func buildUI() {
        previewView.layer.cornerRadius = 12
        previewView.layer.borderWidth = 1
        previewView.layer.borderColor = UIColor.secondaryLabel.cgColor
        previewView.heightAnchor.constraint(equalToConstant: 100).isActive = true

        valuesLabel.textAlignment = .center
        valuesLabel.textColor = .secondaryLabel

        [redSlider, greenSlider, blueSlider].forEach {
            $0.minimumValue = 0
            $0.maximumValue = 255
        }
        redSlider.tintColor = .systemRed
        greenSlider.tintColor = .systemGreen
        blueSlider.tintColor = .systemBlue

        dimSlider.minimumValue = 1
        dimSlider.maximumValue = 100
        dimSlider.tintColor = .systemYellow
        dimLabel.textAlignment = .center

        [redSlider, greenSlider, blueSlider, dimSlider].forEach {
            $0.addTarget(self, action: #selector(refresh), for: .valueChanged)
        }

        applyButton.setTitle("Apply to All Background LEDs", for: .normal)
        applyButton.titleLabel?.font = .systemFont(ofSize: 20, weight: .semibold)
        applyButton.addTarget(self, action: #selector(applyTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [
            previewView, valuesLabel,
            redSlider, greenSlider, blueSlider,
            dimLabel, dimSlider,
            applyButton
        ])
        stack.axis = .vertical
        stack.spacing = 22
        stack.setCustomSpacing(6, after: dimLabel)
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24)
        ])
    }

    /// Preview shows the colour (hue); the label shows what the LEDs will get after dimming.
    @objc private func refresh() {
        let r = Int(redSlider.value.rounded())
        let g = Int(greenSlider.value.rounded())
        let b = Int(blueSlider.value.rounded())
        let dim = Int(dimSlider.value.rounded())

        previewView.backgroundColor = UIColor(red: CGFloat(r) / 255,
                                              green: CGFloat(g) / 255,
                                              blue: CGFloat(b) / 255,
                                              alpha: 1)
        dimLabel.text = "Brightness \(dim)%"
        valuesLabel.text = "LED value: \(BackgroundDefault.scale(r, dim)), "
            + "\(BackgroundDefault.scale(g, dim)), \(BackgroundDefault.scale(b, dim))"
    }

    // MARK: - Apply

    @objc private func applyTapped() {
        // Save as the default for LEDs switched to Background
        BackgroundDefault.red = Int(redSlider.value.rounded())
        BackgroundDefault.green = Int(greenSlider.value.rounded())
        BackgroundDefault.blue = Int(blueSlider.value.rounded())
        BackgroundDefault.dimPercent = Int(dimSlider.value.rounded())

        // Set every Background LED; House LEDs are not changed
        for i in ledsInfo_Array.indices where ledsInfo_Array[i].house == 0 {
            ledsInfo_Array[i].candleRed = BackgroundDefault.ledRed
            ledsInfo_Array[i].candleGreen = BackgroundDefault.ledGreen
            ledsInfo_Array[i].candleBlue = BackgroundDefault.ledBlue
        }
        // AvailableDevices_ViewController uploads the whole array to the ESP32
        NotificationCenter.default.post(name: Notification.Name(rawValue: "upDateESPArray"), object: nil)
        // stay on this screen so the colour can be adjusted again
    }
}
