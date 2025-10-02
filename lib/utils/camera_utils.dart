import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;

extension CameraUtils on CameraImage {
  img.Image convertCameraImage() {
    if (format.group == ImageFormatGroup.yuv420) {
      return convertYUV420ToImage();
    } else if (format.group == ImageFormatGroup.bgra8888) {
      return convertBGRA8888ToImage();
    } else {
      throw UnsupportedError('Unsupported image format');
    }
  }

  // Convert YUV420 to RGB
  img.Image convertYUV420ToImage() {
    final int uvRowStride = planes[1].bytesPerRow;
    final int uvPixelStride = planes[1].bytesPerPixel!;

    final image = img.Image(width: width, height: height);

    for (int h = 0; h < height; h++) {
      int uvh = (h / 2).floor();

      for (int w = 0; w < width; w++) {
        int uvw = (w / 2).floor();

        final int yIndex = h * planes[0].bytesPerRow + w;
        final int uIndex = uvh * uvRowStride + uvw * uvPixelStride;
        final int vIndex = uvh * uvRowStride + uvw * uvPixelStride;

        final int y = planes[0].bytes[yIndex];
        final int u = planes[1].bytes[uIndex];
        final int v = planes[2].bytes[vIndex];

        // Convert YUV to RGB
        int r = (y + v * 1436 / 1024 - 179).round().clamp(0, 255);
        int g = (y - u * 46549 / 131072 + 44 - v * 93604 / 131072 + 91)
            .round()
            .clamp(0, 255);
        int b = (y + u * 1814 / 1024 - 227).round().clamp(0, 255);

        image.setPixelRgba(w, h, r, g, b, 255);
      }
    }

    return image;
  }

  // Convert BGRA8888 to RGB
  img.Image convertBGRA8888ToImage() {
    final image = img.Image(width: width, height: height);
    final bytes = planes[0].bytes;

    for (int h = 0; h < height; h++) {
      for (int w = 0; w < width; w++) {
        final int offset = h * planes[0].bytesPerRow + w * 4;

        final int b = bytes[offset];
        final int g = bytes[offset + 1];
        final int r = bytes[offset + 2];
        final int a = bytes[offset + 3];

        image.setPixelRgba(w, h, r, g, b, a);
      }
    }

    return image;
  }
}
