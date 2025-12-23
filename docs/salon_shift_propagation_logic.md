# Salon Shift Propagation Logic

## Overview
This document describes the refactored logic for propagating salon shift changes to specialists in the Opening Hours management system.

## Core Principle
When salon working hours are modified (add/update/remove shifts or change day status), these changes automatically propagate to specialists **only if they don't have custom shifts** for that day.

## Key Components

### 1. Shift Type Detection
Shifts are categorized using the `PeriodType` enum:
- **`PeriodType.customUserShift`**: Custom shifts created specifically for a specialist
- **`PeriodType.salonShift`**: Shifts copied from salon defaults to specialists

Detection logic:
```dart
bool hasCustomShifts = periods.any(
  (Period p) => p.type == PeriodType.customUserShift || p.type?.isCustomUserShift == true,
);
```

### 2. Consolidated Propagation Method
All salon changes now use a single method: `_applyAllSalonChangesToSpecialists()`

This method:
- Takes the salon day index, new salon day data, and optionally a removed period
- Returns updated specialist data **without emitting state**
- Handles three scenarios:
  1. **Days without custom shifts**: Replace entire day with salon defaults
  2. **Days with custom shifts**: Update only salon-shift type periods
  3. **Period removal**: Remove matching salon-shift periods from specialists

```dart
Map<String, List<WeekDay>> _applyAllSalonChangesToSpecialists(
  int dayIndex,
  WeekDay newSalonDay, {
  Period? removedPeriod,
})
```

### 3. Single Emit Pattern
Each salon operation now follows this pattern:

```dart
void salonOperation(...) {
  // 1. Update salon data
  final List<WeekDay> weekDays = ...;
  weekDays[index] = updatedDay;
  
  // 2. Get consolidated specialist updates (no emit)
  final Map<String, List<WeekDay>> updatedSpecialists =
      _applyAllSalonChangesToSpecialists(index, weekDays[index], removedPeriod: ...);
  
  // 3. Single emit with both salon and specialist updates
  emit(state.copyWith(
    weekDays: weekDays,
    specialistWeekDays: updatedSpecialists,
  ));
  
  // 4. Validation after emit
  _isWeekDayValid(weekDays[index], index);
  _validateAffectedSpecialists(updatedSpecialists, index);
}
```

### 4. Batch Validation
A helper method validates all affected specialists after propagation:

```dart
void _validateAffectedSpecialists(
  Map<String, List<WeekDay>> updatedSpecialists,
  int dayIndex,
)
```

## Operations Covered

### Add Period
- Adds new shift to salon day
- Propagates to all specialists without custom shifts
- Salon shift type automatically assigned to propagated periods

### Remove Period
- Removes shift from salon day
- Removes matching salon-shift periods from specialists
- Custom shifts remain untouched

### Update Period (Time Change)
- Updates shift times on salon day
- Updates matching salon-shift periods in specialists
- Custom shifts remain untouched

### Change Day Status (Open/Close)
- Toggles day open/close status
- Syncs status to specialists without custom shifts
- When closing: removes salon-shift periods, keeps custom shifts

## UI Behavior

### Specialist Working Hours Card
The specialist card displays periods with the following logic:

1. **Deduplication**: Uses period ID or time-window as key to prevent duplicates
2. **Conditional Hiding**: If a day has custom shifts, excluded salon shifts are hidden
3. **Local Tracking**: `_locallyExcluded` map tracks excluded shifts for immediate UI feedback
4. **Delete Action**: Adds shift to excluded list and calls `onRemovePeriod`
5. **Return Action**: Removes from excluded list and calls `onReturnExcludedShifts`

## Benefits of Refactored Logic

1. **Single Source of Truth**: One method handles all propagation scenarios
2. **Performance**: One state emission per operation instead of multiple
3. **Consistency**: All operations follow the same pattern
4. **Maintainability**: Easier to understand and modify
5. **Type Safety**: Explicit use of `PeriodType` enum prevents detection errors
6. **Testability**: Pure function design makes unit testing easier

## Migration from Old Logic

### Old Approach (Deprecated)
- Multiple separate propagation methods:
  - `_syncSalonDayToSpecialists`
  - `_propagateSalonPeriodUpdated`
  - `_propagateSalonPeriodRemoved`
  - `_propagateSalonDayStatusChanged`
- Each method called `emit()` separately
- Multiple state emissions per operation
- ID-based custom shift detection

### New Approach (Current)
- Single consolidated method: `_applyAllSalonChangesToSpecialists`
- Returns data without emitting
- One emit per operation
- `PeriodType`-based shift detection
- Explicit type marking on all periods

## Testing Checklist

- [ ] Add salon shift → Verify specialists get it
- [ ] Modify salon shift time → Verify specialists updated
- [ ] Remove salon shift → Verify removed from specialists
- [ ] Toggle salon day status → Verify specialists synced
- [ ] Add custom shift to specialist → Verify salon changes stop propagating to that day
- [ ] Remove custom shift from specialist → Verify salon defaults restored
- [ ] Delete salon shift from specialist card → Verify excluded from view
- [ ] Return excluded shift → Verify restored to view
- [ ] Check no duplicate periods displayed
- [ ] Verify validation runs after each operation
