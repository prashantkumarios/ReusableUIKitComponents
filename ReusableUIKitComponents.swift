//
//  ReusableUIKitComponents.swift
//  ReusableUIKitComponents
//
//  A single-file UIKit starter library for iOS 15+.
//  Add this file to an iOS app target or place it in a Swift Package target.
//
//  Notes:
//  - UIKit only; no third-party dependencies.
//  - All views are programmatic and support Auto Layout.
//  - Permission prompts must be initiated by the host app at an appropriate time.
//  - Image picking is presented by a UIViewController.
//  - NetworkMonitor uses Network.framework.
//  - Review privacy descriptions (Info.plist) before requesting protected resources.
//

import UIKit
import PhotosUI
import Photos
import AVFoundation
import CoreLocation
import UserNotifications
import Network

// MARK: - 1. Shared helpers

public enum UIKitKit {
    public static func pin(_ child: UIView, to parent: UIView, insets: UIEdgeInsets = .zero) {
        child.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: parent.topAnchor, constant: insets.top),
            child.leadingAnchor.constraint(equalTo: parent.leadingAnchor, constant: insets.left),
            child.trailingAnchor.constraint(equalTo: parent.trailingAnchor, constant: -insets.right),
            child.bottomAnchor.constraint(equalTo: parent.bottomAnchor, constant: -insets.bottom)
        ])
    }

    public static func rounded(_ view: UIView, radius: CGFloat = 12) {
        view.layer.cornerRadius = radius
        view.layer.masksToBounds = true
    }
}

public extension UIView {
    func addAndPin(_ child: UIView, insets: UIEdgeInsets = .zero) {
        addSubview(child)
        UIKitKit.pin(child, to: self, insets: insets)
    }
}

public extension UIColor {
    static var appPrimary: UIColor { .systemBlue }
    static var appSurface: UIColor { .secondarySystemBackground }
}

// MARK: - 2. App Button

public enum AppButtonStyle {
    case primary, secondary, outline, destructive
}

public final class AppButton: UIButton {
    public var style: AppButtonStyle = .primary { didSet { applyStyle() } }
    public var contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 18, bottom: 12, trailing: 18) {
        didSet { configuration?.contentInsets = contentInsets }
    }

    public init(title: String, style: AppButtonStyle = .primary) {
        super.init(frame: .zero)
        self.style = style
        setTitle(title, for: .normal)
        titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        layer.cornerRadius = 10
        configuration = .plain()
        configuration?.contentInsets = contentInsets
        applyStyle()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func applyStyle() {
        switch style {
        case .primary:
            backgroundColor = .appPrimary
            setTitleColor(.white, for: .normal)
            layer.borderWidth = 0
        case .secondary:
            backgroundColor = .tertiarySystemFill
            setTitleColor(.label, for: .normal)
            layer.borderWidth = 0
        case .outline:
            backgroundColor = .clear
            setTitleColor(.appPrimary, for: .normal)
            layer.borderWidth = 1
            layer.borderColor = UIColor.appPrimary.cgColor
        case .destructive:
            backgroundColor = .systemRed
            setTitleColor(.white, for: .normal)
            layer.borderWidth = 0
        }
    }

    public func setLoading(_ loading: Bool, title: String = "Please wait…") {
        isEnabled = !loading
        if loading {
            setTitle(title, for: .normal)
            accessibilityLabel = title
        }
    }
}

// MARK: - 3. App Text Field

public class AppTextField: UITextField {
    public var errorMessage: String? { didSet { updateErrorState() } }
    private let errorLabel = UILabel()

    public init(placeholder: String, keyboardType: UIKeyboardType = .default) {
        super.init(frame: .zero)
        self.placeholder = placeholder
        self.keyboardType = keyboardType
        borderStyle = .none
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 10
        layer.borderWidth = 1
        layer.borderColor = UIColor.separator.cgColor
        leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 1))
        leftViewMode = .always
        heightAnchor.constraint(greaterThanOrEqualToConstant: 48).isActive = true
        font = .systemFont(ofSize: 16)
        errorLabel.font = .systemFont(ofSize: 12)
        errorLabel.textColor = .systemRed
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    public func attachErrorLabel(to container: UIView) {
        container.addSubview(errorLabel)
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            errorLabel.topAnchor.constraint(equalTo: bottomAnchor, constant: 4),
            errorLabel.leadingAnchor.constraint(equalTo: leadingAnchor),
            errorLabel.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
    }

    private func updateErrorState() {
        errorLabel.text = errorMessage
        errorLabel.isHidden = errorMessage == nil
        layer.borderColor = (errorMessage == nil ? UIColor.separator : UIColor.systemRed).cgColor
    }
}

