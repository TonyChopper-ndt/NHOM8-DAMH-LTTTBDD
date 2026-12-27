// Kiem tra phan khung dung chung. Chay: flutter test
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nhom8/api_view.dart';
import 'package:nhom8/app_widgets.dart';
import 'package:nhom8/formatters.dart';
import 'package:nhom8/models/appointment_model.dart';
import 'package:nhom8/models/revenue_model.dart';
import 'package:nhom8/services/api_client.dart';

/// Chay [body] voi may chu gia [handler].
Future<T> withServer<T>(
  Future<http.Response> Function(http.Request request) handler,
  Future<T> Function() body,
) => http.runWithClient(body, () => MockClient(handler));

http.Response json(String body, int status) => http.Response(
  body,
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Matcher apiError(int status, String message) => throwsA(
  isA<ApiException>()
      .having((e) => e.statusCode, 'statusCode', status)
      .having((e) => e.message, 'message', contains(message)),
);

void main() {
  test('tien, gio, ngay', () {
    expect(formatMoney(0), '0 đ');
    expect(formatMoney(1000), '1.000 đ');
    expect(formatMoney(100000), '100.000 đ');
    expect(formatMoney(1250000), '1.250.000 đ');
    expect(formatTime(DateTime(2026, 12, 27, 9, 5)), '09:05');
    expect(formatDate(DateTime(2026, 1, 3)), '03/01/2026');
  });

  test('doc lich hen va doanh thu tu JSON cua API', () {
    final a = Appointment.fromJson({
      'id': 4,
      'customerId': 7,
      'customerName': 'Nguyễn Hoàng Nam',
      'customerPhone': '0912345678',
      'barberId': 2,
      'barberName': 'Nguyễn Minh Tuấn',
      'serviceId': 3,
      'serviceName': 'Cắt Fade / Undercut chuẩn',
      'startTime': '2026-12-27T13:30:00',
      'endTime': '2026-12-27T14:00:00',
      'price': 100000.0,
      'hairStyle': null,
      'status': 'Done',
      'paymentId': null,
    });
    expect(a.price, 100000);
    expect(formatTime(a.startTime), '13:30');
    expect(a.paymentId, isNull);
    expect(AppointmentStatus.label(a.status), 'Cắt xong');

    final r = Revenue.fromJson({
      'date': '2026-12-27T00:00:00',
      'total': 0,
      'count': 0,
      'invoices': <dynamic>[],
    });
    expect(r.invoices, isEmpty);
  });

  group('ApiClient (YC-106, YC-126)', () {
    final api = ApiClient();

    test('200 tra JSON, 204 tra null, gui dung dia chi', () async {
      final urls = <String>[];
      await withServer(
        (request) async {
          urls.add('${request.method} ${request.url}');
          return request.method == 'GET'
              ? json('[1,2]', 200)
              : http.Response('', 204);
        },
        () async {
          expect(await api.get('/ServiceApi', query: {}), [1, 2]);
          expect(await api.put('/A/7/done', query: {'barberId': '2'}), isNull);
        },
      );
      expect(urls, [
        'GET http://10.0.2.2:5190/api/ServiceApi',
        'PUT http://10.0.2.2:5190/api/A/7/done?barberId=2',
      ]);
    });

    test('loi nghiep vu lay dung cau cua API', () async {
      await withServer(
        (_) async => json('{"message":"Giờ này đã có người đặt."}', 409),
        () => expectLater(
          api.post('/AppointmentApi', {}),
          apiError(409, 'Giờ này đã có người đặt.'),
        ),
      );
    });

    test('trang loi khong phai JSON la mat ket noi', () async {
      await withServer(
        (_) async => http.Response('<html>Conveyor</html>', 502),
        () => expectLater(api.get('/x'), apiError(0, 'Không kết nối')),
      );
    });

    test('mat mang khi ghi thi bao chua ro da luu chua', () async {
      await withServer(
        (_) async => throw http.ClientException('refused'),
        () async {
          await expectLater(api.delete('/x'), apiError(0, 'Chưa rõ đã lưu'));
          await expectLater(
            api.get('/x'),
            throwsA(
              isA<ApiException>().having(
                (e) => e.message,
                'message',
                'Không kết nối được máy chủ.',
              ),
            ),
          );
        },
      );
    });
  });

  group('ApiView (YC-106)', () {
    Widget app(Widget body) => MaterialApp(
      navigatorObservers: [routeObserver],
      home: Scaffold(body: body),
    );

    testWidgets('mat API thi bo du lieu cu, 5 giay tu tai lai', (tester) async {
      var online = true;
      var calls = 0;
      Widget view(int key) => app(
        ApiView<String>(
          reloadKey: key,
          load: () async {
            calls++;
            if (!online) throw const ApiException('x', 0);
            return 'du lieu $calls';
          },
          builder: (context, data) => Text(data),
        ),
      );

      await tester.pumpWidget(view(0));
      await tester.pumpAndSettle();
      expect(find.text('du lieu 1'), findsOneWidget);

      online = false;
      await tester.pumpWidget(view(1));
      await tester.pumpAndSettle();
      expect(find.text('du lieu 1'), findsNothing);
      expect(
        find.text('Không kết nối được máy chủ. Đang thử lại...'),
        findsOneWidget,
      );

      online = true;
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('du lieu 3'), findsOneWidget);
    });

    testWidgets('loi 501 khong tu thu lai, quay lai man thi tai lai', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        app(
          ApiView<int>(
            load: () async {
              calls++;
              throw const ApiException('Chức năng chưa làm.', 501);
            },
            builder: (context, data) => Text('$data'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Chức năng chưa làm.'), findsOneWidget);
      await tester.pump(const Duration(seconds: 20));
      expect(calls, 1);

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
      await tester.pumpAndSettle();
      navigator.pop();
      await tester.pumpAndSettle();
      expect(calls, 2);
    });
  });

  testWidgets('YC-126 AppButton khoa trong luc dang chay', (tester) async {
    var calls = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppButton(
            label: 'Lưu',
            onPressed: () async {
              calls++;
              await Future<void>.delayed(const Duration(seconds: 1));
            },
          ),
        ),
      ),
    );
    await tester.tap(find.byType(AppButton));
    await tester.pump();
    await tester.tap(find.byType(AppButton), warnIfMissed: false);
    await tester.pump();
    expect(calls, 1);
    await tester.pumpAndSettle(const Duration(seconds: 1));
  });
}
