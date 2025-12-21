# Comprehensive Permissions List for Shareek Salon App

This document defines all permissions required to control access to various features in the salon management application.

## Permission Structure

Each permission follows this structure:
# Permissions Reference — Shareek Salon App

This document is an authoritative reference for the application's permission keys. It is generated from the `PermissionKey` enum so the key names and descriptions match the source of truth used by the app.

Permission structure

Each permission follows this structure (expressed as the enum constructor parameters):

```dart
PermissionKey.someKey(
  'permission_key',     // key
  'Display Name',       // title
  'Description',        // description
  'category',           // category
)
```

Notes:
- Use the `key` string when checking permissions from the backend or policy engine.
- If you need additional 'own' scoped permissions (e.g. `view_own_appointments`) add them to `PermissionKey` and update backend role mappings.

---

## Permissions (by category)

### Appointments (`appointments`)
- **view_appointments** — View Appointments — View all appointments/reservations
- **view_all_appointments** — View All Appointments — View all appointments/reservations for all users
- **create_appointment** — Create Appointment — Create new appointments for self
- **create_appointment_for_all_users** — Create Appointment for All Users — Create new appointments for any specialist
- **confirm_appointment** — Confirm Appointment — Confirm or complete appointments
- **cancel_appointment** — Cancel Appointment — Cancel or delete appointments

### Purchases (`purchases`)
- **view_purchases** — View Purchases — View all purchase records
- **view_all_purchases** — View All Purchases — View purchases across all users
- **create_purchase** — Create Purchase — Add new purchase invoices
- **create_purchase_for_all_users** — Create Purchase for All Users — Add purchase invoices for any user
- **cancel_purchase** — Cancel Purchase — Remove purchase records

### Team (`team`)
- **view_team** — View Team — View team members list
- **add_team_member** — Add Team Member — Add new specialists/staff
- **edit_team_member** — Edit Team Member — Modify team member information
- **manage_team_roles** — Manage Team Roles — Change user roles (specialist, supervisor, manager)
- **activate_deactivate_team** — Activate/Deactivate Team — Enable or disable team member accounts
- **view_team_details** — View Team Details — View detailed information about team members
- **manage_team_contracts** — Manage Team Contracts — Create and edit employment contracts
- **view_team_contracts** — View Team Contracts — View employment contracts
- **cancel_team_contracts** — Cancel Team Contracts — Terminate active contracts
- **manage_team_incentives_deductions** — Manage Team Incentives & Deductions — Add and modify incentive and deduction records
- **view_team_incentives_deductions** — View Team Incentives & Deductions — View incentive and deduction records

### Reports (`reports`)
- **view_general_reports** — View General Reports — Access general financial overview
- **view_financial_reports** — View Financial Reports — View detailed financial reports
- **view_purchase_reports** — View Purchase Reports — View purchase analytics and reports
- **view_team_reports** — View Team Reports — View team performance and financial reports
- **view_own_reports** — View Own Reports — View personal performance reports
- **view_salon_revenue** — View Salon Revenue — View total salon revenue data
- **view_specialist_revenue** — View Specialist Revenue — View individual specialist revenue
- **export_reports** — Export Reports — Export report data
- **view_commission_reports** — View Commission Reports — View commission calculations
- **view_salary_reports** — View Salary Reports — View salary information

### Services (`services`)
- **view_services** — View Services — View salon services list
- **create_service** — Create Service — Add new services
- **edit_service** — Edit Service — Modify existing services

### Settings (`settings`)
- **view_salon_settings** — View Salon Settings — View salon configuration
- **edit_salon_settings** — Edit Salon Settings — Modify salon information and settings
- **view_working_hours** — View Working Hours — View salon working hours
- **edit_working_hours** — Edit Working Hours — Set salon working hours
- **manage_subscription** — Manage Subscription — Upgrade or modify subscription

### POS (`pos`)
- **view_pos_devices** — View POS Devices — View connected POS devices
- **change_active_pos_device** — Change Active POS Device — Switch between active POS devices

---

## Role permission sets

Below are suggested permission sets for the requested roles, using the exact keys defined in `PermissionKey`. Adjust as needed to match your backend role mappings.

1) Supervisor
- `view_appointments`
- `view_all_appointments`
- `create_appointment`
- `create_appointment_for_all_users`
- `confirm_appointment`
- `cancel_appointment`
- `view_team`
- `view_team_details`
- `view_purchases`
- `view_all_purchases`
- `create_purchase`
- `view_working_hours`
- `view_pos_devices`
- `change_active_pos_device`

1) Appointment Manager
- `view_appointments`
- `view_all_appointments`
- `create_appointment`
- `create_appointment_for_all_users`
- `confirm_appointment`
- `cancel_appointment`
- `view_team`
- `view_services`
- `view_working_hours`
- `view_pos_devices`
- `change_active_pos_device`

1) Purchases Manager
- `view_purchases`
- `view_all_purchases`
- `create_purchase`
- `create_purchase_for_all_users`
- `cancel_purchase`

1) Specialist (default)
- `view_appointments`
- `create_appointment`
- `confirm_appointment`
- `cancel_appointment`
- `view_purchases`
- `create_purchase`
- `view_services`