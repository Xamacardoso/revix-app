# Tasks

## 1. Adaptive modals and form layout

- [x] 1.1 Add a shared responsive modal presenter for bottom sheets on narrow screens and centered dialogs on desktop.
- [x] 1.2 Convert vehicle create/edit and maintenance create/edit entry points to use the modal presenter and preserve their existing return/save flows.
- [x] 1.3 Improve form grouping, visual hierarchy, keyboard-safe scrolling, and save/cancel actions for mobile and desktop.

## 2. Input behavior and validation

- [x] 2.1 Add a reusable Brazilian thousands formatter/parser for all odometer inputs, including quick odometer updates; keep values persisted as integers.
- [x] 2.2 Validate manufacture and model years against the current calendar year, with inline errors.

## 3. Verification

- [x] 3.1 Add/update widget tests for modal presentation, cancellation, valid submission, thousand grouping/caret behavior, and current/future year boundaries.
- [ ] 3.2 Run formatting, `flutter analyze`, and relevant tests; record any existing unrelated failures.
