# JSON Template Guide for `createCustomInvoice`

This guide explains how to create a JSON template for use with the `createCustomInvoice` function in the `InvoiceHelper` class. The JSON template defines the structure and content of the invoice.

---

## Template Structure

The JSON template consists of three main sections:
1. **Settings**: General settings for the invoice.
2. **Header**: The top section of the invoice.
3. **Content**: The main body of the invoice.
4. **Footer**: The bottom section of the invoice.

---

## Available Widgets and Parameters

### 1. `text`
Displays static text.

| Parameter     | Type   | Description                             |
| ------------- | ------ | --------------------------------------- |
| `value`       | String | The text to display.                    |
| `font_size`   | Number | Font size of the text.                  |
| `font_weight` | String | Font weight (`bold`, `normal`).         |
| `color`       | String | Hex color code for the text (optional). |

**Example**:
```json
{
    "text": {
        "value": "Invoice Number",
        "font_size": 10,
        "font_weight": "bold",
        "color": "#5756D2"
    }
}
```

---

### 2. `text_value`
Displays dynamic text from the invoice data.

| Parameter     | Type   | Description                                      |
| ------------- | ------ | ------------------------------------------------ |
| `value`       | String | Key to retrieve the value from the invoice data. |
| `font_size`   | Number | Font size of the text.                           |
| `font_weight` | String | Font weight (`bold`, `normal`).                  |
| `color`       | String | Hex color code for the text (optional).          |

**Example**:
```json
{
    "text_value": {
        "value": "reservation_id",
        "font_size": 8,
        "font_weight": "normal",
        "color": "#000000"
    }
}
```

---

### 3. `image`
Displays an image.

| Parameter | Type   | Description                    |
| --------- | ------ | ------------------------------ |
| `height`  | Number | Height of the image in pixels. |
| `width`   | Number | Width of the image in pixels.  |

**Example**:
```json
{
    "image": {
        "height": 50,
        "width": 50
    }
}
```

---

### 4. `row`
Displays a horizontal layout of widgets.

| Parameter             | Type   | Description                                                                                     |
| --------------------- | ------ | ----------------------------------------------------------------------------------------------- |
| `main_axis_alignment` | String | Alignment of children (`start`, `end`, `center`, `spaceBetween`, `spaceAround`, `spaceEvenly`). |
| `children`            | Array  | List of child widgets.                                                                          |

**Example**:
```json
{
    "row": {
        "main_axis_alignment": "spaceBetween",
        "children": [
            {
                "text": {
                    "value": "Left Text",
                    "font_size": 8
                }
            },
            {
                "text": {
                    "value": "Right Text",
                    "font_size": 8
                }
            }
        ]
    }
}
```

---

### 5. `column`
Displays a vertical layout of widgets.

| Parameter  | Type  | Description            |
| ---------- | ----- | ---------------------- |
| `children` | Array | List of child widgets. |

**Example**:
```json
{
    "column": {
        "children": [
            {
                "text": {
                    "value": "Top Text",
                    "font_size": 8
                }
            },
            {
                "text": {
                    "value": "Bottom Text",
                    "font_size": 8
                }
            }
        ]
    }
}
```

---

### 6. `services_table`
Displays a table of services.

| Parameter            | Type   | Description                                          |
| -------------------- | ------ | ---------------------------------------------------- |
| `border_color`       | String | Hex color code for the table border.                 |
| `border_width`       | Number | Width of the table border in pixels.                 |
| `header_alignment`   | String | Alignment of the header (`center`, `left`, `right`). |
| `header_font_size`   | Number | Font size of the header text.                        |
| `header_font_weight` | String | Font weight of the header text (`bold`, `normal`).   |
| `header_text_color`  | String | Hex color code for the header text.                  |
| `cell_alignment`     | String | Alignment of the cells (`center`, `left`, `right`).  |
| `cell_font_size`     | Number | Font size of the cell text.                          |

**Example**:
```json
{
    "services_table": {
        "border_color": "#5756D2",
        "border_width": 1,
        "header_alignment": "center",
        "header_font_size": 8,
        "header_font_weight": "bold",
        "header_text_color": "#5756D2",
        "cell_alignment": "center",
        "cell_font_size": 6
    }
}
```