// MARK: - 4. App Text View

public final class AppTextView: UITextView {
    public var placeholderText: String = "" { didSet { placeholderLabel.text = placeholderText } }
    public var maximumCharacterCount: Int?
    private let placeholderLabel = UILabel()
    private let countLabel = UILabel()

    public init(placeholder: String, maxCharacters: Int? = nil) {
        self.placeholderText = placeholder
        self.maximumCharacterCount = maxCharacters
        super.init(frame: .zero, textContainer: nil)
        font = .systemFont(ofSize: 16)
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 10
        textContainerInset = UIEdgeInsets(top: 12, left: 8, bottom: 24, right: 8)
        placeholderLabel.text = placeholder
        placeholderLabel.textColor = .placeholderText
        placeholderLabel.font = font
        placeholderLabel.numberOfLines = 1
        addSubview(placeholderLabel)
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            placeholderLabel.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            placeholderLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 13)
        ])
        countLabel.font = .systemFont(ofSize: 11)
        countLabel.textColor = .secondaryLabel
        addSubview(countLabel)
        countLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            countLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            countLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -5)
        ])
        delegate = self
        updateDecorations()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func updateDecorations() {
        placeholderLabel.isHidden = !text.isEmpty
        countLabel.text = maximumCharacterCount.map { "\(text.count)/\($0)" }
    }
}

extension AppTextView: UITextViewDelegate {
    public func textViewDidChange(_ textView: UITextView) {
        if let limit = maximumCharacterCount, text.count > limit {
            text = String(text.prefix(limit))
        }
        updateDecorations()
    }
}

// MARK: - 5. Checkbox

public final class AppCheckbox: UIControl {
    public private(set) var isChecked = false { didSet { updateAppearance() } }
    private let imageView = UIImageView()
    private let titleLabel = UILabel()

    public init(title: String) {
        super.init(frame: .zero)
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 15)
        imageView.contentMode = .scaleAspectFit
        let stack = UIStackView(arrangedSubviews: [imageView, titleLabel])
        stack.axis = .horizontal
        stack.spacing = 8
        stack.alignment = .center
        addAndPin(stack)
        imageView.widthAnchor.constraint(equalToConstant: 22).isActive = true
        imageView.heightAnchor.constraint(equalToConstant: 22).isActive = true
        addTarget(self, action: #selector(toggle), for: .touchUpInside)
        updateAppearance()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    @objc private func toggle() { isChecked.toggle(); sendActions(for: .valueChanged) }
    public func setChecked(_ checked: Bool) { isChecked = checked }

    private func updateAppearance() {
        imageView.image = UIImage(systemName: isChecked ? "checkmark.square.fill" : "square")
        imageView.tintColor = .appPrimary
        accessibilityValue = isChecked ? "Checked" : "Unchecked"
    }
}

// MARK: - 6. Radio Button

public final class AppRadioButton: UIControl {
    public private(set) var isSelected = false { didSet { updateAppearance() } }
    private let imageView = UIImageView()
    private let titleLabel = UILabel()

