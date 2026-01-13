import 'dart:io';

import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/dialog_helper.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/widgets/custom_rect_tween.dart';

class CommercialRegisterPicker extends StatefulWidget {
  const CommercialRegisterPicker({required this.controller, super.key});
  final TextEditingController controller;

  @override
  State<CommercialRegisterPicker> createState() =>
      _CommercialRegisterPickerState();
}

class _CommercialRegisterPickerState extends State<CommercialRegisterPicker> {
  bool _isPickedRegisterPhoto = false;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return BlocBuilder<CompleteAccountCubit, CompleteAccountState>(
      buildWhen: (CompleteAccountState p, CompleteAccountState c) =>
          p.commercialRegister != c.commercialRegister || p.status != c.status,
      builder: (BuildContext context, CompleteAccountState state) {
        final PlatformFile? commercialRegister = state.commercialRegister;
        return Hero(
          tag: 'commercial_register_preview',
          flightShuttleBuilder: kFlightShuttleBuilder,
          createRectTween: (Rect? begin, Rect? end) =>
              CustomRectTween(begin: begin, end: end),
          child: BorderlessTextField(
            useOnboardingTheme: true,
            readOnly: true,
            controller: widget.controller,
            labelWidget: Text(
              LocaleKeys.commercial_register.tr(),
              style: textTheme.bodyLarge?.copyWith(
                color: OnboardingStyles.secondaryText,
              ),
            ),
            suffixWidget: commercialRegister != null
                ? GestureDetector(
                    onTap: () => DialogHelper.showHeroDialog(
                      context,
                      tag: 'commercial_register_preview',
                      child: Stack(
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 80.0),
                            child: _isPickedRegisterPhoto
                                ? ClipRRect(
                                    borderRadius: kDefaultRadius,
                                    child: commercialRegister.path == null
                                        ? Image.memory(
                                            commercialRegister.bytes!,
                                          )
                                        : Image.file(
                                            File(commercialRegister.path!),
                                          ),
                                  )
                                : SizedBox(
                                    height: 400,
                                    child: commercialRegister.path == null
                                        ? SfPdfViewer.memory(
                                            commercialRegister.bytes!,
                                          )
                                        : SfPdfViewer.file(
                                            File(commercialRegister.path!),
                                          ),
                                  ),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: ElevatedButton(
                                style: kRedElevatedOutlinedButtonTheme,
                                onPressed: () {
                                  if (state.status.isLoading) return;
                                  Navigator.of(context).pop();
                                  Future<void>.delayed(
                                    kThemeAnimationDuration,
                                    () {
                                      widget.controller.clear();
                                      if (context.mounted) {
                                        context
                                            .read<CompleteAccountCubit>()
                                            .setCommercialRegister(
                                              null,
                                              isImage: false,
                                            );
                                      }
                                    },
                                  );
                                },
                                child: const Row(
                                  spacing: 8,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Icon(Icons.delete),
                                    Text(LocaleKeys.remove_file),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Align(
                            alignment: AlignmentDirectional.topEnd,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                padding: const EdgeInsets.all(2),
                                margin: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: kWhiteColor,
                                  border: Border.fromBorderSide(
                                    BorderSide(color: kRedColor, width: 2),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: kRedColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    child: const Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(12, 12, 5, 12),
                      child: Icon(
                        Icons.visibility_outlined,
                        color: Colors.white70,
                      ),
                    ),
                  )
                : kEmptyIcon,
            onTap: () async {
              if (state.status.isLoading) return;
              final Either<String, FilePickerResult?> result =
                  await DeviceHelper.pickFile(
                    type: FileType.custom,
                    allowedExtensions: const <String>['pdf', 'jpg', 'png'],
                  );
              result.fold(
                (String error) => CustomSnackBar.error(context, message: error),
                (FilePickerResult? picked) async {
                  PlatformFile? pickedFile = picked?.files.first;
                  if (pickedFile == null) return;
                  widget.controller.text = pickedFile.name;
                  if ((pickedFile.extension ?? '').toLowerCase() == 'pdf') {
                    _isPickedRegisterPhoto = false;
                  } else {
                    _isPickedRegisterPhoto = true;
                    // Skip compression on web - it uses path_provider which doesn't work
                    if (!kIsWeb) {
                      final PlatformFile? compressedImage =
                          await DeviceHelper.compressImage(
                            imageFile: pickedFile.xFile,

                            quality: 60,
                          );
                      pickedFile = compressedImage ?? pickedFile;
                    }
                  }
                  if (context.mounted) {
                    context.read<CompleteAccountCubit>().setCommercialRegister(
                      pickedFile,
                      isImage: _isPickedRegisterPhoto,
                    );
                  }
                },
              );
            },
          ),
        );
      },
    );
  }
}
