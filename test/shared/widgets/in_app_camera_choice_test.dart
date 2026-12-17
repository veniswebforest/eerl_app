import 'package:camera/camera.dart';
import 'package:eerl_app/shared/widgets/in_app_camera_screen.dart';
import 'package:flutter_test/flutter_test.dart';

CameraDescription _camera(String name, CameraLensDirection direction) =>
    CameraDescription(
      name: name,
      lensDirection: direction,
      sensorOrientation: 90,
    );

void main() {
  test('the back camera opens first', () {
    final cameras = [
      _camera('front', CameraLensDirection.front),
      _camera('back', CameraLensDirection.back),
    ];
    expect(InAppCameraScreen.preferredCameraIndex(cameras), 1);
  });

  test('a tablet with a USB camera and a front camera opens the USB one', () {
    final cameras = [
      _camera('front', CameraLensDirection.front),
      _camera('usb', CameraLensDirection.external),
    ];
    expect(InAppCameraScreen.preferredCameraIndex(cameras), 1);
  });

  test('a tablet with only a front camera opens it', () {
    final cameras = [_camera('front', CameraLensDirection.front)];
    expect(InAppCameraScreen.preferredCameraIndex(cameras), 0);
  });
}
