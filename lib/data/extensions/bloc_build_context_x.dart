import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:salon_template/data/base/api_base.dart';

extension BlocBuildContextX on BuildContext {
  ApiBaseHelper get apiBaseHelper => read<ApiBaseHelper>();
}
