# 📊 Dashboard Statistics Documentation

This document describes the dashboard statistics used in the application, including their purpose and a sample API response. These values are typically consumed by mobile or web clients to render the home dashboard.

---

## 🧾 Metrics Overview

### 1️⃣ Today Appointments

**Description:**
Number of appointments scheduled **for the current day**.

**Purpose:**
Helps the user understand today’s workload.

---

### 2️⃣ Today Sale

**Description:**
Total sales amount generated **today**.

**Purpose:**
Provides quick insight into daily revenue.

---

### 3️⃣ Monthly Income

**Description:**
Total gross income generated during the **current month**.

**Purpose:**
Used to track monthly performance.

---

### 4️⃣ Net Income

**Description:**
Actual income after deducting expenses, refunds, commissions, or taxes from the gross income.

**Formula (example):**
`Net Income = Monthly Income - Expenses - Refunds - Taxes`

**Purpose:**
Reflects the real profit earned by the business.

---

### 5️⃣ Total Clients

**Description:**
Total number of registered or active clients.

Additional timeline variants:

- `today_total_clients`: Number of clients active/registered today.
- `monthly_total_clients`: Number of clients registered/active during the current month.

**Purpose:**
Measures customer base growth.

---

### 6️⃣ Cancelled Appointments

**Description:**
Number of appointments that were cancelled.

Additional timeline variants:

- `today_cancelled_appointments`: Number of appointments cancelled today.
- `monthly_cancelled_appointments`: Number of appointments cancelled during the current month.

**Purpose:**
Helps analyze cancellations and service quality.

---

### 7️⃣ Total Appointments

**Description:**
Total number of appointments created regardless of status.

Additional timeline variants:

- `today_total_appointments`: Number of appointments created today.
- `monthly_total_appointments`: Number of appointments created during the current month.

**Purpose:**
Shows overall system usage.

---

### 8️⃣ Pending Amount

**Description:**
Total unpaid amount that clients still owe.

Additional timeline variants:

- `today_pending_amount`: Total unpaid amount for invoices created or due today.
- `monthly_pending_amount`: Total unpaid amount accumulated during the current month.

**Purpose:**
Used for financial follow-ups and cash flow tracking.

---

## 📦 Example API JSON Response

```json
{
  "today_appointments": 0,
  "today_sale": 0,
  "monthly_income": 0,
  "net_income": 0,
  "today_total_clients": 1,
  "monthly_total_clients": 1,
  "today_cancelled_appointments": 0,
  "monthly_cancelled_appointments": 0,
  "today_total_appointments": 0,
  "monthly_total_appointments": 0,
  "today_pending_amount": 0.00,
  "monthly_pending_amount": 0.00
}
```

---

## ✅ Notes & Best Practices

* All numeric values should be returned as **numbers**, not strings.
* Monetary fields should use **decimal / double** precision.
* API keys should remain **stable** to avoid breaking frontend bindings.
* Consider adding a `currency` field if multiple currencies are supported.
* For scalability, wrap this object inside a `data` field in future API versions.

## 🔤 Naming Convention

- **Non-dated metrics** should expose both `today_` and `monthly_` variants. Example: `today_total_appointments`, `monthly_total_appointments`.
- Keep numeric types as numbers (not strings) and use decimal/double precision for monetary values.
