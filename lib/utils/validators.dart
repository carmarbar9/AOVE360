class Validator {
  static String? validateRequired(String? value, {String fieldName = "Campo"}) {
    if (value == null || value.trim().isEmpty) {
      return "$fieldName es obligatorio";
    }

    return null;
  }

  static String? validateEmail(String? value) {
    final requiredError = validateRequired(value, fieldName: "Email");
    if (requiredError != null) return requiredError;

    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(value!.trim())) {
      return "Introduce un email válido";
    }

    return null;
  }

  static String? validatePassword(
    String? value, {
    int minLength = 6,
    int maxLength = 72,
  }) {
    final requiredError = validateRequired(value, fieldName: "Contraseña");
    if (requiredError != null) return requiredError;

    final password = value!.trim();

    if (password.length < minLength) {
      return "La contraseña debe tener al menos $minLength caracteres";
    }

    if (password.length > maxLength) {
      return "La contraseña no puede superar $maxLength caracteres";
    }

    final missingRequirements = <String>[];

    if (!RegExp(r'[a-z]').hasMatch(password)) {
      missingRequirements.add("una minúscula");
    }

    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      missingRequirements.add("una mayúscula");
    }

    if (!RegExp(r'\d').hasMatch(password)) {
      missingRequirements.add("un número");
    }

    if (missingRequirements.isNotEmpty) {
      return "La contraseña debe contener ${missingRequirements.join(', ')}";
    }

    return null;
  }

  static String? validateLoginPassword(String? value) {
    return validateRequired(value, fieldName: "Contraseña");
  }

  static String? validateConfirmPassword(String? value, String password) {
    final requiredError = validateRequired(
      value,
      fieldName: "Confirmar contraseña",
    );
    if (requiredError != null) return requiredError;

    if (value != password) {
      return "Las contraseñas no coinciden";
    }

    return null;
  }

  static String? validateCheckoutFullName(String? value) {
    final requiredError = validateRequired(value, fieldName: "Nombre completo");
    if (requiredError != null) return requiredError;

    final name = value!.trim();
    if (name.length < 3) {
      return "Introduce un nombre válido";
    }

    if (!RegExp(r"^[a-zA-ZÀ-ÿ' -]+$").hasMatch(name)) {
      return "El nombre solo puede contener letras";
    }

    return null;
  }

  static String? validateCheckoutAddress(String? value) {
    final requiredError = validateRequired(value, fieldName: "Dirección");
    if (requiredError != null) return requiredError;

    if (value!.trim().length < 5) {
      return "Introduce una dirección válida";
    }

    return null;
  }

  static String? validateCheckoutCity(String? value) {
    final requiredError = validateRequired(value, fieldName: "Ciudad");
    if (requiredError != null) return requiredError;

    final city = value!.trim();
    if (city.length < 2) {
      return "Introduce una ciudad válida";
    }

    if (!RegExp(r"^[a-zA-ZÀ-ÿ' -]+$").hasMatch(city)) {
      return "La ciudad solo puede contener letras";
    }

    return null;
  }

  static String? validateCheckoutPostalCode(String? value) {
    final requiredError = validateRequired(value, fieldName: "Código postal");
    if (requiredError != null) return requiredError;

    final postalCode = value!.trim();
    if (!RegExp(r'^[a-zA-Z0-9 -]{3,10}$').hasMatch(postalCode)) {
      return "Introduce un código postal válido";
    }

    return null;
  }

  static String? validateCheckoutProvince(String? value) {
    final requiredError = validateRequired(value, fieldName: "Provincia");
    if (requiredError != null) return requiredError;

    final province = value!.trim();
    if (province.length < 2) {
      return "Introduce una provincia válida";
    }

    if (!RegExp(r"^[a-zA-ZÀ-ÿ' -]+$").hasMatch(province)) {
      return "La provincia solo puede contener letras";
    }

    return null;
  }

  static String? validateCheckoutCountry(String? value) {
    final requiredError = validateRequired(value, fieldName: "País");
    if (requiredError != null) return requiredError;

    final country = value!.trim();
    if (country.length < 2) {
      return "Introduce un país válido";
    }

    if (!RegExp(r"^[a-zA-ZÀ-ÿ' -]+$").hasMatch(country)) {
      return "El país solo puede contener letras";
    }

    return null;
  }

  static String? validateCheckoutPhone(String? value) {
    final requiredError = validateRequired(value, fieldName: "Teléfono");
    if (requiredError != null) return requiredError;

    final normalized = value!.trim().replaceAll(RegExp(r'[\s()-]'), '');
    if (!RegExp(r'^\+?\d{9,15}$').hasMatch(normalized)) {
      return "Introduce un teléfono válido";
    }

    return null;
  }
}