    public init(title: String) {
        super.init(frame: .zero)
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 15)
        let stack = UIStackView(arrangedSubviews: [imageView, titleLabel])
        stack.spacing = 8
        stack.alignment = .center
        addAndPin(stack)
        imageView.widthAnchor.constraint(equalToConstant: 22).isActive = true
        imageView.heightAnchor.constraint(equalToConstant: 22).isActive = true
        addTarget(self, action: #selector(selectButton), for: .touchUpInside)
        updateAppearance()
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    @objc private func selectButton() { isSelected = true; sendActions(for: .valueChanged) }
    public func setSelected(_ selected: Bool) { isSelected = selected }

    private func updateAppearance() {
        imageView.image = UIImage(systemName: isSelected ? "largecircle.fill.circle" : "circle")
        imageView.tintColor = .appPrimary
    }
}

// MARK: - 7. Custom Segmented Control

public final class AppSegmentedControl: UISegmentedControl {
    public init(items: [String]) {
        super.init(items: items)
        selectedSegmentIndex = items.isEmpty ? UISegmentedControl.noSegment : 0
        selectedSegmentTintColor = .appPrimary
        setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
    }
    required init?(coder: NSCoder) { super.init(coder: coder) }
}

// MARK: - 8. Search Bar with debounce-ready callback

public final class AppSearchBar: UISearchBar {
    public var onSearchTextChanged: ((String) -> Void)?
    public override init(frame: CGRect) {
        super.init(frame: frame)
        searchBarStyle = .minimal
        placeholder = "Search"
        delegate = self
    }
    required init?(coder: NSCoder) { super.init(coder: coder); delegate = self }
}

extension AppSearchBar: UISearchBarDelegate {
    public func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        onSearchTextChanged?(searchText)
    }
}

// MARK: - 9. Password Field

public final class AppPasswordField: AppTextField {
    private let visibilityButton = UIButton(type: .system)

    public override init(placeholder: String, keyboardType: UIKeyboardType = .default) {
        super.init(placeholder: placeholder, keyboardType: keyboardType)
        isSecureTextEntry = true
        visibilityButton.setImage(UIImage(systemName: "eye"), for: .normal)
        visibilityButton.addTarget(self, action: #selector(toggleVisibility), for: .touchUpInside)
        visibilityButton.frame = CGRect(x: 0, y: 0, width: 44, height: 44)
        rightView = visibilityButton
        rightViewMode = .always
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func toggleVisibility() {
        isSecureTextEntry.toggle()
        visibilityButton.setImage(UIImage(systemName: isSecureTextEntry ? "eye" : "eye.slash"), for: .normal)
    }
}

// MARK: - 10. OTP Input

public final class OTPInputView: UIStackView, UITextFieldDelegate {
    public var onComplete: ((String) -> Void)?
    private let fields: [UITextField]

    public init(length: Int = 6) {
        fields = (0..<max(1, length)).map { _ in UITextField() }
        super.init(frame: .zero)
        axis = .horizontal
        distribution = .fillEqually
        spacing = 8
        fields.forEach { field in
            field.borderStyle = .roundedRect
            field.textAlignment = .center
            field.keyboardType = .numberPad
            field.font = .systemFont(ofSize: 20, weight: .semibold)
            field.delegate = self
            field.addTarget(self, action: #selector(editingChanged(_:)), for: .editingChanged)
            addArrangedSubview(field)
        }
    }
    required init(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    @objc private func editingChanged(_ sender: UITextField) {
        guard let index = fields.firstIndex(of: sender) else { return }
        let digits = (sender.text ?? "").filter(\.isNumber)
        sender.text = String(digits.prefix(1))
        if !sender.text!.isEmpty, index < fields.count - 1 {
            fields[index + 1].becomeFirstResponder()
        }
        let code = fields.compactMap(\.text).joined()
        if code.count == fields.count { onComplete?(code) }
    }

    public func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if string.isEmpty { return true }
        return string.allSatisfy(\.isNumber)
    }

    public var code: String { fields.compactMap(\.text).joined() }
}

// MARK: - 11. Dropdown

public final class AppDropdown: UIButton {
    public var options: [String] = [] { didSet { menu = UIMenu(children: options.map { option in UIAction(title: option) { [weak self] _ in self?.setTitle(option, for: .normal); self?.onSelection?(option) } }) } }
    public var onSelection: ((String) -> Void)?

    public init(title: String = "Select") {
        super.init(frame: .zero)
        setTitle(title + "  ▾", for: .normal)
        setTitleColor(.label, for: .normal)
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 9
        showsMenuAsPrimaryAction = true
    }
    required init?(coder: NSCoder) { super.init(coder: coder); showsMenuAsPrimaryAction = true }
}

// MARK: - 12. Rating View

public final class RatingView: UIStackView {
    public var rating: Int = 0 { didSet { updateStars() } }
    public var onRatingChanged: ((Int) -> Void)?
    private var stars: [UIButton] = []

    public init(maxRating: Int = 5) {
        super.init(frame: .zero)
        axis = .horizontal
        spacing = 5
        for index in 1...max(1, maxRating) {
            let button = UIButton(type: .system)
            button.tag = index
            button.setImage(UIImage(systemName: "star"), for: .normal)
            button.addTarget(self, action: #selector(tapStar(_:)), for: .touchUpInside)
            addArrangedSubview(button)
            stars.append(button)
        }
        updateStars()
    }
    required init(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    @objc private func tapStar(_ sender: UIButton) { rating = sender.tag; onRatingChanged?(rating) }
    private func updateStars() {
        stars.forEach { $0.setImage(UIImage(systemName: $0.tag <= rating ? "star.fill" : "star"), for: .normal); $0.tintColor = .systemYellow }
    }
}

// MARK: - 13. Date Picker

public final class AppDatePicker: UIDatePicker {
    public init(mode: UIDatePicker.Mode = .date, minimumDate: Date? = nil, maximumDate: Date? = nil) {
        super.init(frame: .zero)
        datePickerMode = mode
        preferredDatePickerStyle = .wheels
        self.minimumDate = minimumDate
        self.maximumDate = maximumDate
    }
    required init?(coder: NSCoder) { super.init(coder: coder) }
}

// MARK: - 14. Toast / Snackbar

public enum ToastStyle { case success, error, info }

public final class ToastView: UIView {
    public static func show(_ message: String, style: ToastStyle = .info, in view: UIView, duration: TimeInterval = 2.5) {
        let toast = UILabel()
        toast.text = "  " + message + "  "
        toast.textColor = .white
        toast.font = .systemFont(ofSize: 14, weight: .medium)
        toast.numberOfLines = 0
        toast.textAlignment = .center
        toast.backgroundColor = style == .success ? .systemGreen : (style == .error ? .systemRed : .darkGray)
        toast.layer.cornerRadius = 10
        toast.layer.masksToBounds = true
        toast.alpha = 0
        view.addSubview(toast)
        toast.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            toast.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            toast.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            toast.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, constant: -32)
        ])
        UIView.animate(withDuration: 0.25) { toast.alpha = 1 }
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            UIView.animate(withDuration: 0.25, animations: { toast.alpha = 0 }) { _ in toast.removeFromSuperview() }
        }
    }
}

// MARK: - 15. Empty State View

public final class EmptyStateView: UIView {
    public var onAction: (() -> Void)?
    private let imageView = UIImageView()
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let actionButton = AppButton(title: "Try Again")