---

### 7. `financial_row`
Displays a row of financial information.

| Parameter          | Type   | Description                         |
| ------------------ | ------ | ----------------------------------- |
| `label`            | String | Key for the label text.             |
| `amount`           | String | Key for the amount value.           |
| `currency`         | String | Key for the currency value.         |
| `value_font_color` | String | Hex color code for the amount text. |
| `font_size`        | Number | Font size of the text.              |

**Example**:
```json
{
    "financial_row": {
        "label": "total_price",
        "amount": "total_price",
        "currency": "currency",
        "value_font_color": "#5756D2",
        "font_size": 8
    }
}
```

---

### 8. `vertical_space`
Adds vertical spacing.

| Parameter | Type   | Description                             |
| --------- | ------ | --------------------------------------- |
| `height`  | Number | Height of the vertical space in pixels. |

**Example**:
```json
{
    "vertical_space": {
        "height": 18
    }
}
```

---

### 9. `horizontal_line`
Displays a horizontal line.

| Parameter | Type   | Description                   |
| --------- | ------ | ----------------------------- |
| `color`   | String | Hex color code for the line.  |
| `height`  | Number | Height of the line in pixels. |

**Example**:
```json
{
    "horizontal_line": {
        "color": "#5756D2",
        "height": 4
    }
}
```

---

### 10. `spacer`
Adds flexible spacing between widgets.

| Parameter | Type | Description          |
| --------- | ---- | -------------------- |
| None      |      | Adds flexible space. |

**Example**:
```json
{
    "spacer": {}
}
```

---

### 11. `align`
Aligns a child widget.

| Parameter   | Type   | Description                                                          |
| ----------- | ------ | -------------------------------------------------------------------- |
| `alignment` | String | Alignment of the child (`top_left`, `center`, `bottom_right`, etc.). |
| `child`     | Object | The child widget to align.                                           |

---

### 12. `padding`
Adds padding around a child widget.

| Parameter | Type   | Description                            |
| --------- | ------ | -------------------------------------- |
| `padding` | Number | Padding value (applies to all sides).  |
| `child`   | Object | The child widget to wrap with padding. |

---

### 13. `container`
Wraps a child widget in a container.

| Parameter | Type   | Description                                |
| --------- | ------ | ------------------------------------------ |
| `child`   | Object | The child widget to wrap in the container. |

---

## Example Template
```json
{
    "settings": {
        "language": "ar"
    },
    "header": {
        "column": {
            "children": [
                {
                    "image": {
                        "height": 50.0,
                        "width": 50.0
                    }
                },
                {
                    "vertical_space": {
                        "height": 18.0
                    }
                },
                {
                    "row": {
                        "main_axis_alignment": "spaceBetween",
                        "children": [
                            {
                                "column": {
                                    "children": [
                                        {
                                            "text": {
                                                "value": "invoice_number",
                                                "font_size": 6.0,
                                                "font_weight": "bold"
                                            }
                                        },
                                        {
                                            "text_value": {
                                                "value": "reservation_id",
                                                "font_size": 6.0
                                            }
                                        }
                                    ]
                                }
                            },
                            {
                                "text_value": {
                                    "value": "salon_name",
                                    "font_size": 10.0,
                                    "font_weight": "bold",
                                    "color": "#5756D2"
                                }
                            }
                        ]
                    }
                }
            ]
        }
    },
    "content": {
        "column": {
            "children": [
                {
                    "row": {
                        "children": [
                            {
                                "text": {
                                    "value": "date_time",
                                    "font_size": 6.0,
                                    "font_weight": "bold"
                                }
                            },
                            {
                                "spacer": {}
                            },
                            {
                                "text_value": {
                                    "value": "finish_date_and_time",
                                    "font_size": 6.0
                                }
                            }
                        ]
                    }
                },
                {
                    "services_table": {
                        "border_color": "#5756D2",
                        "border_width": 1.0,
                        "header_alignment": "center",
                        "header_font_size": 6.0,
                        "header_font_weight": "bold",
                        "header_text_color": "#5756D2",
                        "cell_alignment": "center",
                        "cell_font_size": 6.0
                    }
                },
                {
                    "column": {
                        "children": [
                            {
                                "financial_row": {
                                    "label": "actual_price",
                                    "amount": "actual_price",
                                    "currency": "currency",
                                    "value_font_color": "#5756D2",
                                    "font_size": 6.0
                                }
                            },
                            {
                                "financial_row": {
                                    "label": "total_price",
                                    "amount": "total_price",
                                    "currency": "currency",
                                    "value_font_color": "#5756D2",
                                    "font_size": 6.0
                                }
                            }
                        ]
                    }
                }
            ]
        }
    },
    "footer": {}
}
```

