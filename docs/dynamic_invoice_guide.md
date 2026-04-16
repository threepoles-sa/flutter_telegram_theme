# Dynamic Invoice Template JSON Guide

`InvoiceTemplate.fromJson` reads invoice templates from JSON, and `InvoiceHelper.createCustomInvoiceFromJson` renders them into a PDF.

The current schema is built around four top-level areas:

- `settings`: page format, language, and shared branding
- `header`: ordered nodes rendered at the top of the document body
- `content`: ordered nodes rendered after the header
- `footer`: ordered nodes rendered at the end

For `a4` templates, `footer` is rendered as the last-page footer of the PDF. For `small` templates, `footer` is appended directly after the body content.

## Top-Level Schema

```json
{
  "id": "reservation-invoice-a4",
  "name": "Reservation Invoice A4",
  "settings": {
    "pageFormat": "a4",
    "language": "ar",
    "primaryColor": "#AFD3CE",
    "logoImage": "assets/images/logo.png",
    "footerLogoImage": "assets/images/Shareek_titled_logo.png"
  },
  "header": [],
  "content": [],
  "footer": []
}
```

## Settings

| Field             | Type     | Required | Description                                                                      |
| ----------------- | -------- | -------- | -------------------------------------------------------------------------------- |
| `pageFormat`      | `String` | No       | `a4` or `small`. Defaults to `a4`.                                               |
| `language`        | `String` | No       | Controls text direction and translation lookup. Defaults to `ar`.                |
| `primaryColor`    | `String` | No       | Hex color used as the template accent. Defaults to the app primary color.        |
| `logoImage`       | `String` | No       | Asset path or HTTP/HTTPS URL used when no salon logo is provided at render time. |
| `footerLogoImage` | `String` | No       | Asset path or HTTP/HTTPS URL used by footer branding image widgets.              |

## Section Rules

- `header`, `content`, and `footer` must be arrays.
- Each array item must be a widget node with a `type` field.
- Nodes render in the same order they appear in JSON.
- Generic widgets can be nested via `child` or `children`.
- Invoice-specific widgets such as `reservation_header` and `reservation_summary_section` are leaf nodes and generate full sections internally.

## Shared Node Conventions

- `font_size`, `width`, `height`, `padding`, `border_width`, `border_radius`, and other size-like fields accept numbers.
- `font_weight` accepts `normal` or `bold`.
- `text_align` accepts `center`, `left`, `right`, or `justify`. Supported on `text`, `text_value`, and `reservation_meta_section`.
- Color fields such as `color`, `border_color`, `title_color`, and `header_background_color` accept hex colors like `#111827`.
- `child` accepts one widget node.
- `children` accepts an array of widget nodes.

## Supported Widget Types

### `text`
Static text. If `value` matches a known translation key, the translated label is rendered.

```json
{
  "type": "text",
  "value": "invoice_number",
  "font_size": 11,
  "font_weight": "bold",
  "text_align": "center",
  "color": "#111827"
}
```

### `text_value`
Dynamic text resolved from invoice data first, then from the translation map.

```json
{
  "type": "text_value",
  "value": "reservation_id",
  "font_size": 11,
  "font_weight": "normal",
  "text_align": "left"
}
```

### `image`
Renders an image. By default it uses the main salon logo image provider.

```json
{
  "type": "image",
  "source": "footer_logo",
  "width": 160,
  "height": 64
}
```

Valid `source` values:

- `salon_logo`
- `template_logo`
- `footer_logo`

Notes:

- `salon_logo` and `template_logo` currently resolve to the main logo image used for the invoice.
- `footer_logo` resolves to `settings.footerLogoImage`.

### `row`

```json
{
  "type": "row",
  "main_axis_alignment": "spaceBetween",
  "children": [
    {
      "type": "text",
      "value": "invoice_number",
      "font_weight": "bold"
    },
    {
      "type": "text_value",
      "value": "reservation_id"
    }
  ]
}
```

Valid `main_axis_alignment` values:

- `start`
- `end`
- `center`
- `spaceBetween`
- `spaceAround`
- `spaceEvenly`

### `column`

```json
{
  "type": "column",
  "children": [
    {
      "type": "text_value",
      "value": "salon_name",
      "font_weight": "bold"
    },
    {
      "type": "text_value",
      "value": "start_date_and_time"
    }
  ]
}
```

### `container`
Wrapper with optional `width`, `height`, `padding`, `alignment`, and `color`.

```json
{
  "type": "container",
  "padding": 8,
  "color": "#F9FAFB",
  "child": {
    "type": "text",
    "value": "total_price",
    "font_weight": "bold"
  }
}
```

### `padding`

```json
{
  "type": "padding",
  "padding": 12,
  "child": {
    "type": "text",
    "value": "created_by"
  }
}
```

### `align`

```json
{
  "type": "align",
  "alignment": "center",
  "child": {
    "type": "image",
    "width": 48,
    "height": 48
  }
}
```

Valid `alignment` values:

