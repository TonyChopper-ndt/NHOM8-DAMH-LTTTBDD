// Kiem tra phan AI khong can mo hinh: cach doc dau ra, cach do va bang quy tac.
// Chay: flutter test
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:nhom8/models/ai_models.dart';
import 'package:nhom8/models/appointment_model.dart';
import 'package:nhom8/screens/customer_home_screen.dart';
import 'package:nhom8/services/face_analyzer.dart';
import 'package:nhom8/services/hair_color_engine.dart';
import 'package:nhom8/services/hair_style_rules.dart';
import 'package:nhom8/services/yolo_worker.dart';

/// Vien mat hinh trung: nua rong [halfWidth], nua cao [halfHeight].
/// [power] lon thi vien gan hinh chu nhat (ham vuong).
List<Offset> oval(double halfWidth, double halfHeight, {double power = 2}) {
  double axis(double v, double size) =>
      size * v.sign * math.pow(v.abs(), 2 / power);
  return [
    for (var i = 0; i < 72; i++)
      Offset(
        300 + axis(math.cos(i * math.pi / 36), halfWidth),
        300 + axis(math.sin(i * math.pi / 36), halfHeight),
      ),
  ];
}

/// Mask 100x100 phu vung 100x100 diem anh; o nao [isHair] thi la toc.
HairMask maskOf(bool Function(int x, int y) isHair) {
  const size = 100;
  final classes = Uint8List(size * size);
  final prob = Float32List(size * size);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      if (!isHair(x, y)) continue;
      classes[y * size + x] = HairMask.hairClass;
      prob[y * size + x] = 1;
    }
  }
  return HairMask(
    region: const Rect.fromLTWH(0, 0, 100, 100),
    size: size,
    classes: classes,
    hairProb: prob,
    luma: Uint8List(size * size)..fillRange(0, size * size, 40),
    red: 30,
    green: 25,
    blue: 25,
  );
}

/// Mat gia o giua mask: rong 30, cao 40, cam tai y = 60.
const face = Rect.fromLTRB(35, 20, 65, 60);

PhotoPixels flatPhoto(int width, int height, int r, int g, int b) {
  final rgba = Uint8List(width * height * 4);
  for (var i = 0; i < rgba.length; i += 4) {
    rgba[i] = r;
    rgba[i + 1] = g;
    rgba[i + 2] = b;
    rgba[i + 3] = 255;
  }
  return PhotoPixels(width, height, rgba);
}

