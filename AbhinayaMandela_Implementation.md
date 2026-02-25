# Implementation Rationale – Calculator App  
**CSC 4360/6370 – Mobile App Development | Assignment 01**

---

**Name:** Abhinaya Mandela  
**Student ID:** 002983679

---

## 1. Rationale Behind Implementation Decisions

### Overall approach
The calculator was built to mirror the **iOS Calculator** app: a single-screen layout with a large display, circular buttons in a grid, and clear separation between number keys, function keys (C, ±, %), and operator keys (÷, ×, −, +, =). The app is implemented in one main file (`lib/main.dart`) with two stateful widgets: **CalculatorApp** (theme state) and **CalculatorScreen** (display and calculation state).

### Core design choices
- **StatefulWidget and setState():** All values that change over time (display text, first operand, operator, and “should reset display” flag) are stored in the state of `CalculatorScreen`. Theme mode is stored in `CalculatorApp` so the whole app can switch between light and dark without losing calculator state.
- **Two-operand, one-operator model:** Each calculation is “first number → operator → second number → =”. Chaining (e.g. 5 + 3 = 8, then − 2) is supported by computing the previous result and using it as the first operand when a new operator is pressed.
- **Display as a single string:** The display is one `String` (`_display`) that shows either the current number being entered or the result/error message. This keeps the UI simple and matches the assignment’s “display area” requirement.
- **Decimal and validation:** A decimal point (“.”) is allowed only once per number (checked with `_display.contains('.')`). Leading zeros are avoided (e.g. “0” then “7” gives “7”), except for numbers like “0.5”.

### Part II features implemented (4 of 6)
1. **Theme toggle** – A sun/moon icon in the top-right toggles between light and dark theme. `CalculatorApp` holds `_isDarkTheme` and passes `themeMode` to `MaterialApp`, with separate `theme` and `darkTheme` for consistent colors.
2. **Clear (C) button** – One “C” button performs a full reset: display set to “0”, first operand and operator cleared, so the calculator returns to its initial state.
3. **Error handling** – Division by zero shows “Cannot divide by 0”; pressing “=” without a complete expression (e.g. only one number, no operator) shows “Error: incomplete”. Both are cleared by pressing C.
4. **Button press animations** – Each button uses `InkWell` (splash and highlight) and `AnimatedContainer` so taps give immediate visual feedback.

Additional behavior added for a more complete, iOS-like experience:
- **Decimal support** – “.” button and logic so only one decimal per number is allowed; all four operations work with decimals.
- **Percentage (%)** – Converts the current number to a percentage (divide by 100).
- **Positive/negative (±)** – Toggles the sign of the current number.

---

## 2. Challenges Encountered During Development

1. **Theme and widget structure** – Initially, theme was toggled inside `CalculatorScreen` and the screen’s `build` returned a second `MaterialApp`. That duplicated the app root and made theme handling unclear. The challenge was to have a single theme switch that applied to the whole app.
2. **Division-by-zero and unassigned variables** – In `_computeResult()`, when division by zero was detected, the code set an error flag but did not assign a value to `result`. The Dart analyzer reported that `result` might be used unassigned. The logic had to satisfy the compiler on every path.
3. **Clear behavior vs. assignment wording** – The assignment mentions both “C” and “AC”. The decision was to implement one “C” button that always does a full clear (display + operands + operator) so the calculator is always returned to a clean state with one press.
4. **Display overflow** – Long numbers or error messages could overflow the display. This was addressed by using `SingleChildScrollView` with `reverse: true` and `overflow: TextOverflow.ellipsis` so the rightmost part of the value stays visible and the text can scroll if needed.

---

## 3. Strategies Used to Overcome Those Challenges

1. **Single MaterialApp and theme state in root**  
   Theme state was moved to the root widget `CalculatorApp`. It holds `_isDarkTheme` and passes `onToggleTheme` and `isDarkTheme` down to `CalculatorScreen`. The app uses one `MaterialApp` with `theme`, `darkTheme`, and `themeMode: _isDarkTheme ? ThemeMode.dark : ThemeMode.light`. This gives a single source of truth for theme and no duplicate app root.

2. **Initializing `result` and using an error flag**  
   `result` was initialized to `0` (e.g. `double result = 0`) and an `isError` flag was used for division by zero. When `isError` is true, the UI shows the error message and does not use `result`; when false, the formatted `result` is shown. This keeps the analyzer happy and keeps behavior clear.

3. **One clear button with full reset**  
   A single `_onClearPressed()` method was implemented to set `_display = '0'`, clear `_firstOperand` and `_operator`, and set `_shouldResetDisplay = false`. The same method is used after an error (e.g. from percentage on an error message) so C always returns the calculator to a consistent initial state.

4. **Scrollable, right-aligned display**  
   The display is wrapped in `SingleChildScrollView` with `reverse: true` so the latest digits stay in view, and the text uses `maxLines: 1` and `overflow: TextOverflow.ellipsis` so long content is truncated with an ellipsis if needed while remaining readable.

---

## 4. Summary of Features Delivered

| Requirement / feature | Status |
|------------------------|--------|
| Part I: UI (0–9, +, −, ×, ÷, display) | ✓ |
| Part I: Basic arithmetic (two operands, one operator) | ✓ |
| Part I: Code structure and comments | ✓ |
| Part II: Theme toggle (light/dark) | ✓ |
| Part II: Clear / All Clear (C) | ✓ |
| Part II: Error handling (division by zero, incomplete input) | ✓ |
| Part II: Button press animations (InkWell + AnimatedContainer) | ✓ |
| Decimal support (“.”, single decimal per number) | ✓ |
| Percentage (%) and ± | ✓ |
| iOS-style layout (circular buttons, colors, 0 wide) | ✓ |

---

*Replace “[Insert your student ID here]” at the top with your actual student ID before submission.*
