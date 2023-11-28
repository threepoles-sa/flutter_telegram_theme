import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';

class ListTileCard extends StatelessWidget {
  final bool selected;
  final String title;
  final List<Widget>? extra;

  const ListTileCard({
    super.key,
    required this.selected,
    required this.title,
    this.extra,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        // onTap: () => title == "الإنتظار"
        //     ? controller.setWaitList(true)
        //     : controller.setWaitList(false),
        behavior: HitTestBehavior.opaque,
        child: Material(
          // color: kItemBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: kDefaultRadius,
            side: BorderSide(color: selected ? kPrimaryColor : kGrayColor),
          ),
          elevation: 0,
          shadowColor: kPrimaryColor,
          child: extra == null
              ? ListTile(
                  title: Padding(
                    padding: const EdgeInsets.all(kDefaultPadding / 2),
                    child: Row(
                      children: <Widget>[
                        if (selected)
                          const Icon(
                            Icons.check_circle,
                            color: kPrimaryColor,
                          )
                        else
                          const Icon(Icons.circle),
                        const SizedBox(
                          width: kDefaultPadding / 2,
                        ),
                        Text(
                          title,
                          style: const TextStyle(color: kBlackColor),
                        ),
                      ],
                    ),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                  style: ListTileStyle.list,
                  leading: Text(
                    title,
                    style: const TextStyle(color: kBlackColor),
                  ),
                )
              : ListTile(
                  title: Padding(
                    padding: const EdgeInsets.all(kDefaultPadding / 2),
                    child: Row(
                      children: <Widget>[
                        if (selected)
                          const Icon(
                            Icons.check_circle,
                            color: kPrimaryColor,
                          )
                        else
                          const Icon(Icons.circle),
                        const SizedBox(
                          width: kDefaultPadding / 2,
                        ),
                        Text(
                          title,
                          style: const TextStyle(color: kBlackColor),
                        ),
                      ],
                    ),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                  style: ListTileStyle.list,
                  // leading: Text(title, style: TextStyle(color: kBlackColor),),
                  subtitle: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Wrap(
                      children: extra!,
                    ),
                  ),
                ),
        ),
      );
}