void main() {
  group('Dang khuon mat (ML Kit + nguong)', () {
    test('do ty le tren vien hinh bau duc', () {
      final m = measureFace(oval(100, 133))!;
      expect(m.lengthToWidth, closeTo(1.33, 0.02));
      expect(m.jawToWidth, closeTo(0.80, 0.02));
      expect(m.foreheadToWidth, closeTo(0.80, 0.02));
      expect(classifyShape(m), FaceShape.oval);
    });

    test('nam dang: tron, vuong, dai, trai tim', () {
      expect(classifyShape(measureFace(oval(100, 110))!), FaceShape.round);
      expect(
        classifyShape(measureFace(oval(100, 112, power: 3.5))!),
        FaceShape.square,
      );
      expect(classifyShape(measureFace(oval(100, 160))!), FaceShape.long);
      expect(
        classifyShape(
          const FaceMeasure(
            lengthToWidth: 1.3,
            jawToWidth: 0.66,
            foreheadToWidth: 0.88,
          ),
        ),
        FaceShape.heart,
      );
    });

    test('dau nghieng duoc xoay thang truoc khi do', () {
      const angle = 0.3;
      final tilted = [
        for (final p in oval(100, 133))
          Offset(
            p.dx * math.cos(angle) - p.dy * math.sin(angle),
            p.dx * math.sin(angle) + p.dy * math.cos(angle),
          ),
      ];
      final roll = eyeRoll(
        Offset.zero,
        Offset(math.cos(angle), math.sin(angle)),
      );
      expect(roll, closeTo(angle, 0.001));
      final m = measureFace(tilted, roll: roll)!;
      expect(m.lengthToWidth, closeTo(1.33, 0.02));
      // Thu tu hai mat khong anh huong.
      expect(eyeRoll(const Offset(10, 0), Offset.zero), 0);
    });

    test('sat ranh gioi thi ghi them dang gan do', () {
      final near = shapeOf(
        const FaceMeasure(
          lengthToWidth: 1.44,
          jawToWidth: 0.78,
          foreheadToWidth: 0.85,
        ),
      );
      expect((near.shape, near.near), (FaceShape.oval, FaceShape.long));
    });

    test('mat quay nghieng hoac khong co vien thi khong do', () {
      final contour = oval(100, 133);
      expect(
        faceProblem(FaceScan(box: face, contour: contour, yaw: 35)),
        contains('nhìn thẳng'),
      );
      expect(
        faceProblem(const FaceScan(box: face, contour: [])),
        contains('viền khuôn mặt'),
      );
      expect(faceProblem(FaceScan(box: face, contour: contour)), isNull);
    });

    test('doi anh sang NV21 cho ML Kit', () {
      final nv21 = rgbaToNv21(flatPhoto(4, 2, 255, 255, 255), 4, 2);
      expect(nv21.length, 12);
      expect(nv21.sublist(0, 8), everyElement(255));
      expect(nv21.sublist(8), everyElement(128));
    });
  });

  group('Do toc (TensorFlow Lite)', () {
    test('toc ngan: chi phu dinh dau', () {
      final hair = measureHair(
        maskOf((x, y) => x >= 34 && x < 66 && y >= 8 && y < 24),
        face,
      )!;
      expect(hair.length, HairLength.short);
      expect(hair.topVolume, closeTo(0.29, 0.03));
      expect(hair.sideCoverage, 0);
    });

    test('toc ngang vai va toc dai', () {
      HairLength lengthDownTo(int bottom) => measureHair(
        maskOf(
          (x, y) =>
              y >= 10 &&
              y < bottom &&
              x >= 24 &&
              x < 76 &&
              (y < 22 || x < 35 || x >= 65),
        ),
        face,
      )!.length;
      expect(lengthDownTo(70), HairLength.medium);
      expect(lengthDownTo(95), HairLength.long);
    });

    test('khong co toc hoac chi vai o nhieu thi khong bia ket qua', () {
      expect(measureHair(maskOf((x, y) => false), face), isNull);
      expect(measureHair(maskOf((x, y) => x == 50 && y < 5), face), isNull);
    });

    test('ten mau toc', () {
      expect(describeHairColor(25, 20, 20), 'Đen');
      expect(describeHairColor(75, 52, 38), 'Nâu đậm');
      expect(describeHairColor(140, 100, 60), 'Nâu');
      expect(describeHairColor(215, 180, 120), 'Nâu sáng, vàng');
      expect(describeHairColor(150, 40, 45), 'Đỏ');
      expect(describeHairColor(190, 190, 195), 'Bạc, bạch kim');
    });

    test('doc dau ra 6 lop cua mo hinh', () {
      // 4 o: nen, toc, toc, da mat.
      final logits = Float32List(4 * 6);
      for (final (i, winner) in [0, 1, 1, 3].indexed) {
        logits[i * 6 + winner] = 8;
      }
      final input = Float32List(4 * 3)..fillRange(0, 12, 0.2);
      final mask = readSegmentation(logits, input, face);
      expect(mask.size, 2);
      expect(mask.classes, [0, 1, 1, 3]);
      expect(mask.hairProb[1], greaterThan(0.99));
      expect(mask.hairProb[0], lessThan(0.01));
      expect(mask.hairRatio, 0.5);
      expect(mask.red, 51);
    });

    test('vung tach toc bao quanh mat va nam trong anh', () {
      const faceRect = Rect.fromLTRB(400, 300, 600, 560);
      const person = Rect.fromLTRB(0.2, 0.15, 0.8, 1);
      for (final body in [person, null]) {
        final area = hairRegion(faceRect, body, 1000, 1200);
        expect(area.contains(faceRect.topLeft), isTrue);
        expect(area.contains(faceRect.bottomRight), isTrue);
        expect(area.left, greaterThanOrEqualTo(0));
        expect(area.right, lessThanOrEqualTo(1000));
        expect(area.bottom, lessThanOrEqualTo(1200));
      }
    });
  });

  group('Thu mau', () {
    test('chi doi mau o vung toc', () {
      final photo = flatPhoto(4, 4, 30, 25, 25);
      final alpha = Uint8List(16)..[5] = 255;
      final out = recolorHairSync(photo, alpha, 158, 42, 59, 0.6);
      expect(out.sublist(0, 4), [30, 25, 25, 255]);
      // Toc den nhuom do cherry: do hon va sang hon.
      expect(out[20], greaterThan(60));
      expect(out[20], greaterThan(out[21] + 30));
      expect(out[23], 255);
    });

    test('mask duoc phong len dung vi tri', () {
      final photo = flatPhoto(100, 100, 40, 40, 40);
      final alpha = buildHairAlphaSync(photo, maskOf((x, y) => y < 50));
      expect(alpha[10 * 100 + 10], 255);
      expect(alpha[90 * 100 + 10], 0);
    });
  });

  group('YOLOv8n tim nguoi', () {
    const anchors = 3;

    /// Dau ra gia [84, anchors]; moi khung: cx, cy, w, h, diem "person".
    Float32List output(List<List<double>> boxes) {
      final data = Float32List(84 * anchors);
      for (var a = 0; a < boxes.length; a++) {
        for (var row = 0; row < 5; row++) {
          data[row * anchors + a] = boxes[a][row];
        }
      }
      return data;
    }

    // Anh doc 3:4 dat giua o vuong 512: hai ben co vien.
    const content = Rect.fromLTWH(64, 0, 384, 512);

    test('lay nguoi ro va lon nhat, doi ve toa do anh', () {
      final person = decodeYoloPerson(
        output([
          [0.5, 0.5, 0.375, 0.5, 0.9],
          [0.2, 0.2, 0.05, 0.05, 0.95],
        ]),
        anchors: anchors,
        inputSize: 512,
        content: content,
      )!;
      expect(person.confidence, closeTo(0.9, 0.001));
      expect(person.box.left, closeTo(0.25, 0.01));
      expect(person.box.right, closeTo(0.75, 0.01));
      expect(person.box.top, closeTo(0.25, 0.01));
    });

    test('duoi nguong thi khong thay nguoi', () {
      expect(
        decodeYoloPerson(
          output([
            [256, 256, 100, 100, 0.3],
          ]),
          anchors: anchors,
          inputSize: 512,
          content: content,
        ),
        isNull,
      );
    });

    test('khung camera YUV duoc xoay dung chieu', () {
      // Anh cam bien 2x2: diem tren trai trang, con lai den, khong mau.
      final frame = CameraFrame(
        width: 2,
        height: 2,
        planes: [
          Uint8List.fromList([255, 0, 0, 0]),
          Uint8List.fromList([128]),
          Uint8List.fromList([128]),
        ],
        rowStrides: const [2, 1, 1],
        pixelStrides: const [1, 1, 1],
        rotation: 90,
      );
      // Xoay 90 do thuan chieu kim dong ho: diem trang sang goc tren phai.
      expect(frame.rgbAt(1, 0), 0xFFFFFF);
      expect(frame.rgbAt(0, 0), 0);
    });
  });

  test('lich sap toi: bo lich Da dat da qua gio (YC-110)', () {
    final now = DateTime(2026, 12, 28, 14, 0);
    Appointment at(int id, int hour, String status, {int day = 28}) =>
        Appointment(
          id: id,
          customerId: 7,
          customerName: 'A',
          customerPhone: '0900000000',
          barberId: 2,
          barberName: 'B',
          serviceId: 1,
          serviceName: 'C',
          startTime: DateTime(2026, 12, day, hour),
          endTime: DateTime(2026, 12, day, hour, 30),
          price: 1,
          status: status,
        );
    const booked = AppointmentStatus.booked;
    int? next(List<Appointment> all) => nextAppointment(all, now)?.id;

    expect(next([at(1, 9, booked), at(2, 16, booked)]), 2);
    expect(next([at(1, 9, booked), at(3, 9, booked, day: 27)]), isNull);
    // Dang trong gio cua lich da dat thi van tinh.
    expect(next([at(4, 14, booked)]), 4);
    // Da den, dang cat: giu lai du da qua gio hen.
    expect(next([at(5, 9, AppointmentStatus.arrived), at(2, 16, booked)]), 5);
    expect(next([at(6, 13, AppointmentStatus.cutting)]), 6);
    expect(next([at(7, 16, AppointmentStatus.cancelled)]), isNull);
  });

  group('Bang quy tac goi y (YC-113)', () {
    test('thieu dang mat hoac do dai toc thi khong goi y', () {
      for (final (shape, length) in [
        (null, HairLength.short),
        (FaceShape.oval, null),
      ]) {
        expect(
          suggestStyles(shape: shape, length: length, group: StyleGroup.male),
          isEmpty,
        );
      }
    });

    test('moi truong hop co 2 den 3 kieu, co ly do, ten vua o luu', () {
      for (final shape in FaceShape.values) {
        for (final length in HairLength.values) {
          for (final group in StyleGroup.values) {
            final list = suggestStyles(
              shape: shape,
              length: length,
              group: group,
            );
            final where = '$shape $length $group';
            expect(list.length, greaterThanOrEqualTo(2), reason: where);
            expect(list.length, lessThanOrEqualTo(3), reason: where);
            expect(list.map((s) => s.name).toSet().length, list.length);
            for (final s in list) {
              expect(s.name.length, lessThanOrEqualTo(100));
              expect(s.reason, contains('Mặt'), reason: where);
            }
          }
        }
      }
    });

    test('toc ngan khong duoc goi y kieu can toc dai', () {
      const needLonger = [
        'Layer nam',
        'Mullet',
        'Bob ngang cằm',
        'Lob (bob dài ngang vai)',
        'Mái bay',
        'Layer dài',
        'Uốn sóng lơi',
      ];
      for (final shape in FaceShape.values) {
        for (final group in StyleGroup.values) {
          final names = suggestStyles(
            shape: shape,
            length: HairLength.short,
            group: group,
          ).map((s) => s.name);
          expect(names.where(needLonger.contains), isEmpty);
        }
      }
    });

    test('nhom mac dinh va kieu dang de', () {
      expect(defaultGroup(HairLength.short), StyleGroup.male);
      expect(defaultGroup(HairLength.long), StyleGroup.female);
      const fade = HairMeasure(
        length: HairLength.short,
        belowChin: -0.6,
        topVolume: 0.5,
        sideCoverage: 0.1,
        fringe: 0.1,
        imbalance: 0.05,
      );
      expect(guessCurrentStyle(fade), contains('Undercut'));
    });
  });
}
