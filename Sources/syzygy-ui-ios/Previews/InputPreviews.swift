import SwiftUI

#Preview("TextInput - Light") {
    VStack(spacing: UISpacing.md) {
        TextInput(label: "Email", text: .constant(""), placeholder: "you@example.com")
        TextInput(label: "Email", text: .constant("bad"), placeholder: "you@example.com", errorMessage: "Enter a valid email")
        TextInput(label: "Bio", text: .constant("Hello there"), placeholder: "Tell us about yourself", maxLength: 100)
    }
    .padding()
    .preferredColorScheme(.light)
}

#Preview("TextInput - Dark") {
    VStack(spacing: UISpacing.md) {
        TextInput(label: "Email", text: .constant(""), placeholder: "you@example.com")
        TextInput(label: "Email", text: .constant("bad"), placeholder: "you@example.com", errorMessage: "Enter a valid email")
        TextInput(label: "Bio", text: .constant("Hello there"), placeholder: "Tell us about yourself", maxLength: 100)
    }
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("SecureInput - Light") {
    SecureInput(label: "Password", text: .constant("hunter2"), placeholder: "Password")
        .padding()
        .preferredColorScheme(.light)
}

#Preview("SecureInput - Dark") {
    SecureInput(label: "Password", text: .constant("hunter2"), placeholder: "Password")
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("SearchInput - Light") {
    SearchInput(text: .constant("Coffee"))
        .padding()
        .preferredColorScheme(.light)
}

#Preview("SearchInput - Dark") {
    SearchInput(text: .constant(""), placeholder: "Search products")
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("ToggleSwitch - Light") {
    VStack(spacing: UISpacing.md) {
        ToggleSwitch(label: "Notifications", isOn: .constant(true))
        ToggleSwitch(label: "Dark Mode", isOn: .constant(false))
    }
    .padding()
    .preferredColorScheme(.light)
}

#Preview("ToggleSwitch - Dark") {
    VStack(spacing: UISpacing.md) {
        ToggleSwitch(label: "Notifications", isOn: .constant(true))
        ToggleSwitch(label: "Dark Mode", isOn: .constant(false))
    }
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("CheckboxInput - Light") {
    VStack(spacing: UISpacing.md) {
        CheckboxInput(label: "Remember me", isChecked: .constant(true))
        CheckboxInput(label: "Subscribe to newsletter", isChecked: .constant(false))
    }
    .padding()
    .preferredColorScheme(.light)
}

#Preview("CheckboxInput - Dark") {
    VStack(spacing: UISpacing.md) {
        CheckboxInput(label: "Remember me", isChecked: .constant(true))
        CheckboxInput(label: "Subscribe to newsletter", isChecked: .constant(false))
    }
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("RadioButtonInput - Light") {
    VStack(spacing: UISpacing.md) {
        RadioButtonInput(label: "Small", isSelected: true) {}
        RadioButtonInput(label: "Large", isSelected: false) {}
    }
    .padding()
    .preferredColorScheme(.light)
}

#Preview("RadioButtonInput - Dark") {
    VStack(spacing: UISpacing.md) {
        RadioButtonInput(label: "Small", isSelected: true) {}
        RadioButtonInput(label: "Large", isSelected: false) {}
    }
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("SliderInput - Light") {
    SliderInput(label: "Volume", value: .constant(0.6))
        .padding()
        .preferredColorScheme(.light)
}

