import 'dart:ui';
import 'package:vector_math/vector_math_64.dart';
import '../../animation/keyframe/base_keyframe_animation.dart';
import '../../animation/keyframe/value_callback_keyframe_animation.dart';
import '../../lottie_property.dart';
import '../../utils.dart';
import '../../value/lottie_value_callback.dart';
import 'base_layer.dart';

class ImageLayer extends BaseLayer {
  final Paint paint = Paint();
  BaseKeyframeAnimation<ColorFilter, ColorFilter?>? _colorFilterAnimation;

  ImageLayer(super.lottieDrawable, super.layerModel);

  @override
  void drawLayer(
    Canvas canvas,
    Matrix4 parentMatrix, {
    required int parentAlpha,
  }) {
    var bitmap = getBitmap();
    if (bitmap == null) {
      return;
    }

    paint.filterQuality = lottieDrawable.filterQuality ?? FilterQuality.low;
    paint.setAlpha(parentAlpha);
    if (_colorFilterAnimation != null) {
      paint.colorFilter = _colorFilterAnimation!.value;
    }
    canvas.save();
    canvas.transform(parentMatrix.storage);
    var src = Rect.fromLTWH(
      0,
      0,
      bitmap.width.toDouble(),
      bitmap.height.toDouble(),
    );
    var dst = _sceneRect(bitmap);
    canvas.drawImageRect(bitmap, src, dst, paint);
    canvas.restore();
  }

  @override
  Rect getBounds(Matrix4 parentMatrix, {required bool applyParents}) {
    var superBounds = super.getBounds(parentMatrix, applyParents: applyParents);
    var bitmap = getBitmap();
    if (bitmap != null) {
      return boundsMatrix.mapRect(_sceneRect(bitmap));
    }
    return superBounds;
  }

  /// The image's rect in the scene: its declared size, else the bitmap's.
  Rect _sceneRect(Image bitmap) {
    // Images are often exported at 2x their declared w/h. lottie-android
    // resizes them to w/h on load and lottie-web sizes them by w/h.
    var asset = lottieDrawable.composition.images[layerModel.refId];
    var width = (asset?.width ?? 0) > 0 ? asset!.width : bitmap.width;
    var height = (asset?.height ?? 0) > 0 ? asset!.height : bitmap.height;
    return Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble());
  }

  Image? getBitmap() {
    var refId = layerModel.refId;
    return lottieDrawable.getImageAsset(refId);
  }

  @override
  void addValueCallback<T>(T property, LottieValueCallback<T>? callback) {
    super.addValueCallback(property, callback);
    if (property == LottieProperty.colorFilter) {
      if (callback == null) {
        _colorFilterAnimation = null;
      } else {
        _colorFilterAnimation = ValueCallbackKeyframeAnimation(
          callback as LottieValueCallback<ColorFilter>,
          null,
        );
      }
    }
  }
}
