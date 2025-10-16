import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:dartz/dartz.dart' hide State;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/dialog_helper.dart';
import 'package:salon_template/modules/authentication/register/cubit/register_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/widgets/custom_rect_tween.dart';

/// Widget that encapsulates the commercial register field and interactions
class CommercialRegisterField extends StatefulWidget {
  const CommercialRegisterField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  State<CommercialRegisterField> createState() =>
      _CommercialRegisterFieldState();
}

class _CommercialRegisterFieldState extends State<CommercialRegisterField> {
  bool isPickedRegisterPhoto = false;

  @override
  Widget build(BuildContext context) => BlocBuilder<RegisterCubit, RegisterState>(
      buildWhen: (RegisterState previous, RegisterState current) =>
          previous.requestStatus != current.requestStatus ||
          previous.commercialRegister != current.commercialRegister,
      builder: (BuildContext context, RegisterState state) {
        final PlatformFile? commercialRegister = state.commercialRegister;

        return Hero(
          tag: 'commercial_register_preview',
          flightShuttleBuilder: kFlightShuttleBuilder,
          createRectTween: (Rect? begin, Rect? end) =>
              CustomRectTween(begin: begin, end: end),
          child: BorderlessTextField(
            readOnly: true,
            controller: widget.controller,
            labelWidget: Text(
              LocaleKeys.commercial_register.tr(),
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: kBlackColor900),
            ),

            // Open file
            suffixWidget: commercialRegister != null
                ? GestureDetector(
                    onTap: () => DialogHelper.showHeroDialog(
                      context,
                      tag: 'commercial_register_preview',
                      child: Stack(
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(bottom: 80.0),
                            child: isPickedRegisterPhoto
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

                          // Delete button
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Center(
                              child: ElevatedButton(
                                style: kRedElevatedOutlinedButtonTheme,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    const Icon(Icons.delete),
                                    Text(LocaleKeys.remove_file.tr()),
                                  ],
                                ),
                                onPressed: () {
                                  if (state.requestStatus.isLoading) {
                                    return;
                                  }

                                  Navigator.of(context).pop();

                                  // Delete the file after the dialog is closed
                                  Future<void>.delayed(
                                    kThemeAnimationDuration,
                                    () {
                                      // Clear the text field
                                      widget.controller.clear();

                                      // Remove the file from the state
                                      context.mounted
                                          ? context
                                                .read<RegisterCubit>()
                                                .commercialRegisterChanged(null)
                                          : null;
                                    },
                                  );
                                },
                              ),
                            ),
                          ),

                          // Close button
                          Align(
                            alignment: AlignmentDirectional.topEnd,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () async => Navigator.of(context).pop(),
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
                        color: kBlackColor,
                      ),
                    ),
                  )
                : kEmptyIcon,
            onTap: () async {
              if (state.requestStatus.isLoading) {
                return;
              }

              DeviceHelper.pickFile(
                type: FileType.custom,
                allowedExtensions: <String>['pdf', 'jpg', 'png'],
              ).then((Either<String, FilePickerResult?> value) {
                value.fold(
                  (String error) =>
                      CustomSnackBar.error(context, message: error),
                  (FilePickerResult? result) async {
                    PlatformFile? pickedFile = result?.files.first;

                    if (pickedFile == null) {
                      return;
                    }

                    widget.controller.text = pickedFile.name;

                    // Update picked file type
                    if (pickedFile.extension == 'pdf') {
                      isPickedRegisterPhoto = false;
                    } else {
                      isPickedRegisterPhoto = true;

                      await DeviceHelper.compressImage(
                        imageFile: pickedFile.xFile,
                        quality: 60,
                      ).then((PlatformFile? compressedImage) {
                        if (compressedImage != null) {
                          pickedFile = compressedImage;
                        } else {
                          CustomSnackBar.error(
                            context,
                            message: LocaleKeys.error_happened.tr(),
                          );
                        }
                      });
                    }

                    if (context.mounted && pickedFile != null) {
                      context.read<RegisterCubit>().commercialRegisterChanged(
                        pickedFile,
                      );
                    }
                  },
                );
              });
            },
          ),
        );
      },
    );
}
