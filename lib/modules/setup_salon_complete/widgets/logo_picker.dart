import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/core/services/image_compression_service.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';

class LogoPicker extends StatelessWidget {
  const LogoPicker({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<CompleteAccountCubit, CompleteAccountState>(
        buildWhen: (CompleteAccountState p, CompleteAccountState c) =>
            p.logo != c.logo || p.status != c.status,
        builder: (BuildContext context, CompleteAccountState state) {
          final PlatformFile? salonLogo = state.logo;
          return GestureDetector(
            onTap: () async => state.status.isLoading
                ? null
                : DeviceHelper.pickImage().then((
                    Either<String, FilePickerResult?> value,
                  ) {
                    value.fold(
                      (String error) =>
                          CustomSnackBar.error(context, message: error),
                      (FilePickerResult? result) async {
                        PlatformFile? pickedFile = result?.files.first;
                        if (pickedFile != null) {
                          final PlatformFile? compressed =
                              await GetIt.I<ImageCompressionService>()
                                  .compressImage(
                                    platformFile: pickedFile,
                                    quality: 60,
                                  );
                          pickedFile = compressed ?? pickedFile;
                          if (context.mounted) {
                            context.read<CompleteAccountCubit>().setLogo(
                              pickedFile,
                            );
                          }
                        }
                      },
                    );
                  }),
            child: CircleAvatar(
              radius: 60,
              backgroundColor: OnboardingStyles.cardColor,
              backgroundImage: salonLogo != null
                  ? (salonLogo.path == null
                        ? MemoryImage(salonLogo.bytes!)
                        : Image.file(File(salonLogo.path!)).image)
                  : null,
              child: salonLogo == null
                  ? const Icon(
                      Icons.add_photo_alternate_outlined,
                      color: OnboardingStyles.secondaryText,
                      size: 40,
                    )
                  : null,
            ),
          );
        },
      );
}
