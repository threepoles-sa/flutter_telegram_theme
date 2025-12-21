import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/info_card.dart';

typedef OnChanged = void Function(String);

class PathInputField extends StatefulWidget {
  final String? initial;
  final OnChanged onChanged;
  final String? Function(String?)? validator;
  final bool checking;
  final bool? available;
  final bool justSaved;
  final TextEditingController controller;
  final String? currentFullUrl;
  final String? currentPath;
  final String? urlPrefix;

  const PathInputField({
    required this.onChanged,
    required this.controller,
    super.key,
    this.initial,
    this.validator,
    this.checking = false,
    this.available,
    this.justSaved = false,
    this.currentFullUrl,
    this.currentPath,
    this.urlPrefix,
  });

  @override
  State<PathInputField> createState() => _PathInputFieldState();
}

class _PathInputFieldState extends State<PathInputField> {
  late final FocusNode _focusNode;
  bool _suppressAutoValidate = false;

  @override
  void initState() {
    _focusNode = FocusNode();
    // Initialize controller with initial value on first build.
    if (widget.initial != null &&
        widget.controller.text.trim() != widget.initial!.trim()) {
      widget.controller.value = TextEditingValue(
        text: widget.initial ?? '',
        selection: TextSelection.collapsed(
          offset: (widget.initial ?? '').length,
        ),
      );
    }
    super.initState();
  }

