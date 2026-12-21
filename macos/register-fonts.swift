// Registra fuentes en macOS para el usuario (persistente), por si el sistema no las
// detecta solo al copiarlas a ~/Library/Fonts. Uso: swift register-fonts.swift <archivo.ttf>...
import CoreText
import Foundation

for path in CommandLine.arguments.dropFirst() {
  let name = (path as NSString).lastPathComponent
  var error: Unmanaged<CFError>?
  if CTFontManagerRegisterFontsForURL(URL(fileURLWithPath: path) as CFURL, .user, &error) {
    print("register \(name)")
  } else if let e = error?.takeRetainedValue(), CFErrorGetCode(e) == CTFontManagerError.alreadyRegistered.rawValue {
    print("ok      \(name)")
  } else {
    print("error   \(name): \(error.map { "\($0.takeRetainedValue())" } ?? "desconocido")")
  }
}
