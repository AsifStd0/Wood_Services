import 'package:flutter/material.dart';
import 'package:wood_service/Responsive/responsive_config.dart';
import 'package:wood_service/Responsive/responsive_size.dart';

abstract final class AppResponsive {
  AppResponsive._();

  static double width(BuildContext context, double value) =>
      ResponsiveSize.width(context, value);

  static double height(BuildContext context, double value) =>
      ResponsiveSize.height(context, value);

  static double fontSize(BuildContext context, double value) =>
      ResponsiveSize.fontSize(context, value);

  static double padding(BuildContext context, double value) =>
      ResponsiveSize.padding(context, value);

  static double spacing(BuildContext context, double value) =>
      ResponsiveSize.spacing(context, value);

  static double radius(BuildContext context, double value) =>
      ResponsiveSize.radius(context, value);

  static EdgeInsets paddingAll(BuildContext context, double value) =>
      ResponsiveSize.paddingAll(context, value);

  static EdgeInsets paddingSymmetric(
    BuildContext context, {
    double? horizontal,
    double? vertical,
  }) =>
      ResponsiveSize.paddingSymmetric(
        context,
        horizontal: horizontal,
        vertical: vertical,
      );

  static EdgeInsets paddingOnly(
    BuildContext context, {
    double? left,
    double? top,
    double? right,
    double? bottom,
  }) =>
      ResponsiveSize.paddingOnly(
        context,
        left: left,
        top: top,
        right: right,
        bottom: bottom,
      );

  static BorderRadius borderRadius(BuildContext context, double value) =>
      ResponsiveSize.borderRadius(context, value);

  static double spacingXS(BuildContext context) =>
      spacing(context, ResponsiveConfig.spacing['xs']!);

  static double spacingSM(BuildContext context) =>
      spacing(context, ResponsiveConfig.spacing['sm']!);

  static double spacingMD(BuildContext context) =>
      spacing(context, ResponsiveConfig.spacing['md']!);

  static double spacingLG(BuildContext context) =>
      spacing(context, ResponsiveConfig.spacing['lg']!);

  static double spacingXL(BuildContext context) =>
      spacing(context, ResponsiveConfig.spacing['xl']!);

  static double fontSizeXS(BuildContext context) =>
      fontSize(context, ResponsiveConfig.fontSize['xs']!);

  static double fontSizeSM(BuildContext context) =>
      fontSize(context, ResponsiveConfig.fontSize['sm']!);

  static double fontSizeBase(BuildContext context) =>
      fontSize(context, ResponsiveConfig.fontSize['base']!);

  static double fontSizeMD(BuildContext context) =>
      fontSize(context, ResponsiveConfig.fontSize['md']!);

  static double fontSizeLG(BuildContext context) =>
      fontSize(context, ResponsiveConfig.fontSize['lg']!);

  static double fontSizeXL(BuildContext context) =>
      fontSize(context, ResponsiveConfig.fontSize['xl']!);

  static double radiusSM(BuildContext context) =>
      radius(context, ResponsiveConfig.radius['sm']!);

  static double radiusMD(BuildContext context) =>
      radius(context, ResponsiveConfig.radius['md']!);

  static double radiusLG(BuildContext context) =>
      radius(context, ResponsiveConfig.radius['lg']!);

  static double radiusXL(BuildContext context) =>
      radius(context, ResponsiveConfig.radius['xl']!);
}
