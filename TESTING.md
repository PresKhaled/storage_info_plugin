# Testing Guide

This project contains two types of tests:

## 1. Unit Tests

### Description
- Fast tests that run in a simulated environment.
- Do not require a device or emulator.
- Test Dart code only.
- Use mocks to communicate with the platform.

### Files:
```
test/
├── storage_info_test.dart                      # Tests the `StorageInfo` class.
├── storage_info_method_channel_test.dart       # Tests the Method Channel.
├── storage_info_platform_interface_test.dart   # Tests the Platform Interface.
└── storage_info_plugin_test.dart               # Tests the `StorageInfoPlugin` class.
```

### Running Tests:

```bash
# Run all unit tests.
flutter test

# Run a specific file.
flutter test test/storage_info_test.dart

# Run with coverage report.
flutter test --coverage

# View coverage report (with lcov).
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

### What has been tested:
- ✅ Creation and conversion of `StorageInfo` objects.
- ✅ Space and percentage calculations.
- ✅ Communication with Method Channel.
- ✅ Error handling.
- ✅ Platform Interface implementation.

---

## 2. Integration Tests

### Description
- Tests that run on a **real device or emulator**.
- Test the entire application with the native code (Kotlin).
- Slower than unit tests.
- Verify the plugin's operation in a real environment.

### Files:
```
example/integration_test/
├── storage_info_integration_test.dart  # Main integration tests.
└── driver.dart                         # Driver for execution.
```

### Requirements:
1. Connected Android device or running emulator.
2. The example application (`example/`).

### Running Tests:

#### Method One (Recommended):
```bash
cd example

# Ensure a device is connected.
flutter devices

# Run integration tests.
flutter test integration_test/storage_info_integration_test.dart
```

#### Method Two (with driver):
```bash
cd example

# Run with driver.
flutter drive \
  --driver=integration_test/driver.dart \
  --target=integration_test/storage_info_integration_test.dart
```

#### Run on a specific device:
```bash
# Display available devices.
flutter devices

# Run on a specified device.
flutter test integration_test/storage_info_integration_test.dart -d <device_id>
```

### What is tested:
- ✅ Obtaining the real Android version.
- ✅ Obtaining actual storage information.
- ✅ Data validity (paths, types, sizes).
- ✅ Calculation equations (total = used + free).
- ✅ Data stability on repeated calls.
- ✅ Presence of at least internal storage.

---

## 3. Difference Between Tests

| Criterion       | Unit Tests                       | Integration Tests                |
|-----------------|----------------------------------|----------------------------------|
| **Environment** | Simulated (Dart VM)              | Real device or emulator          |
| **Speed**       | Very fast (milliseconds/seconds) | Slower (minutes)                 |
| **Scope**       | Individual widgets or classes    | Entire app or major features     |
| **Dependencies**| Mocks for external services      | Real backend and platform APIs   |
| **Command**     | `flutter test`                   | `flutter test integration_test/` |
| **Use Case**    | Verify code in isolation         | Verify end-to-end user flows     |

---

## 4. Usage Examples

### Example: Simple Unit Test
```dart
test('creates StorageInfo with correct values', () {
  final storage = StorageInfo(
    path: '/storage/emulated/0',
    type: 'internal',
    totalSpace: 64000000000,
    usedSpace: 32000000000,
    freeSpace: 32000000000,
  );

  expect(storage.path, '/storage/emulated/0');
  expect(storage.usedPercentage, 50.0);
});
```

### Example: Integration Test
```dart
testWidgets('getStorageInfo returns real data', (tester) async {
  final storages = await StorageInfoPlugin.getStorageInfo();

  expect(storages, isNotEmpty);
  expect(storages[0].totalSpace, greaterThan(0));
});
```

---

## 5. Best Practices

### For Unit Tests:
- ✅ Use mocks to communicate with the platform.
- ✅ Test edge cases (zero values, negative values, etc.).
- ✅ Use `setUp` and `tearDown` to clean up the environment.
- ✅ Make tests independent of each other.

### For Integration Tests:
- ✅ Test only realistic scenarios
- ✅ Use `tester.pumpAndSettle()` when useful.
- ✅ Add print statements to track results.
- ✅ Do not assume the presence of an SD card or USB.

---

## 6. Running All Tests

### Comprehensive Script:
```bash
#!/bin/bash

echo "🧪 Running Unit Tests..."
flutter test

echo ""
echo "🔗 Running Integration Tests..."
cd example
flutter test integration_test/

echo ""
echo "✅ All tests completed!"
```

Save this to a file named `run_all_tests.sh` and run it:
```bash
chmod +x run_all_tests.sh
./run_all_tests.sh
```

---

## 7. Code Coverage

```bash
# Generate coverage report.
flutter test --coverage

# Convert to HTML (with lcov).
# On Linux/Mac:
genhtml coverage/lcov.info -o coverage/html

# On Windows (with Perl):
perl C:\ProgramData\chocolatey\lib\lcov\tools\bin\genhtml coverage\lcov.info -o coverage\html

# Open the report.
open coverage/html/index.html  # Mac
xdg-open coverage/html/index.html  # Linux
start coverage\html\index.html  # Windows
```

---

## 8. Testing in CI/CD

### GitHub Actions Example:
```yaml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Run unit tests
        run: flutter test
      
      - name: Run integration tests
        uses: reactivecircus/android-emulator-runner@v2
        with:
          api-level: 29
          script: cd example && flutter test integration_test/
```

---

## 9. Troubleshooting

### Problem: Tests fail in CI
**Solution**: Ensure dependencies are installed:
```bash
flutter pub get
cd example && flutter pub get
```

### Problem: Integration tests are not working
**Solution**: Ensure:
1. A device is connected: `flutter devices`.
2. Storage permissions are granted.
3. The example application builds successfully.

### Problem: Tests are very slow
**Solution**:
- Run unit tests only during development.
- Run integration tests only before release.

---

## 10. Conclusion

- **During development**: Continuously run `flutter test`.
- **Before commit**: Ensure all Unit Tests pass.
- **Before release**: Run Integration Tests on a real device.
- **Goal**: 80%+ code coverage.