- `top_left`
- `top_center`
- `top_right`
- `center_left`
- `center`
- `center_right`
- `bottom_left`
- `bottom_center`
- `bottom_right`

### `sized_box`

```json
{
  "type": "sized_box",
  "height": 16
}
```

### `expanded`

```json
{
  "type": "expanded",
  "flex": 2,
  "child": {
    "type": "text_value",
    "value": "salon_name"
  }
}
```

### `center`

```json
{
  "type": "center",
  "child": {
    "type": "text",
    "value": "total_price"
  }
}
```

### `vertical_space`

```json
{
  "type": "vertical_space",
  "height": 18
}
```

### `horizontal_space`

```json
{
  "type": "horizontal_space",
  "width": 12
}
```

### `horizontal_line`

```json
{
  "type": "horizontal_line",
  "color": "#E5E7EB",
  "height": 1
}
```

### `spacer`

```json
{
  "type": "spacer"
}
```

### `services_table`
Builds a generic tabular list from `invoiceData.servicesPackages` and `invoiceData.services`.

```json
{
  "type": "services_table",
  "border_color": "#D1D5DB",
  "border_width": 1,
  "header_alignment": "center",
  "header_font_size": 10,
  "header_font_weight": "bold",
  "header_text_color": "#5756D2",
  "cell_alignment": "center",
  "cell_font_size": 9,
  "cell_text_color": "#111827",
  "header_titles": {
    "service_price": "service_price",
    "service_name": "service_name",
    "service_counter": "service_counter"
  }
}
```

### `financial_row`
Generic summary row with a label and a money value.

```json
{
  "type": "financial_row",
  "label": "total_price",
  "amount": "total_price",
  "currency": "currency",
  "font_size": 11,
  "value_font_color": "#5756D2"
}
```

## Invoice-Specific Widget Types

These widgets were added to reproduce the fixed `_buildReservationInvoicePdfBytes` A4 output exactly.

### `reservation_header`
Builds the standard A4 invoice header: salon logo, salon name, invoice number, and invoice date/time.

```json
{
  "type": "reservation_header",
  "logo_height": 100,
  "logo_spacing": 8,
  "salon_name_font_size": 20,
  "salon_name_color": "#064E3B",
  "salon_name_spacing": 4,
  "title_font_size": 22,
  "title_color": "#000000",
  "title_spacing": 4,
  "subtitle_font_size": 12,
  "subtitle_color": "#6B7280"
}
```

Supported fields:

- `logo_height`
- `logo_width`
- `logo_spacing` — vertical gap between logo image and salon name
- `salon_name_font_size`
- `salon_name_color`
- `salon_name_spacing` — vertical gap below salon name
- `title_font_size`
- `title_color`
- `title_spacing` — vertical gap below invoice number
- `subtitle_font_size`
- `subtitle_color`

### `reservation_items_section`
Builds the fixed two-column item section used by the A4 invoice. It lists services and packages as item rows with price on the left column.

```json
{
  "type": "reservation_items_section",
  "header_background_color": "#D0E4E1",
  "border_color": "#E5E7EB",
  "row_border_width": 1,
  "service_name_label": "service_name",
  "service_price_label": "service_price",
  "discount_label": "الخصم",
  "header_font_size": 13,
  "row_font_size": 12,
  "column_spacing": 16
}
```

Supported fields:

- `header_background_color`
- `border_color` — applied to header border and all row side/bottom borders
- `row_border_width` — width in points for row side and bottom borders
- `service_name_label` — translation key or literal string for the service column header
- `service_price_label` — translation key or literal string for the price column header
- `discount_label` — literal string or translation key for the inline discount sub-row label
- `header_font_size`
- `row_font_size`
- `column_spacing` — horizontal gap between the service name and price columns

Notes:

- Rows are generated from `invoiceData.servicesPackages` followed by `invoiceData.services`.
- Discount subrows only appear when an item discount is greater than zero.

### `reservation_summary_section`
Builds the right-aligned bordered summary card used in the fixed A4 invoice.

```json
{
  "type": "reservation_summary_section",
  "width": 300,
  "border_color": "#E5E7EB",
  "border_radius": 4,
  "total_background_color": "#D0E4E1",
  "subtotal_label": "المجموع",
  "discount_label": "الخصم",
  "discount_label_color": "#6B7280",
  "discount_value_color": "#6B7280",
  "total_before_tax_label": "الإجمالي قبل الضريبة",
  "tax_label": "الضريبة",
  "cash_label": "cash",
  "card_label": "credit_card",
  "total_label": "الإجمالي",
  "total_font_size": 14
}
```

Supported fields:

- `width`
- `border_color` — outer container border and total row top divider
- `border_radius`
- `total_background_color` — background of the total row at the bottom of the card
- `subtotal_label`
- `discount_label` — literal string; do not use a dynamic value key here
- `discount_label_color` — hex color for the discount row label; defaults to muted (`#6B7280`)
- `discount_value_color` — hex color for the discount row amount; defaults to muted (`#6B7280`)
- `total_before_tax_label`
- `tax_label`
- `cash_label` — translation key or literal
- `card_label` — translation key or literal
- `total_label` — literal string; do not use a dynamic value key here
- `total_font_size` — font size for the total label; defaults to `14`

