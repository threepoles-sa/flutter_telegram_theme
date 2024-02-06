# Data keys of the reservation information.

- **salon_name**: The name of the salon.
- **creator_name**: The name of the reservation creator.
- **reservation_id**: The id of the reservation.
- **specialist_name**: The name of the specialist.
- **finish_date**: The date of the reservation.
- **finish_time**: The time of the reservation.
- **finish_date_and_time**: The date and time of the reservation.
- **actual_price**: The final price of the reservation.
- **discount**: The discount of the reservation.
- **total_price**: The total price of the reservation.
- **total_price_cash**: The total price of the reservation paid in cash.
- **total_price_credit**: The total price of the reservation paid by credit card.
- **tax**: The tax of the reservation.
- **tax_percentage**: The tax percentage of the reservation.
- **payment_method**: The payment method of the reservation.

### Example:

```json
"text": {
      "value": "salon_name",
      "font_size": 60.0,
      "color": "#ff0000"
  }
```

# Three sections of the invoice template.

```json
{
  "header": {},
  "content": {},
  "footer": {}
}
```

# Available widgets in the template

- `services_table`: A table widget to display the services.

  Available properties:

  - `boarder_width`: The width of the table boarder.
  - `boarder_color`: The color of the table boarder.
  - `header_alignment`: The alignment of the table header titles.
  - `header_font_size`: The font size of the table header titles.
  - `header_font_weight`: The font weight of the table header titles.
  - `header_text_color`: The color of the table header titles.
  - `header_titles`: The titles of the table header titles.
    - `service_price`: The title of the service price column, default: `السعر`.
    - `service_name`: The title of the service name column, default: `الخدمة`.
    - `service_counter`: The title of the service counter column, default: `#`.
  - `cell_alignment`: The alignment of the table cells.
  - `cell_font_size`: The font size of the table cells.
  - `cell_font_weight`: The font weight of the table cells.
  - `cell_text_color`: The color of the table cells.

    ### Example:

    ```json
    {
      "services_table": {
        "boarder_width": 1.0,
        "boarder_color": "#000000",
        "header_alignment": "center",
        "header_font_size": 12,
        "header_font_weight": "bold",
        "header_text_color": "#000000",
        "header_titles": {
          "service_price": "السعر",
          "service_name": "الخدمة",
          "service_counter": "#"
        },
        "cell_alignment": "center",
        "cell_font_size": 12,
        "cell_font_weight": "normal",
        "cell_text_color": "#000000",
        "footer_row": {
          "service_price": "السعر",
          "service_name": "الخدمة",
          "service_counter": "#"
        }
      }
    }
    ```

- `text`: A simple text widget.

  Available properties:

  - `value`: The text to be displayed.
  - `font_size`: The font size of the text.
  - `font_weight`: The font weight of the text.
  - `color`: The color of the text.

    ### Example:

    ```json
    {
      "text": {
        "value": "Hello World",
        "font_size": 12,
        "font_weight": "bold",
        "color": "#000000"
      }
    }
    ```

- `horizontal_line`: A horizontal line widget.

  Available properties:

  - `color`: The color of the line.
  - `width`: The width of the line.
  - `height`: The height of the line.

    ### Example:

    ```json
    {
      "horizontal_line": {
        "color": "#000000",
        "width": 200.0,
        "height": 5.0
      }
    }
    ```

- `image`: The salon logo.

  - `width`: The width of the image.
  - `height`: The height of the image.

    ### Example:

    ```json
    {
      "image": {
        "width": 200.0,
        "height": 200.0
      }
    }
    ```

- `column`: A column widget to display group of widgets in a column.

  Available properties:

  - `children`: The children of the column.

    ### Example:

    ```json
    {
      "column": {
        "children": {
          "text": {
            "value": "Hello World",
            "font_size": 12,
            "font_weight": "bold",
            "color": "#000000"
          },
          "text2": {
            "value": "Hello World2",
            "font_size": 12,
            "font_weight": "bold",
            "color": "#000000"
          }
        }
      }
    }
    ```

- `row`: A row widget to display group of widgets in a row.

  Available properties:

  - `children`: The children of the row.
  - `alignment`: The alignment of the row.

    - `start`: The children will be aligned to the start of the row.
    - `center`: The children will be aligned to the center of the row.
    - `end`: The children will be aligned to the end of the row.
    - `space_between`: The children will be aligned to the start and end of the row with equal space between them.

    ### Example:

    ```json
    {
      "row": {
        "alignment": "start",
        "children": {
          "text": {
            "value": "Hello World",
            "font_size": 12,
            "font_weight": "bold",
            "color": "#000000"
          },
          "text2": {
            "value": "Hello World2",
            "font_size": 12,
            "font_weight": "bold",
            "color": "#000000"
          }
        }
      }
    }
    ```

- `container`: A container widget to display group of widgets in a container.

  Available properties:

  - `child`: The child of the container.

    ### Example:

    ```json
    {
      "container": {
        "child": {
          "text": {
            "value": "Hello World",
            "font_size": 12,
            "font_weight": "bold",
            "color": "#000000"
          }
        }
      }
    }
    ```

- `padding`: A padding widget to add padding to a widget.

  Available properties:

  - `padding`: The padding value.
  - `child`: The child of the padding widget.

    ### Example:

    ```json
    {
      "padding": {
        "padding": 10.0,
        "child": {
          "text": {
            "value": "Hello World",
            "font_size": 12,
            "font_weight": "bold",
            "color": "#000000"
          }
        }
      }
    }
    ```

- `align`: An align widget to align a widget.

  Available properties:

  - `alignmentX`: The horizontal alignment of the widget, the value should be between -1 and 1.
  - `alignmentY`: The vertical alignment of the widget, the value should be between -1 and 1.
  - `child`: The child of the align widget.

    ### Example:

    ```json
    {
      "align": {
        "alignmentX": 0,
        "alignmentY": 0,
        "child": {
          "text": {
            "value": "Hello World",
            "font_size": 12,
            "font_weight": "bold",
            "color": "#000000"
          }
        }
      }
    }
    ```

- `sized_box`: A sized box widget to add a fixed size to a widget.

  Available properties:

  - `width`: The width of the sized box.
  - `height`: The height of the sized box.
  - `child`: The child of the sized box widget.

    ### Example:

    ```json
    {
      "sized_box": {
        "width": 200.0,
        "height": 200.0,
        "child": {
          "text": {
            "value": "Hello World",
            "font_size": 12,
            "font_weight": "bold",
            "color": "#000000"
          }
        }
      }
    }
    ```

- `expanded`: An expanded widget to expand a widget.

  Available properties:

  - `flex`: The flex value of the expanded widget.
  - `child`: The child of the expanded widget.

    ### Example:

    ```json
    {
      "expanded": {
        "flex": 1,
        "child": {
          "text": {
            "value": "Hello World",
            "font_size": 12,
            "font_weight": "bold",
            "color": "#000000"
          }
        }
      }
    }
    ```

- `center`: A center widget to center a widget.

  - `child`: The child of the center widget.

    ### Example:

    ```json
    {
      "center": {
        "child": {
          "text": {
            "value": "Hello World",
            "font_size": 12,
            "font_weight": "bold",
            "color": "#000000"
          }
        }
      }
    }
    ```