    public init(image: UIImage? = UIImage(systemName: "tray"), title: String, message: String, actionTitle: String? = nil) {
        super.init(frame: .zero)
        imageView.image = image
        imageView.tintColor = .secondaryLabel
        imageView.contentMode = .scaleAspectFit
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        titleLabel.textAlignment = .center
        messageLabel.text = message
        messageLabel.font = .systemFont(ofSize: 14)
        messageLabel.textColor = .secondaryLabel
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        actionButton.setTitle(actionTitle ?? "Try Again", for: .normal)
        actionButton.addTarget(self, action: #selector(actionTapped), for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [imageView, titleLabel, messageLabel, actionButton])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 12
        addAndPin(stack, insets: UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20))
        imageView.heightAnchor.constraint(equalToConstant: 64).isActive = true
        imageView.widthAnchor.constraint(equalToConstant: 64).isActive = true
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    @objc private func actionTapped() { onAction?() }
}

// MARK: - 16. Shimmer / Skeleton View

public final class ShimmerView: UIView {
    private let gradient = CAGradientLayer()
    public override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .tertiarySystemFill
        gradient.colors = [UIColor.clear.cgColor, UIColor.white.withAlphaComponent(0.45).cgColor, UIColor.clear.cgColor]
        gradient.locations = [0, 0.5, 1]
        gradient.startPoint = CGPoint(x: 0, y: 0.5)
        gradient.endPoint = CGPoint(x: 1, y: 0.5)
        layer.addSublayer(gradient)
        layer.masksToBounds = true
    }
    required init?(coder: NSCoder) { super.init(coder: coder) }
    public override func layoutSubviews() { super.layoutSubviews(); gradient.frame = bounds }
    public func startAnimating() {
        let animation = CABasicAnimation(keyPath: "transform.translation.x")
        animation.fromValue = -bounds.width
        animation.toValue = bounds.width
        animation.duration = 1.2
        animation.repeatCount = .infinity
        gradient.add(animation, forKey: "shimmer")
    }
    public func stopAnimating() { gradient.removeAnimation(forKey: "shimmer") }
}

// MARK: - 17. Inline Activity Indicator

public final class LoadingView: UIView {
    private let indicator = UIActivityIndicatorView(style: .large)
    public override init(frame: CGRect) {
        super.init(frame: frame)
        indicator.color = .appPrimary
        addAndPin(indicator)
    }
    required init?(coder: NSCoder) { super.init(coder: coder) }
    public func start() { indicator.startAnimating() }
    public func stop() { indicator.stopAnimating() }
}

// MARK: - 18. Custom Alert

public enum AppAlert {
    public static func show(on viewController: UIViewController, title: String, message: String, confirmTitle: String = "OK", completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: confirmTitle, style: .default) { _ in completion?() })
        viewController.present(alert, animated: true)
    }

