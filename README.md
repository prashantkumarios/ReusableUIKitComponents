# ReusableUIKitComponents

A single-file UIKit component starter library written in Swift. It is intended as a reusable reference for iOS projects.
A collection of reusable, customizable and programmatic UIKit components built using Swift for scalable iOS applications.

## Included components

- Buttons: primary, secondary, outline and destructive styles
- Text input: text field, password field, multiline text view and OTP input
- Selection: checkbox, radio button, segmented control and dropdown
- Search, date picker and rating view
- Toast, alert, empty state, shimmer and activity indicator
- Bottom sheet, page control, expandable view, navigation bar and tab bar
- Network status monitor, permission helpers, image picker and keyboard manager
- Countdown timer, pagination helper, collection grid sizing and table swipe actions
- Basic image slider

## Requirements

- Xcode 15 or later recommended
- iOS 15.0+
- Swift 5.9+
- UIKit
- No third-party dependencies

## Add to an existing project

1. Download `ReusableUIKitComponents.swift`.
2. In Xcode, right-click your app group/folder.
3. Select **Add Files to [Your Project]**.
4. Select the Swift file and ensure your app target is checked.
5. Import UIKit in files where needed (the component file already imports it).
6. Build and resolve any project-specific integration or deployment-target issues.

## Example

```swift
let button = AppButton(title: "Continue", style: .primary)
button.addTarget(self, action: #selector(continueTapped), for: .touchUpInside)

let emailField = AppTextField(
    placeholder: "Email address",
    keyboardType: .emailAddress
)

let toastHostView = view
ToastView.show("Saved successfully", style: .success, in: toastHostView)
```

## Important integration notes

- `AppImagePicker` uses `PHPickerViewController`; it does not require broad photo-library access just to select an image.
- Add the relevant `Info.plist` privacy usage descriptions when your app requests protected resources such as camera or location.
- `AppPermissionManager` provides simple permission request helpers. Present permission requests in context and handle denied/restricted states in the host app.
- `NetworkMonitor` reports network path availability; it does not prove that a specific backend/API is reachable.
- `KeyboardManager` is a basic scroll-view inset helper. Create one instance while the screen is active and retain it for that screen's lifetime.
- The pagination helper is UI-agnostic. Your view model/repository should own API calls, errors, cancellation and data-source updates.
- Review accessibility labels, Dynamic Type, localization, theming, error handling and analytics before shipping components in a production app.
- The code is a starter toolkit, not a fully tested production SDK. Add unit/UI tests and adapt it to each app's design system.

## Suggested GitHub repository setup

Repository name: `ReusableUIKitComponents`

Suggested description:

> A collection of reusable, configurable UIKit components built with Swift for iOS applications. Includes form controls, navigation, feedback views, loading states and utility helpers.

Suggested topics: `swift`, `ios`, `uikit`, `reusable-components`, `ios-development`, `swift-components`.

## License

Choose a license before making the repository public. For a personal portfolio repository, MIT is a common permissive option, but only add it if you are comfortable allowing others to use and modify the code under those terms.