---

## Section Details

### 1. Settings
The `settings` section defines general settings for the invoice.

| Key        | Type   | Description                                 |
| ---------- | ------ | ------------------------------------------- |
| `language` | String | Language of the invoice (e.g., `ar`, `en`). |

---

### 2. Header
The `header` section defines the top part of the invoice. It typically includes the salon logo, invoice number, and salon name.

#### Supported Widgets
- **image**: Displays an image.
  - `height`: Height of the image.
  - `width`: Width of the image.
- **text**: Displays static text.
  - `value`: The text to display.
  - `font_size`: Font size of the text.
  - `font_weight`: Font weight (`bold`, `normal`).
  - `color`: Hex color code for the text.
- **text_value**: Displays dynamic text from the invoice data.
  - `value`: Key to retrieve the value from the invoice data.
  - Other properties are the same as `text`.

---

### 3. Content
The `content` section defines the main body of the invoice. It can include rows, tables, and financial information.

#### Supported Widgets
- **row**: Displays a horizontal layout of widgets.
  - `main_axis_alignment`: Alignment of children (`start`, `end`, `center`, `spaceBetween`).
  - `children`: List of child widgets.
- **column**: Displays a vertical layout of widgets.
  - `children`: List of child widgets.
- **services_table**: Displays a table of services.
  - `border_color`: Hex color code for the table border.
  - `header_alignment`: Alignment of the header (`center`, `left`, `right`).
  - `header_font_size`: Font size of the header text.
  - `header_font_weight`: Font weight of the header text.
  - `header_text_color`: Hex color code for the header text.
  - `cell_alignment`: Alignment of the cells (`center`, `left`, `right`).
  - `cell_font_size`: Font size of the cell text.
- **financial_row**: Displays a row of financial information.
  - `label`: Key for the label text.
  - `amount`: Key for the amount value.
  - `currency`: Key for the currency value.
  - `value_font_color`: Hex color code for the amount text.

---

### 4. Footer
The `footer` section defines the bottom part of the invoice. It is optional and can include additional information.

---

## Dynamic Data Keys
The following keys can be used in `text_value`, `financial_row`, and other dynamic widgets to retrieve data from the `InvoiceData` object:

| Key                    | Description                              |
| ---------------------- | ---------------------------------------- |
| `salon_name`           | Name of the salon.                       |
| `reservation_id`       | ID of the reservation.                   |
| `specialist_name`      | Name of the specialist.                  |
| `finish_date`          | Finish date of the reservation.          |
| `finish_time`          | Finish time of the reservation.          |
| `finish_date_and_time` | Finish date and time of the reservation. |
| `actual_price`         | Actual price of the reservation.         |
| `discount`             | Discount applied to the reservation.     |
| `total_price`          | Total price of the reservation.          |
| `total_price_cash`     | Total price paid in cash.                |
| `total_price_credit`   | Total price paid by credit card.         |
| `tax`                  | Tax applied to the reservation.          |
| `currency`             | Currency of the reservation.             |

---

## Notes
- Use the `color` property to customize the appearance of text and lines.
- Ensure that all dynamic keys used in the template exist in the `InvoiceData` object.
- The `createCustomInvoice` function will parse the template and generate the invoice accordingly.

--- 

For further assistance, refer to the `InvoiceHelper` class implementation.
