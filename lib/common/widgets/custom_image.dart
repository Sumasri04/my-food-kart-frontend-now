// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:visibility_detector/visibility_detector.dart';
// import 'package:sixam_mart/util/images.dart';
//
// class CustomImage extends StatefulWidget {
//   final String image;
//   final double? height;
//   final double? width;
//   final BoxFit? fit;
//   final bool isNotification;
//   final String placeholder;
//   final bool isHovered;
//
//   const CustomImage({
//     super.key,
//     required this.image,
//     this.height,
//     this.width,
//     this.fit = BoxFit.cover,
//     this.isNotification = false,
//     this.placeholder = '',
//     this.isHovered = false,
//   });
//
//   @override
//   State<CustomImage> createState() => _CustomImageState();
// }
//
// class _CustomImageState extends State<CustomImage> {
//   bool _isVisible = false;
//
//   @override
//   Widget build(BuildContext context) {
//     final placeholderPath = widget.placeholder.isNotEmpty
//         ? widget.placeholder
//         : (widget.isNotification
//             ? Images.notificationPlaceholder
//             : Images.placeholder);
//
//     return VisibilityDetector(
//       key: Key(widget.image + widget.hashCode.toString()),
//       onVisibilityChanged: (info) {
//         if (info.visibleFraction > 0 && !_isVisible) {
//           setState(() => _isVisible = true);
//         }
//       },
//       child: AnimatedScale(
//         scale: widget.isHovered ? 1.1 : 1.0,
//         duration: const Duration(milliseconds: 250),
//         curve: Curves.easeInOut,
//         child: !_isVisible
//             ? Image.asset(
//                 placeholderPath,
//                 height: widget.height,
//                 width: widget.width,
//                 fit: widget.fit,
//               )
//             : kIsWeb
//                 ? Image.network(
//                     widget.image,
//                     height: widget.height,
//                     width: widget.width,
//                     fit: widget.fit,
//                     filterQuality: FilterQuality.low,
//                     // ↓ reduce image decoding size (web)
//                     loadingBuilder: (context, child, loadingProgress) {
//                       if (loadingProgress == null) return child;
//                       return Image.asset(
//                         placeholderPath,
//                         height: widget.height,
//                         width: widget.width,
//                         fit: widget.fit,
//                       );
//                     },
//                     errorBuilder: (_, __, ___) => Image.asset(
//                       placeholderPath,
//                       height: widget.height,
//                       width: widget.width,
//                       fit: widget.fit,
//                     ),
//                   )
//                 : Image.network(
//                     widget.image,
//                     height: widget.height,
//                     width: widget.width,
//                     fit: widget.fit,
//                     filterQuality: FilterQuality.low,
//                     frameBuilder:
//                         (context, child, frame, wasSynchronouslyLoaded) {
//                       if (wasSynchronouslyLoaded) return child;
//                       return AnimatedOpacity(
//                         opacity: frame == null ? 0 : 1,
//                         duration: const Duration(milliseconds: 150),
//                         curve: Curves.easeInOut,
//                         child: child,
//                       );
//                     },
//                     loadingBuilder: (context, child, loadingProgress) {
//                       if (loadingProgress == null) return child;
//                       return Image.asset(
//                         placeholderPath,
//                         height: widget.height,
//                         width: widget.width,
//                         fit: widget.fit,
//                       );
//                     },
//                     errorBuilder: (_, __, ___) => Image.asset(
//                       placeholderPath,
//                       height: widget.height,
//                       width: widget.width,
//                       fit: widget.fit,
//                     ),
//                   ),
//
//         ///......crashing the app.................
// /* : CachedNetworkImage(
//           imageUrl: widget.image,
//           height: widget.height,
//           width: widget.width,
//           fit: widget.fit,
//           // ↓ Cache size reduced for smooth scroll
//           memCacheWidth: (widget.width != null &&
//               widget.width!.isFinite)
//               ? (widget.width! * 1.5).toInt()
//               : null,
//           memCacheHeight: (widget.height != null &&
//               widget.height!.isFinite)
//               ? (widget.height! * 1.5).toInt()
//               : null,
//           filterQuality: FilterQuality.low,
//           useOldImageOnUrlChange: true,
//           fadeInDuration: const Duration(milliseconds: 150),
//           placeholderFadeInDuration:
//           const Duration(milliseconds: 100),
//           placeholder: (_, __) => Image.asset(
//             placeholderPath,
//             height: widget.height,
//             width: widget.width,
//             fit: widget.fit,
//           ),
//           errorWidget: (_, __, ___) => Image.asset(
//             placeholderPath,
//             height: widget.height,
//             width: widget.width,
//             fit: widget.fit,
//           ),
//         ),*/
//       ),
//     );
//   }
// }
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sixam_mart/util/images.dart';

class CustomImage extends StatelessWidget {
  final String image;
  final double? height;
  final double? width;
  final BoxFit? fit;
  final bool isNotification;
  final String placeholder;
  final bool isHovered;

  const CustomImage({
    super.key,
    required this.image,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.isNotification = false,
    this.placeholder = '',
    this.isHovered = false,
  });

  @override
  Widget build(BuildContext context) {
    final placeholderPath = placeholder.isNotEmpty
        ? placeholder
        : (isNotification ? Images.notificationPlaceholder : Images.placeholder);

    return AnimatedScale(
      scale: isHovered ? 1.1 : 1.0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      child: kIsWeb
          ? _buildWebImage(placeholderPath)
          : _buildMobileImage(placeholderPath),
    );
  }

  Widget _buildWebImage(String placeholderPath) {
    return Image.network(
      image,
      height: height,
      width: width,
      fit: fit,
      filterQuality: FilterQuality.low,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Image.asset(placeholderPath, height: height, width: width, fit: fit);
      },
      errorBuilder: (_, __, ___) =>
          Image.asset(placeholderPath, height: height, width: width, fit: fit),
    );
  }

  Widget _buildMobileImage(String placeholderPath) {
    return Image.network(
      image,
      height: height,
      width: width,
      fit: fit,
      filterQuality: FilterQuality.low,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 200),
          child: child,
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Image.asset(placeholderPath, height: height, width: width, fit: fit);
      },
      errorBuilder: (_, __, ___) =>
          Image.asset(placeholderPath, height: height, width: width, fit: fit),
    );
  }
}