    public static func confirm(on viewController: UIViewController, title: String, message: String, confirmTitle: String = "Confirm", completion: @escaping (Bool) -> Void) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completion(false) })
        alert.addAction(UIAlertAction(title: confirmTitle, style: .default) { _ in completion(true) })
        viewController.present(alert, animated: true)
    }
}

// MARK: - 19. Bottom Sheet

public final class BottomSheetViewController: UIViewController {
    private let contentView: UIView
    public var preferredSheetHeight: CGFloat = 360

    public init(contentView: UIView) {
        self.contentView = contentView
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .pageSheet
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    public override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        view.addAndPin(contentView, insets: UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16))
        if let sheet = sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
            sheet.preferredCornerRadius = 20
        }
    }
}

// MARK: - 20. Custom Page Control

public final class AppPageControl: UIPageControl {
    public init(pages: Int, currentPage: Int = 0) {
        super.init(frame: .zero)
        numberOfPages = pages
        self.currentPage = currentPage
        currentPageIndicatorTintColor = .appPrimary
        pageIndicatorTintColor = .systemGray3
    }
    required init?(coder: NSCoder) { super.init(coder: coder) }
}

// MARK: - 21. Expandable / Accordion View

public final class ExpandableView: UIControl {
    private let titleLabel = UILabel()
    private let detailLabel = UILabel()
    private let chevron = UIImageView(image: UIImage(systemName: "chevron.down"))
    public private(set) var isExpanded = false

    public init(title: String, detail: String) {
        super.init(frame: .zero)
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 16, weight: .semibold)
        detailLabel.text = detail
        detailLabel.font = .systemFont(ofSize: 14)
        detailLabel.textColor = .secondaryLabel
        detailLabel.numberOfLines = 0
        let header = UIStackView(arrangedSubviews: [titleLabel, chevron])
        let stack = UIStackView(arrangedSubviews: [header, detailLabel])
        stack.axis = .vertical
        stack.spacing = 10
        addAndPin(stack, insets: UIEdgeInsets(top: 14, left: 14, bottom: 14, right: 14))
        detailLabel.isHidden = true
        addTarget(self, action: #selector(toggle), for: .touchUpInside)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    @objc private func toggle() {
        isExpanded.toggle()
        detailLabel.isHidden = !isExpanded
        chevron.image = UIImage(systemName: isExpanded ? "chevron.up" : "chevron.down")
        sendActions(for: .valueChanged)
    }
}

// MARK: - 22. Internet Status Monitor

public final class NetworkMonitor {
    public static let shared = NetworkMonitor()
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "ReusableUIKitComponents.NetworkMonitor")
    public private(set) var isConnected = false
    public var onStatusChange: ((Bool) -> Void)?

    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let connected = path.status == .satisfied
            DispatchQueue.main.async {
                self?.isConnected = connected
                self?.onStatusChange?(connected)
            }
        }
        monitor.start(queue: queue)
    }
    deinit { monitor.cancel() }
}

// MARK: - 23. Permission Helper

public enum AppPermissionManager {
    public static func requestCamera(completion: @escaping (AVAuthorizationStatus) -> Void) {
        AVCaptureDevice.requestAccess(for: .video) { _ in
            DispatchQueue.main.async { completion(AVCaptureDevice.authorizationStatus(for: .video)) }
        }
    }

