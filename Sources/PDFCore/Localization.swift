import Foundation

/// Localized string. Keys are the English texts; translations live in
/// `<lang>.lproj/Localizable.strings` inside the app bundle (Resources/Localization).
/// Without a translation (or in the command-line tool) the English key is shown.
public func L(_ key: String, _ args: CVarArg...) -> String {
    let format = Bundle.main.localizedString(forKey: key, value: key, table: nil)
    if args.isEmpty { return format }
    return String(format: format, locale: Locale.current, arguments: args)
}