Notes:

- The section computes and renders subtotal, discount, total before tax, tax, cash amount, card amount, and final total.
- Discount, tax, cash, and card rows are only shown when their values are greater than zero.
- Tax is displayed with the computed percentage, for example `الضريبة (15%)`.

### `reservation_meta_section`
Builds the trailing specialist row used below the summary card.

```json
{
  "type": "reservation_meta_section",
  "specialist_label": "created_by",
  "font_size": 13,
  "font_weight": "normal",
  "color": "#000000"
}
```

Supported fields:

- `specialist_label` — translation key or literal string prepended before the specialist name
- `font_size`
- `font_weight` — `normal` or `bold`
- `color`

## Available Dynamic Value Keys

Use these keys with `text_value`, `financial_row.amount`, label fields that resolve through `_resolveTextValue`, and other generic value-based nodes:

- `salon_name`
- `creator_name`
- `specialist_name`
- `reservation_id`
- `start_date`
- `start_time`
- `start_date_and_time`
- `actual_price`
- `discount`
- `subtotal`
- `tax_amount`
- `total_before_tax`
- `total_price`
- `total_amount`
- `total_price_cash`
- `total_price_credit`
- `tax`
- `tax_percentage`
- `payment_method`
- `currency`

## Notes on Label Fields

Several fields in invoice-specific widgets accept either a **translation key** or a **literal Arabic/English string**. The renderer calls `_resolveTextValue`, which first checks the dynamic value map (e.g. `discount` → actual discount amount), then the translation map (e.g. `cash` → `نقدي`), then returns the raw string.

To avoid accidentally rendering a numeric amount instead of a label, use literal Arabic strings for `discount_label` and `total_label` in `reservation_summary_section` and `reservation_items_section`.

## Current A4 Example

This is the current A4 template used by the invoice templates screen.

```json
{
  "id": "reservation-invoice-a4",
  "name": "Reservation Invoice A4",
  "settings": {
    "pageFormat": "a4",
    "language": "ar",
    "primaryColor": "#AFD3CE",
    "footerLogoImage": "assets/images/Shareek_titled_logo.png"
  },
  "header": [
    {
      "type": "reservation_header",
      "logo_height": 100,
      "logo_spacing": 8,
      "salon_name_font_size": 20,
      "salon_name_color": "#064E3B",
      "salon_name_spacing": 4,
      "title_font_size": 22,
      "title_color": "#000000",
      "title_spacing": 4,
      "subtitle_font_size": 12,
      "subtitle_color": "#6B7280"
    },
    {
      "type": "vertical_space",
      "height": 18
    }
  ],
  "content": [
    {
      "type": "reservation_items_section",
      "header_background_color": "#D0E4E1",
      "border_color": "#E5E7EB",
      "row_border_width": 1,
      "service_name_label": "service_name",
      "service_price_label": "service_price",
      "discount_label": "الخصم",
      "header_font_size": 13,
      "row_font_size": 12,
      "column_spacing": 16
    },
    {
      "type": "vertical_space",
      "height": 48
    },
    {
      "type": "reservation_summary_section",
      "width": 300,
      "border_color": "#E5E7EB",
      "border_radius": 4,
      "total_background_color": "#D0E4E1",
      "subtotal_label": "المجموع",
      "discount_label": "الخصم",
      "discount_label_color": "#6B7280",
      "discount_value_color": "#6B7280",
      "total_before_tax_label": "الإجمالي قبل الضريبة",
      "tax_label": "الضريبة",
      "cash_label": "cash",
      "card_label": "credit_card",
      "total_label": "الإجمالي",
      "total_font_size": 14
    },
    {
      "type": "vertical_space",
      "height": 18
    },
    {
      "type": "reservation_meta_section",
      "specialist_label": "created_by",
      "font_size": 13,
      "font_weight": "normal",
      "color": "#000000"
    }
  ],
  "footer": [
    {
      "type": "text",
      "value": "شكراً لزيارتكم.",
      "font_size": 16,
      "font_weight": "bold",
      "text_align": "center",
      "color": "#59A096"
    },
    {
      "type": "vertical_space",
      "height": 30
    },
    {
      "type": "text",
      "value": "مدعوم بواسطة",
      "font_size": 14,
      "font_weight": "bold",
      "text_align": "center",
      "color": "#000000"
    },
    {
      "type": "vertical_space",
      "height": 8
    },
    {
      "type": "image",
      "source": "footer_logo",
      "height": 64
    }
  ]
}
```

## Usage

```dart
final InvoiceTemplate template = InvoiceTemplate.fromJson(templateJson);

await invoiceHelper.createCustomInvoice(
  context: context,
  template: template,
  invoiceData: invoiceData,
);
```

Or directly from raw JSON:

```dart
await invoiceHelper.createCustomInvoiceFromJson(
  context: context,
  templateJson: templateJson,
  invoiceData: invoiceData,
);
```