    public static func requestPhotos(completion: @escaping (PHAuthorizationStatus) -> Void) {
        PHPhotoLibrary.requestAuthorization(for: .readWrite) { status in
            DispatchQueue.main.async { completion(status) }
        }
    }

    public static func requestLocation(using manager: CLLocationManager) {
        manager.requestWhenInUseAuthorization()
    }

    public static func requestNotifications(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, _ in
            DispatchQueue.main.async { completion(granted) }
        }
    }
}

// MARK: - 24. Image Picker

public final class AppImagePicker: NSObject, PHPickerViewControllerDelegate {
    public var onImagePicked: ((UIImage?) -> Void)?

    public func present(from viewController: UIViewController) {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = .images
        configuration.selectionLimit = 1
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        viewController.present(picker, animated: true)
    }

    public func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let provider = results.first?.itemProvider,
              provider.canLoadObject(ofClass: UIImage.self) else {
            onImagePicked?(nil)
            return
        }
        provider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
            DispatchQueue.main.async { self?.onImagePicked?(object as? UIImage) }
        }
    }
}

// MARK: - 25. Keyboard Manager (basic scroll-view support)

public final class KeyboardManager {
    private weak var scrollView: UIScrollView?
    private var observers: [NSObjectProtocol] = []

    public init(scrollView: UIScrollView) {
        self.scrollView = scrollView
        let center = NotificationCenter.default
        observers.append(center.addObserver(forName: UIResponder.keyboardWillShowNotification, object: nil, queue: .main) { [weak self] note in
            guard let self, let info = note.userInfo,
                  let frame = info[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
            self.scrollView?.contentInset.bottom = frame.height
            self.scrollView?.scrollIndicatorInsets.bottom = frame.height
        })
        observers.append(center.addObserver(forName: UIResponder.keyboardWillHideNotification, object: nil, queue: .main) { [weak self] _ in
            self?.scrollView?.contentInset.bottom = 0
            self?.scrollView?.scrollIndicatorInsets.bottom = 0
        })
    }

    deinit { observers.forEach(NotificationCenter.default.removeObserver) }
}

// MARK: - 26. Countdown Timer

public final class CountdownTimer {
    private var timer: Timer?
    public var onTick: ((TimeInterval) -> Void)?
    public var onFinish: (() -> Void)?

    public init() {}
    public func start(seconds: TimeInterval) {
        stop()
        var remaining = seconds
        onTick?(remaining)
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] timer in
            remaining -= 1
            self?.onTick?(max(0, remaining))
            if remaining <= 0 {
                timer.invalidate()
                self?.timer = nil
                self?.onFinish?()
            }
        }
    }
    public func stop() { timer?.invalidate(); timer = nil }
    deinit { stop() }
}

// MARK: - 27. Pagination Helper

public final class PaginationController {
    public private(set) var currentPage = 1
    public private(set) var isLoading = false
    public private(set) var hasMorePages = true
    private let pageSize: Int

    public init(pageSize: Int = 20) { self.pageSize = max(1, pageSize) }
    public func beginLoading() -> Int? {
        guard !isLoading, hasMorePages else { return nil }
        isLoading = true
        return currentPage
    }
    public func finishLoading(receivedCount: Int) {
        isLoading = false
        hasMorePages = receivedCount >= pageSize
        if hasMorePages { currentPage += 1 }
    }
    public func reset() { currentPage = 1; isLoading = false; hasMorePages = true }
}

// MARK: - 28. Collection Grid Layout

public enum CollectionGrid {
    public static func make(columns: Int, spacing: CGFloat = 8, sectionInsets: UIEdgeInsets = .zero) -> UICollectionViewFlowLayout {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = spacing
        layout.minimumLineSpacing = spacing
        layout.sectionInset = sectionInsets
        layout.itemSize = CGSize(width: 100, height: 100) // Recalculate for the container width in your view controller.
        return layout
    }

    public static func itemWidth(containerWidth: CGFloat, columns: Int, spacing: CGFloat, insets: UIEdgeInsets = .zero) -> CGFloat {
        let count = CGFloat(max(1, columns))
        let available = containerWidth - insets.left - insets.right - (count - 1) * spacing
        return floor(available / count)
    }
}

// MARK: - 29. Swipe Action Factory

