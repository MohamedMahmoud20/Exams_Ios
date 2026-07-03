import 'package:exam_flutter/app_manager/local_data.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_svg/flutter_svg.dart';

Widget svgPictureWidget  ({required String iconName ,  double? iconSize , Color? color}) {
  return SvgPicture.asset("assets/images/$iconName.svg" , color: color ?? whiteColor,);
}