# Payment Service

A reusable service for handling NearPay payment operations across different modules in the ShareekMobile app.

## Overview

The `PaymentService` provides a clean, centralized way to handle payment operations, particularly for NearPay integration. It can be used from both new reservation creation and pending reservation retry scenarios.

## Key Features

### 1. Centralized Payment Processing
- Single entry point for NearPay payments
- Consistent error handling across modules
- Reusable payment logic

### 2. Payment Retry Support
- Handles payment retries for failed transactions
- Automatic NearPay initialization for retry scenarios
- Clear result types for success/failure states

### 3. Device Management
- POS device status checking
- NearPay initialization and readiness validation

## Usage

### Basic Payment Processing

```dart
// Process a payment for a reservation
final String? result = await PaymentService.instance.processNearPayPayment(
  context: context,
  reservation: reservation,
);

if (result == null) {
  // Payment successful
} else {
  // Payment failed, `result` contains error message
}
```

### Payment Retry Flow

```dart
// Retry a failed payment
final PaymentResult result = await PaymentService.instance.retryPaymentForReservation(
  context: context,
  reservation: reservation,
);

switch (result) {
  case PaymentSuccess():
    // Handle successful payment
    break;
  case PaymentFailure(errorMessage: final msg):
    // Handle failure with error message
    break;
  case PaymentInitializationFailed(errorMessage: final msg):
    // Handle NearPay initialization failure
    break;
}
```

### Check Device Status

```dart
// Check if current device is registered as POS
final bool isPosDevice = await PaymentService.instance.isCurrentDevicePos(
  context: context,
);
```

## UI Components

### PaymentRetryBottomSheet

A reusable bottom sheet for handling payment retry operations:

```dart
PaymentRetryBottomSheet.show(
  context: context,
  reservation: reservation,
  errorMessage: 'Payment failed message',
  onSuccess: () {
    // Handle successful retry
  },
);
```

## Integration Points

### New Reservation Module
- `handleNearPayPayment()` now uses `PaymentService.instance.processNearPayPayment()`
- Payment retry logic uses `PaymentRetryBottomSheet` for consistent UI
- Simplified error handling with centralized service

### Pending Reservations Module
- Can use the same `PaymentService.instance.retryPaymentForReservation()` method
- UI can leverage `PaymentRetryBottomSheet` for consistent experience

## Result Types

### PaymentResult
A sealed class with three possible states:
- `PaymentSuccess`: Payment completed successfully
- `PaymentFailure`: Payment failed with error message
- `PaymentInitializationFailed`: NearPay setup failed

### Benefits
- Type-safe result handling
- Clear distinction between different failure types
- Improved error handling and user experience

## Error Handling

The service provides comprehensive error handling:
1. **Network/API Errors**: Captured and returned as error messages
2. **Permission Errors**: Detected during NearPay initialization
3. **Device Errors**: POS device registration and capability issues
4. **SDK Errors**: NearPay SDK initialization and operation failures

## Thread Safety

- All methods are async and handle context checking
- Proper state management for UI updates
- Safe to call from different modules simultaneously

## Future Enhancements

1. **Payment Analytics**: Add payment event tracking
2. **Offline Support**: Handle offline payment scenarios
3. **Multiple Payment Providers**: Extend beyond NearPay
4. **Payment History**: Track and store payment attempts
