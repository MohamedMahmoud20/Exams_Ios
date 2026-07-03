import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:io';

import '../app_manager/local_data.dart';

class MainLoading extends StatelessWidget {
  const MainLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
        child:Platform.isIOS?
        CupertinoActivityIndicator( color: whiteColor , radius: 12.r,):
        const CircularProgressIndicator( color: whiteColor, strokeWidth: 3 ));
  }
}