  @override
  void didUpdateWidget(covariant PathInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final TextEditingController effectiveController = widget.controller;

    if (widget.initial != oldWidget.initial &&
        effectiveController.text.trim() != (widget.initial ?? '').trim()) {
      final bool hasSelection =
          effectiveController.selection.isValid &&
          !effectiveController.selection.isCollapsed;
      if (!hasSelection && !_focusNode.hasFocus) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          effectiveController.value = TextEditingValue(
            text: widget.initial ?? '',
            selection: TextSelection.collapsed(
              offset: (widget.initial ?? '').length,
            ),
          );
        });
      }
    }

    if (!oldWidget.justSaved && widget.justSaved) {
      // Schedule state updates after the current build frame to avoid
      // calling setState/markNeedsBuild during build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _suppressAutoValidate = true;
        if (mounted) {
          setState(() {});
        }
        widget.controller.value = const TextEditingValue(text: '');
      });
    }
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  String _extractPathFromUrl(String input) {
    final String trimmed = input.trim();

    // Check if input looks like a URL
    if (trimmed.startsWith('http://') ||
        trimmed.startsWith('https://') ||
        trimmed.startsWith('www.')) {
      try {
        // Parse the URL
        Uri uri;
        if (trimmed.startsWith('www.')) {
          uri = Uri.parse('https://$trimmed');
        } else {
          uri = Uri.parse(trimmed);
        }

        // Extract path and remove leading/trailing slashes
        String path = uri.path.replaceAll(RegExp(r'^/+|/+$'), '');

        // If path is empty, return empty string
        if (path.isEmpty) return '';

        // Extract only the last segment
        final List<String> segments = path.split('/');
        return segments.last;
      } catch (e) {
        // If parsing fails, return the original input
        return trimmed;
      }
    }

    return trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final TextEditingController effectiveController = widget.controller;
    final String currentText = effectiveController.text.trim();
    final String? validationError = widget.validator?.call(currentText);
    final bool isValid = validationError == null;

    Widget? suffixWidget;
    if (isValid && currentText.isNotEmpty) {
      if (widget.checking) {
        suffixWidget = const SizedBox(
          width: 60,
          child: Center(
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      } else if (widget.available == true) {
        suffixWidget = Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: Text(
            LocaleKeys.available.tr(),
            style: const TextStyle(
              color: Colors.green,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      } else if (widget.available == false) {
        suffixWidget = Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: Text(
            LocaleKeys.not_available.tr(),
            style: const TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      }
    }

    final OutlineInputBorder enabledBorder = OutlineInputBorder(
      borderRadius: kDefaultRadius,
      borderSide: BorderSide(
        color:
            (validationError != null &&
                (currentText.isNotEmpty || _focusNode.hasFocus))
            ? kRedColor
            : kWhiteColor200,
      ),
    );

    final OutlineInputBorder focusedBorder = const OutlineInputBorder(
      borderRadius: kDefaultRadius,
      borderSide: BorderSide(color: kSecondaryColor),
    );

    final OutlineInputBorder errorBorder = const OutlineInputBorder(
      borderRadius: kDefaultRadius,
      borderSide: BorderSide(color: kRedColor),
    );

    // Compute prefix to display inside the card. Prefer deriving from
    // `currentFullUrl` so we keep protocol and path separators intact.
    final String prefixDisplay =
      (widget.currentFullUrl != null &&
          widget.currentPath != null &&
          widget.currentFullUrl!.endsWith(widget.currentPath!))
        ? widget.currentFullUrl!.replaceFirst(
          RegExp('${RegExp.escape(widget.currentPath!)}\$'),
          '',
          )
        : (widget.urlPrefix ?? '');

    // Use a shared base text style so prefix and input have the same font size.
    final TextStyle baseTextStyle =
      Theme.of(context).textTheme.bodyLarge ?? const TextStyle(fontSize: 16);
    final TextStyle prefixStyle = baseTextStyle.copyWith(color: Colors.blueAccent);
    final TextStyle inputTextStyle = baseTextStyle.copyWith(color: kBlackColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        InfoCard(
          title: Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.link, color: Colors.blueAccent),
              ),
              const SizedBox(width: 12),
              Text(
                LocaleKeys.current_path.tr(),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: widget.currentFullUrl ?? ''),
                  );
                  if (context.mounted) {
                    CustomSnackBar.successful(
                      context,
                      message: LocaleKeys.url_copied.tr(),
                    );
                  }
                  HapticFeedback.lightImpact();
                },
                icon: const Icon(Icons.copy, size: 16),
                label: Text(LocaleKeys.copy_url.tr()),
                style: TextButton.styleFrom(foregroundColor: kDarkGreenColor),
              ),
            ],
          ),
          body: Directionality(
            textDirection: TextDirection.ltr,
            child: Padding(
              padding: const EdgeInsets.only(top: 6.0),
              child: Row(
                spacing: 16,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Flexible(
                    child: Text(
                      prefixDisplay,
                      style: prefixStyle,
                      softWrap: true,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
            
                  Expanded(
                    child: TextFormField(
                      controller: effectiveController,
                      focusNode: _focusNode,
                      style: inputTextStyle,
                      decoration: InputDecoration(
                        hintText: 'your-salon-key',
                        hintStyle: const TextStyle(color: kBlackColor800),
                        counterText: '',
                        filled: true,
                        fillColor: kInputBackgroundColor,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 14,
                        ),
                        enabledBorder: enabledBorder,
                        focusedBorder: focusedBorder,
                        errorBorder: errorBorder,
                        focusedErrorBorder: errorBorder,
                        suffix: suffixWidget,
                        errorStyle: const TextStyle(
                          color: kRedColor,
                          fontSize: 12,
                        ),
                      ),
                      onChanged: (String v) {
                        if (_suppressAutoValidate) {
                          _suppressAutoValidate = false;
                          setState(() {});
                        }
            
                        final String extractedPath = _extractPathFromUrl(v);
            
                        // If the extracted path is different from input, update the controller
                        if (extractedPath != v.trim()) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              effectiveController.value = TextEditingValue(
                                text: extractedPath,
                                selection: TextSelection.collapsed(
                                  offset: extractedPath.length,
                                ),
                              );
                            }
                          });
                        }
            
                        widget.onChanged(extractedPath);
                      },
                      validator: (String? value) =>
                          widget.validator?.call(value?.trim()),
                      autovalidateMode:
                          (widget.justSaved || _suppressAutoValidate)
                          ? AutovalidateMode.disabled
                          : AutovalidateMode.onUserInteraction,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
