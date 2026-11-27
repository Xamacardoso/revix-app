# Vehicle and maintenance entry forms

## Requirements

### Requirement: Keep vehicle and maintenance entry in modal context

The application SHALL present vehicle and maintenance create/edit forms in modal surfaces without navigating to a separate form page.

#### Scenario: Create or edit a vehicle

- **WHEN** a user starts creating a vehicle from the garage or editing one from its details
- **THEN** the form opens as a scrollable bottom sheet on a narrow/mobile layout or a centered dialog on a desktop layout
- **AND** submitting a valid form returns the vehicle to the existing caller
- **AND** dismissing the modal leaves persisted data unchanged

#### Scenario: Create or edit a maintenance action

- **WHEN** a user starts creating or editing a maintenance record from vehicle details
- **THEN** the form opens in the same responsive modal style
- **AND** submitting a valid form returns the record to the vehicle details flow
- **AND** dismissing the modal leaves persisted data unchanged

### Requirement: Format odometer values while editing

All odometer input fields SHALL display Brazilian thousands grouping while retaining an integer value for domain and persistence.

#### Scenario: Enter a value with thousands grouping

- **WHEN** a user types `52300` in an odometer field
- **THEN** the field displays `52.300`
- **AND** saving the form returns the integer `52300`
- **AND** editing digits around the separator keeps the caret at the corresponding digit position

### Requirement: Reject future vehicle years

Vehicle manufacture and model years SHALL NOT be later than the current calendar year.

#### Scenario: Enter a future year

- **WHEN** a user submits a vehicle with a manufacture or model year greater than the current year
- **THEN** the corresponding field displays a validation error
- **AND** the modal remains open without returning or saving the vehicle

#### Scenario: Enter the current year

- **WHEN** a user submits a vehicle whose entered years are no later than the current year
- **THEN** the year fields pass validation
