# Code Style (Swift / SwiftUI)

Правила оформлення коду в **Liasse-App-IOS**. Базою є [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/), а нижче наведено правила, специфічні для проекту.

## Загальне

- Відступ: **4 пробіли**, без табів.
- Довжина рядка: до **120 символів**.
- Один основний тип на файл. Назва файлу збігається з назвою типу: `LoginView.swift` → `struct LoginView`.
- Не залишай закоментований код, `print(...)` для дебагу та невикористані `import`.
- Мова коду, назв і коментарів — **англійська**.

## Іменування

| Що                                   | Стиль           | Приклад                          |
|--------------------------------------|-----------------|----------------------------------|
| Типи (`struct`, `class`, `enum`, `protocol`) | `UpperCamelCase` | `UserProfile`, `AuthService`     |
| Змінні, константи, функції, кейси `enum`     | `lowerCamelCase` | `userName`, `fetchUser()`, `.loading` |
| SwiftUI-екрани                       | суфікс `View`   | `LoginView`, `ProfileView`       |
| ViewModel                            | суфікс `ViewModel` | `LoginViewModel`              |
| Булеві значення                      | `is` / `has` / `should` | `isLoading`, `hasAccess`  |

- Назви мають бути зрозумілими без скорочень: `userRepository`, а не `usrRepo`.
- Протоколи, що описують можливість, мають суфікс `-able`/`-ing` (`Cacheable`). Протоколи, що описують сутність, називаються іменником (`UserRepository`).

## Мова Swift

- За замовчуванням використовуй `let`, а `var` лише коли значення справді змінюється.
- За замовчуванням використовуй `struct`. `class` бери лише тоді, коли потрібна reference-семантика.
- Позначай класи як `final`, якщо від них не наслідуються.
- Використовуй мінімально потрібний рівень доступу: `private` за замовчуванням, `internal`/`public` лише за потреби.
- **Без force unwrap (`!`) і `try!`.** Використовуй `guard let`, `if let` або `??`.
- Для раннього виходу використовуй `guard`.
- Пропускай `self.`, коли він не обов'язковий.
- Для асинхронного коду використовуй `async/await` і `Task`, а не completion handler'и.
- Помилки описуй через `enum`, що реалізує `Error`.

```swift
func loadUser(id: String) async throws -> User {
    guard !id.isEmpty else {
        throw UserError.invalidID
    }
    return try await repository.fetchUser(id: id)
}
```

## SwiftUI

- Архітектура **MVVM**: View відповідає лише за відображення, логіка живе у ViewModel.
- ViewModel позначається як `@MainActor` і `@Observable` (або `ObservableObject`, якщо цього вимагає мінімальна версія iOS).
- Якщо `body` стає завеликим (приблизно від 40 рядків), винось частини в окремі `View` або в `private var` / `private func`.
- Не роби важкої роботи всередині `body`: мережа й обчислення мають бути у ViewModel або в `.task {}`.
- `@State` і `@StateObject` завжди мають бути `private`.
- Кожен `View` має `#Preview`.
- Кольори, шрифти й відступи бери з єдиного місця (ресурси `Assets`, `extension Color` тощо), а не хардкодь у кожному `View`.
- Порядок модифікаторів: спочатку розмір і відступи (`frame`, `padding`), потім вигляд (`background`, `foregroundStyle`, `clipShape`), наприкінці поведінка (`onTapGesture`, `task`, `sheet`).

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

## Структура файлу

1. `import`
2. Основний тип
3. Розширення (`extension`) для протоколів, кожне відокремлене `// MARK: - НазваПротоколу`
4. `#Preview` (для `View`)

```swift
import SwiftUI

struct ProfileView: View { ... }

// MARK: - Subviews

private extension ProfileView { ... }

#Preview {
    ProfileView()
}
```

## Коментарі

- Код має бути зрозумілим без коментарів. Коментар пояснює **чому**, а не **що**.
- Для публічних API пиши документацію через `///`.
