import 'dart:io';

import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/modules/authentication/register/cubit/register_cubit.dart';

@RoutePage()
class RegisterView extends StatelessWidget {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  RegisterView({super.key});

  Future<void> _loadSalonLogo() async {
    final ImagePicker picker = ImagePicker();

    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      final File file = File(pickedFile.path);
      GetIt.I<RegisterCubit>().salonLogoChanged(file);
    }
  }

  Future<void> _loadCommercialRegister() async {
    final ImagePicker picker = ImagePicker();

    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      final File file = File(pickedFile.path);
      GetIt.I<RegisterCubit>().commercialRegisterChanged(file);
    }
  }

  Future<void> updateAddress() async {



  }



  @override
  Widget build(BuildContext context) => Scaffold(
        body: BlocProvider<RegisterCubit>(
          create: (BuildContext context) => RegisterCubit(
            UserRepository(
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            ),
          ),
          child: Padding(
            padding: kScaffoldPadding,
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text('Register'),
                ],
              ),
            ),
          ),
        ),
      );
}
