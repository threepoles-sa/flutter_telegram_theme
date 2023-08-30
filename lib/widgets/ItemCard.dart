import 'package:flutter/material.dart';

import '../../constants/app_constants.dart';

class ItemCard extends StatelessWidget {
  final bool selected;
  final bool available;
  final String title;
  final Color? selectedColor;
  final Color? selectedTextColor;
  final Color? borderColor;

  const ItemCard(
      {Key? key,
      required this.selected,
      required this.title,
      this.available = true,
      this.selectedColor,
      this.selectedTextColor,
      this.borderColor})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return available
        ? Container(
            // width: 150,
            // constraints: BoxConstraints(
            //   minWidth: 500,
            // ),
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
                borderRadius: kDefaultRadius,
                color: selected ? selectedColor : Colors.white,
                border: Border.all(
                    color: borderColor != null
                        ? borderColor!
                        : selected
                            ? selectedTextColor ?? kPrimaryColor
                            : kBlackColor.withOpacity(0.8))),
            // color: selected
            //     ? kPrimaryColor.withOpacity(0.2)
            //     : kItemBackgroundColor,
            // elevation: 0,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(title,
                    style: TextStyle(
                        color: selected
                            ? selectedTextColor ?? kPrimaryColor
                            : kBlackColor.withOpacity(0.8))),
              ),
            ),
          )
        : Container(
            // width: 150,
            // constraints: BoxConstraints(
            //   minWidth: 500,
            // ),
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(16)),
                color: selected ? selectedColor : Colors.white,
                border: Border.all(color: kItemBackgroundColor)),
            // color: selected
            //     ? kPrimaryColor.withOpacity(0.2)
            //     : kItemBackgroundColor,
            // elevation: 0,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(title,
                    style: const TextStyle(color: kItemBackgroundColor)),
              ),
            ),
          );
  }
}
