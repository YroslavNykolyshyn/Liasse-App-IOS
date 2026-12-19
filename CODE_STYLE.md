# Code Style (Swift / SwiftUI)

Code style rules for **Liasse-App-IOS**. The baseline is the [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/); the rules below are specific to this project.

## General

- Indentation: **4 spaces**, no tabs.
- Line length: up to **120 characters**.
- One main type per file, and the file is named after it: `LoginView.swift` → `struct LoginView`.
- No commented-out code, debug `print(...)` calls or unused `import`s.
- Code, names and comments are in **English**.

## Naming

| What                                         | Style              | Example                               |
|----------------------------------------------|--------------------|---------------------------------------|
| Types (`struct`, `class`, `enum`, `protocol`) | `UpperCamelCase`   | `UserProfile`, `AuthService`          |
| Variables, constants, functions, `enum` cases | `lowerCamelCase`   | `userName`, `fetchUser()`, `.loading` |
| SwiftUI screens                              | `View` suffix      | `LoginView`, `ProfileView`            |
| View models                                  | `ViewModel` suffix | `LoginViewModel`                      |
| Booleans                                     | `is` / `has` / `should` | `isLoading`, `hasAccess`         |

- Names should be clear without abbreviations: `userRepository`, not `usrRepo`.
- Protocols that describe a capability end in `-able`/`-ing` (`Cacheable`). Protocols that describe a thing are nouns (`UserRepository`).

## Swift

- Use `let` by default, and `var` only when the value actually changes.
- Use `struct` by default. Use `class` only when you need reference semantics.
- Mark classes `final` unless they are meant to be subclassed.
- Use the narrowest access level that works: `private` by default, `internal`/`public` only when needed.
- **No force unwraps (`!`) and no `try!`.** Use `guard let`, `if let` or `??`.
- Use `guard` for early exits.
- Omit `self.` where it is not required.
- Use `async/await` and `Task` for asynchronous code, not completion handlers.
- Model errors as an `enum` that conforms to `Error`.

```swift
func loadUser(id: String) async throws -> User {
    guard !id.isEmpty else {
        throw UserError.invalidID
    }
    return try await repository.fetchUser(id: id)
}
```

## SwiftUI

- **MVVM** architecture: the View only renders, and logic lives in the view model.
- Mark view models `@MainActor` and `@Observable` (or `ObservableObject` if the minimum iOS version requires it).
- When a `body` grows large (around 40 lines or more), extract parts into separate `View`s or into `private var` / `private func`.
- No heavy work inside `body`: networking and computation belong in the view model or in `.task {}`.
- `@State` and `@StateObject` properties are always `private`.
- Every `View` has a `#Preview`.
- Take colors, fonts and spacing from one shared place (`Assets`, an `extension Color`, etc.), not hard-coded in each `View`.
- Modifier order: size and spacing first (`frame`, `padding`), then appearance (`background`, `foregroundStyle`, `clipShape`), then behavior last (`onTapGesture`, `task`, `sheet`).

```swift
struct LoginView: View {
    @State private var viewModel = LoginViewModel()

    var body: some View {
        VStack(spacing: 16) {
            header
            loginButton
        }
        .padding()
    }

    private var header: some View {
        Text("Welcome")
            .font(.largeTitle)
    }

    private var loginButton: some View {
        Button("Log in") {
            Task { await viewModel.logIn() }
        }
        .disabled(viewModel.isLoading)
    }
}

#Preview {
    LoginView()
}
```

## File layout

1. `import`s
2. The main type
3. Extensions (`extension`), each protocol conformance under its own `// MARK: - ProtocolName`
4. `#Preview` (for `View`s)

```swift
import SwiftUI

struct ProfileView: View { ... }

// MARK: - Subviews

private extension ProfileView { ... }

#Preview {
    ProfileView()
}
```

## Comments

- Code should be readable without comments. A comment explains **why**, not **what**.
- Document public APIs with `///`.
