# Force Update Salon Shifts - Implementation Guide

## Overview
This document explains the implementation of handling 422 validation errors when replacing specialist working hours that exceed salon shift boundaries.

## Feature Description
When a specialist's working hours are modified to times that fall outside the salon's shift boundaries (start before salon shift start or end after salon shift end), the API returns a **422 validation error**. This implementation:

1. Detects the 422 error when calling `replaceSpecialistWorkingHours`
2. Shows a confirmation dialog to the user asking if they want to update the salon's shifts to match
3. If confirmed, retries the request with `forceUpdate=true` parameter
4. Automatically saves the specialist's hours after successful force update

## Architecture

### 1. Data Model
A private data class `_PendingForceUpdateData` holds information about the failed operation:

```dart
class _PendingForceUpdateData {
  final String specialistId;
  final String excludedShiftId;
  final DateTime startTime;
  final DateTime endTime;
}
```

### 2. State Management
Added `pendingForceUpdateData` field to `OpeningHoursState`:
- Stores pending retry information when 422 error occurs
- Cleared after successful retry or user cancellation
- Included in `copyWith` method with `clearPendingForceUpdateData` flag

### 3. Cubit Methods

#### `_replaceSpecialistWorkingHoursWithRetry`
- Calls `replaceSpecialistWorkingHours` repository method
- On 422 error (if not already force update):
  - Emits state with `pendingForceUpdateData`
  - Returns Left with error
- On success: Returns Right
- On other errors: Returns Left with error

#### `retryForceUpdateWorkingHours`
- Called when user confirms force update
- Retrieves pending data from state
- Clears pending data
- Retries with `forceUpdate=true`
- On success: Automatically calls `saveSpecialistWorkingHours`
- Returns Either<String, void>

#### `cancelForceUpdate`
- Called when user cancels/dismisses dialog
- Clears `pendingForceUpdateData` from state

### 4. Modified Flow in `saveSpecialistWorkingHours`

**Before:**
```dart
operations.add(_salonRepository.replaceSpecialistWorkingHours(...));
// Wait for all operations together
```

**After:**
```dart
// Execute replace operations individually with retry logic
for (final replace in changes.periodsToReplace) {
  final result = await _replaceSpecialistWorkingHoursWithRetry(...);
  if (result.isLeft()) {
    // Handle error immediately (422 triggers dialog via state)
    return Left(errorMsg);
  }
}
// Other operations (delete/exclude) still batched
```

## UI Integration

### BlocListener Setup
The view should listen to `pendingForceUpdateData` changes:

```dart
BlocListener<OpeningHoursCubit, OpeningHoursState>(
  listenWhen: (previous, current) =>
      current.pendingForceUpdateData != null &&
      previous.pendingForceUpdateData != current.pendingForceUpdateData,
  listener: (context, state) {
    if (state.pendingForceUpdateData != null) {
      _showForceUpdateDialog(context, state.pendingForceUpdateData!);
    }
  },
  child: ...
)
```

### Dialog Implementation

```dart
void _showForceUpdateDialog(BuildContext context, _PendingForceUpdateData data) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      title: Text('Update Salon Shifts?'),
      content: Text(
        'The specialist\'s shift time exceeds the salon\'s shift boundaries. '
        'Would you like to update the salon shift to match?'
      ),
      actions: [
        TextButton(
          onPressed: () {
            context.read<OpeningHoursCubit>().cancelForceUpdate();
            Navigator.pop(context);
          },
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            Navigator.pop(context);
            final result = await context
                .read<OpeningHoursCubit>()
                .retryForceUpdateWorkingHours(data.specialistId);
            
            result.fold(
              (error) => // Show error message
              (_) => // Show success message
            );
          },
          child: Text('Update Salon Shift'),
        ),
      ],
    ),
  );
}
```

## API Contract

### replaceSpecialistWorkingHours Parameters
- `userId`: Specialist ID
- `excludedShiftId`: ID of the salon shift being replaced
- `startTime`: New shift start time
- `endTime`: New shift end time
- `forceUpdate`: Boolean flag (default: false)
  - `false`: Validates against salon boundaries, returns 422 if exceeds
  - `true`: Updates salon shift boundaries to accommodate specialist's times

### Error Responses
- **422 Unprocessable Entity**: Shift times exceed salon boundaries
  - Triggers force update dialog
  - Only occurs when `forceUpdate=false`
- **Other errors**: Display error message normally

## Translation Keys Needed

Add these to your translation files:

```json
{
  "specialist_shift_exceeds_salon_boundary": "The specialist's shift time exceeds the salon's shift boundaries.",
  "update_salon_shift_question": "Would you like to update the salon shift to match?",
  "update_salon_shift": "Update Salon Shift",
  "specialist_hours_updated_successfully": "Specialist working hours updated successfully"
}
```

## Flow Diagram

```
1. User modifies specialist shift to 08:00-20:00
2. Salon shift is 09:00-18:00
3. User saves specialist hours
4. API call: replaceSpecialistWorkingHours(forceUpdate=false)
5. API returns 422 error
6. Cubit detects 422, emits state with pendingForceUpdateData
7. UI shows confirmation dialog
8. User clicks "Update Salon Shift"
9. UI calls cubit.retryForceUpdateWorkingHours(specialistId)
10. Cubit clears pending data
11. Cubit calls replaceSpecialistWorkingHours(forceUpdate=true)
12. API updates salon shift 08:00-20:00 and specialist shift
13. Cubit automatically calls saveSpecialistWorkingHours
14. Success message shown to user
```

## Testing Scenarios

1. **Normal case**: Specialist shift within salon boundaries → No dialog
2. **Start before**: Specialist starts at 07:00, salon at 09:00 → Dialog shown
3. **End after**: Specialist ends at 20:00, salon at 18:00 → Dialog shown
4. **Both exceed**: Specialist 07:00-20:00, salon 09:00-18:00 → Dialog shown
5. **User cancels**: Dialog dismissed, pending data cleared, no retry
6. **User confirms**: Salon shift updated, specialist hours saved
7. **Force update fails**: Error message shown to user
8. **Multiple specialists**: Each triggers separate dialog if needed

## Error Handling

### Scenario 1: 422 on First Attempt
- State emitted with pending data
- Dialog shown
- User interaction required

### Scenario 2: 422 on Force Update
- Should not happen (API should accept force update)
- If occurs: Show error, clear pending data

### Scenario 3: Network Error
- Standard error handling
- No dialog shown
- Error message displayed

### Scenario 4: User Cancels
- Pending data cleared
- No retry attempted
- User can manually retry save operation

## Backwards Compatibility

- Existing code paths remain unchanged
- Only affects `replaceSpecialistWorkingHours` operations
- Delete and exclude operations unaffected
- Dialog only shows when 422 occurs

## Notes

- The `forceUpdate` parameter was already in the repository method signature
- The cubit now properly handles the 422 error case
- The flow ensures salon boundaries are only updated with user consent
- Automatic save after force update ensures data consistency
