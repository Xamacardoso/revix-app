# Design: modal vehicle and maintenance forms

## Modal presentation

Use one shared adaptive presentation helper that returns the form result to the caller. At narrow widths, show a safe-area-aware, scrollable bottom sheet that adjusts for the keyboard. At desktop widths, show a centered dialog with a constrained width and bounded scroll area. Create and edit entry points use the same presentation path. Dismissing the modal returns `null` and performs no save; a valid submit returns the existing domain object to the caller.

Vehicle creation from the garage and vehicle editing from details stay in their current parent contexts. Maintenance create/edit stays attached to the selected vehicle details context. Do not route these forms through `MaterialPageRoute`.

## Form layout

Use the existing theme and palette, clear headings and grouped sections, consistent field spacing, and a visible primary save action. Keep secondary cancel/dismiss behavior obvious and preserve scrolling when the keyboard is open. Use a single-column layout on narrow windows and a compact two-column layout only for fields that remain readable on wider surfaces.

## Odometer input

Add a reusable numeric input formatter for Brazilian grouping (for example, `52300` displays as `52.300`). It accepts digits, updates separators during editing, and maps the selection/caret to the corresponding digit position. Before constructing domain objects, remove grouping separators and parse the value as an integer. Apply it to current vehicle odometer, service odometer, next recommended odometer, and the quick odometer dialog.

## Year validation

The optional manufacture year and required model year may not exceed `DateTime.now().year`. Show a field-level validation message and keep the form open on invalid submission. Historical years remain valid; no database migration is needed.

## Testing

Widget tests should open the forms through their real modal presentation helper, verify mobile sheet and desktop dialog behavior, cancel and submit results, check odometer grouping and parsed integers (including cursor-safe edits), and reject future years while accepting the current year.