#Preview("SliderInput - Dark") {
    SliderInput(label: "Volume", value: .constant(0.6))
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("Dropdown - Light") {
    Dropdown(label: "Country", selection: .constant("USA"), options: ["USA", "Canada", "UK"]) { $0 }
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dropdown - Dark") {
    Dropdown(label: "Country", selection: .constant("USA"), options: ["USA", "Canada", "UK"]) { $0 }
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("SegmentedControl - Light") {
    SegmentedControl(options: ["Day", "Week", "Month"], selection: .constant("Week")) { $0 }
        .padding()
        .preferredColorScheme(.light)
}

#Preview("SegmentedControl - Dark") {
    SegmentedControl(options: ["Day", "Week", "Month"], selection: .constant("Week")) { $0 }
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("QuantityStepper - Light") {
    QuantityStepper(value: .constant(3))
        .padding()
        .preferredColorScheme(.light)
}

#Preview("QuantityStepper - Dark") {
    QuantityStepper(value: .constant(3))
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("TextArea - Light") {
    TextArea(label: "Bio", text: .constant("Hello there"), placeholder: "Tell us about yourself")
        .padding()
        .preferredColorScheme(.light)
}

#Preview("TextArea - Dark") {
    TextArea(label: "Bio", text: .constant(""), placeholder: "Tell us about yourself")
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("OTPInput - Light") {
    OTPInput(length: 6, code: .constant("123"))
        .padding()
        .preferredColorScheme(.light)
}

#Preview("OTPInput - Dark") {
    OTPInput(length: 6, code: .constant("123"))
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("TagInput - Light") {
    TagInput(tags: .constant(["Swift", "SwiftUI"]))
        .padding()
        .preferredColorScheme(.light)
}

#Preview("TagInput - Dark") {
    TagInput(tags: .constant(["Swift", "SwiftUI"]))
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("DatePickerField - Light") {
    DatePickerField(label: "Birthday", date: .constant(Date()))
        .padding()
        .preferredColorScheme(.light)
}

#Preview("DatePickerField - Dark") {
    DatePickerField(label: "Birthday", date: .constant(Date()))
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("TimePickerField - Light") {
    TimePickerField(label: "Reminder", time: .constant(Date()))
        .padding()
        .preferredColorScheme(.light)
}

#Preview("TimePickerField - Dark") {
    TimePickerField(label: "Reminder", time: .constant(Date()))
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("FormField - Light") {
    VStack(spacing: UISpacing.md) {
        FormField(label: "Email", errorMessage: "Enter a valid email") {
            TextField("you@example.com", text: .constant("bad"))
        }
        FormField(label: "Username", helperText: "This will be public") {
            TextField("Username", text: .constant(""))
        }
    }
    .padding()
    .preferredColorScheme(.light)
}

#Preview("FormField - Dark") {
    VStack(spacing: UISpacing.md) {
        FormField(label: "Email", errorMessage: "Enter a valid email") {
            TextField("you@example.com", text: .constant("bad"))
        }
        FormField(label: "Username", helperText: "This will be public") {
            TextField("Username", text: .constant(""))
        }
    }
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("PasswordStrengthIndicator - Light") {
    VStack(spacing: UISpacing.md) {
        PasswordStrengthIndicator(password: "abc")
        PasswordStrengthIndicator(password: "Abcdef123!")
    }
    .padding()
    .preferredColorScheme(.light)
}

#Preview("PasswordStrengthIndicator - Dark") {
    VStack(spacing: UISpacing.md) {
        PasswordStrengthIndicator(password: "abc")
        PasswordStrengthIndicator(password: "Abcdef123!")
    }
    .padding()
    .preferredColorScheme(.dark)
}

#Preview("Dropdown searchable - Light") {
    Dropdown(
        label: "Country", selection: .constant("USA"), options: ["USA", "Canada", "UK", "Germany"],
        searchable: true
    ) { $0 }
        .padding()
        .preferredColorScheme(.light)
}

#Preview("Dropdown searchable - Dark") {
    Dropdown(
        label: "Country", selection: .constant("USA"), options: ["USA", "Canada", "UK", "Germany"],
        searchable: true
    ) { $0 }
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("PhoneInput - Light") {
    PhoneInput(label: "Phone", selectedCountry: .constant(.defaultCountries[0]), digits: .constant("5551234567"))
        .padding()
        .preferredColorScheme(.light)
}

#Preview("PhoneInput - Dark") {
    PhoneInput(label: "Phone", selectedCountry: .constant(.defaultCountries[0]), digits: .constant("5551234567"))
        .padding()
        .preferredColorScheme(.dark)
}

#Preview("CurrencyInput - Light") {
    CurrencyInput(label: "Price", value: .constant(19.99))
        .padding()
        .preferredColorScheme(.light)
}

#Preview("CurrencyInput - Dark") {
    CurrencyInput(label: "Price", value: .constant(19.99), symbol: "€", symbolPosition: .suffix)
        .padding()
        .preferredColorScheme(.dark)
}