public enum TableSwipeActions {
    public static func makeDelete(title: String = "Delete", handler: @escaping (IndexPath) -> Void) -> (UITableView, IndexPath) -> UISwipeActionsConfiguration {
        return { _, indexPath in
            let action = UIContextualAction(style: .destructive, title: title) { _, _, completion in
                handler(indexPath)
                completion(true)
            }
            return UISwipeActionsConfiguration(actions: [action])
        }
    }
}

// MARK: - 30. Image Slider (UICollectionView-backed basic paging)

public final class ImageSliderView: UIView, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    private var images: [UIImage] = []
    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 0
        let view = UICollectionView(frame: .zero, collectionViewLayout: layout)
        view.isPagingEnabled = true
        view.showsHorizontalScrollIndicator = false
        view.backgroundColor = .clear
        view.dataSource = self
        view.delegate = self
        view.register(ImageSliderCell.self, forCellWithReuseIdentifier: ImageSliderCell.reuseID)
        return view
    }()

    public override init(frame: CGRect) {
        super.init(frame: frame)
        addAndPin(collectionView)
    }
    required init?(coder: NSCoder) { super.init(coder: coder) }
    public func setImages(_ images: [UIImage]) { self.images = images; collectionView.reloadData() }
    public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { images.count }
    public func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: ImageSliderCell.reuseID, for: indexPath) as! ImageSliderCell
        cell.imageView.image = images[indexPath.item]
        return cell
    }
    public func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize { bounds.size }
}

private final class ImageSliderCell: UICollectionViewCell {
    static let reuseID = "ImageSliderCell"
    let imageView = UIImageView()
    override init(frame: CGRect) {
        super.init(frame: frame)
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        contentView.addAndPin(imageView)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

// MARK: - 31. Utility: custom navigation bar

public final class AppNavigationBar: UIView {
    public let titleLabel = UILabel()
    public let backButton = UIButton(type: .system)
    public var onBack: (() -> Void)?

    public init(title: String) {
        super.init(frame: .zero)
        titleLabel.text = title
        titleLabel.font = .systemFont(ofSize: 18, weight: .semibold)
        titleLabel.textAlignment = .center
        backButton.setImage(UIImage(systemName: "chevron.left"), for: .normal)
        backButton.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [backButton, titleLabel])
        stack.axis = .horizontal
        stack.alignment = .center
        stack.spacing = 12
        addAndPin(stack)
        backButton.widthAnchor.constraint(equalToConstant: 40).isActive = true
    }
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    @objc private func backTapped() { onBack?() }
}

// MARK: - 32. Utility: custom tab bar

public final class AppTabBar: UITabBar {
    public func configure(items: [UITabBarItem], selectedIndex: Int = 0) {
        setItems(items, animated: false)
        if items.indices.contains(selectedIndex) { selectedItem = items[selectedIndex] }
        tintColor = .appPrimary
        unselectedItemTintColor = .secondaryLabel
    }
}

// MARK: - Usage examples
//
// let button = AppButton(title: "Continue", style: .primary)
// button.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)
//
// let field = AppTextField(placeholder: "Email", keyboardType: .emailAddress)
// let textView = AppTextView(placeholder: "Enter description", maxCharacters: 250)
// let checkbox = AppCheckbox(title: "I agree to the terms")
// checkbox.addTarget(self, action: #selector(selectionChanged), for: .valueChanged)
//
// let toast = ToastView.show("Saved successfully", style: .success, in: view)
// let empty = EmptyStateView(title: "No results", message: "Try changing your filters.")
// empty.onAction = { /* retry request */ }
//
// let picker = AppImagePicker()
// picker.onImagePicked = { image in self.imageView.image = image }
// picker.present(from: self)
//
// let monitor = NetworkMonitor.shared
// monitor.onStatusChange = { isOnline in print("Online:", isOnline) }
//
// IMPORTANT INTEGRATION CHECKLIST:
// 1. Add NSCameraUsageDescription if using camera capture.
// 2. Add NSPhotoLibraryUsageDescription / NSPhotoLibraryAddUsageDescription only if required by your access pattern.
// 3. Add NSLocationWhenInUseUsageDescription if requesting location.
// 4. Request permissions only in context and explain why they are needed.
// 5. Test on a physical device and supported iOS versions.
// 6. Review each component before using in production; adapt styling, accessibility,
//    localization, analytics and error handling to your app's design system.
//
