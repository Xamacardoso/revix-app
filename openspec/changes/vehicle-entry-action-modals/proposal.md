# Vehicle and maintenance forms in modals

## Why

Vehicle creation/editing and maintenance creation/editing currently navigate to full pages. Their long forms interrupt the context of the garage or selected vehicle, and odometer fields do not show Brazilian thousands separators while being entered. Vehicle year fields also accept future years.

## What changes

- Present vehicle and maintenance create/edit forms in adaptive modal surfaces: scrollable bottom sheets on mobile and centered dialogs on desktop.
- Rework both forms with clearer grouping, hierarchy, and persistent save/cancel actions suited to each screen size.
- Format every odometer input with `.` as the thousands separator while preserving numeric integer values in domain and storage.
- Reject manufacture or model years later than the current calendar year.

## Capabilities

### New capabilities

- `vehicle-entry-action-modals`: Modal create/edit flows and validated, legible vehicle/maintenance inputs.

### Modified capabilities

None.

## Out of scope

- Changes to the SQLite schema, repository contracts, maintenance ownership, or odometer confirmation rules.
- Formatting cost fields or changing their currency semantics.
