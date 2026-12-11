import 'dart:async';

import 'package:sensors_plus/sensors_plus.dart';

/// نتيجة إمالة الهاتف.
enum TiltAction {
  /// إمالة للأسفل (للأمام): إجابة صحيحة.
  correct,

  /// إمالة للأعلى (للخلف): تخطي.
  skip,
}

/// قراءة إمالة الهاتف عبر مقياس التسارع (accelerometer) من sensors_plus.
///
/// طريقة العمل (والهاتف ممسوك عموديًا أمام الجبهة):
/// - إمالة الهاتف للأمام (أعلى الهاتف نحو الأسفل) ترفع قيمة `z`
///   فوق العتبة → [TiltAction.correct].
/// - إمالة الهاتف للخلف (أعلى الهاتف نحو الأعلى) تخفض قيمة `z`
///   تحت العتبة السالبة → [TiltAction.skip].
/// - يجب أن يعود الهاتف للوضع المحايد (عمودي تقريبًا) بين إمالتين،
///   مع حد أدنى 800ms بين حدثين متتاليين (debounce) لتجنب التكرار.
class TiltService {
  TiltService({
    this.debounce = const Duration(milliseconds: 800),
    this.downThreshold = 5.0,
    this.upThreshold = -5.0,
    this.neutralThreshold = 2.5,
  });

  /// أقل مدة بين حدثي إمالة متتاليين.
  final Duration debounce;

  /// عتبة `z` للإمالة للأسفل (صحيح).
  final double downThreshold;

  /// عتبة `z` للإمالة للأعلى (تخطي).
  final double upThreshold;

  /// حد |z| الذي يُعتبر فيه الهاتف في الوضع المحايد.
  final double neutralThreshold;

  final StreamController<TiltAction> _controller =
      StreamController<TiltAction>.broadcast();

  /// بث أحداث الإمالة: صحيح أو تخطي.
  Stream<TiltAction> get tiltStream => _controller.stream;

  StreamSubscription<AccelerometerEvent>? _subscription;
  DateTime? _lastEmittedAt;
  bool _isNeutral = true;

  /// هل الاستماع لمقياس التسارع يعمل الآن؟
  bool get isListening => _subscription != null;

  /// آخر حدث إمالة تم إصداره، إن وُجد.
  TiltAction? lastAction;

  /// بدء الاستماع لمقياس التسارع.
  /// يُستدعى مرة عند بدء الجولة، ويُوقف بـ [stop].
  void start() {
    if (isListening) {
      return;
    }
    _lastEmittedAt = null;
    _isNeutral = true;
    _subscription = accelerometerEventStream().listen(
      _onAccelerometerEvent,
      onError: (_) {
        // خطأ الحساس (مثلًا جهاز بلا مقياس تسارع): نتوقف بهدوء
        // وتستمر اللعبة بالأزرار.
        stop();
      },
    );
  }

  void _onAccelerometerEvent(AccelerometerEvent event) {
    final double z = event.z;

    // الوضع المحايد: الهاتف عمودي تقريبًا (|z| صغير وy كبير).
    if (z.abs() < neutralThreshold && event.y.abs() > 6.0) {
      _isNeutral = true;
      return;
    }

    // لا نطلق حدثًا جديدًا قبل العودة للوضع المحايد.
    if (!_isNeutral) {
      return;
    }

    final DateTime now = DateTime.now();
    if (_lastEmittedAt != null &&
        now.difference(_lastEmittedAt!) < debounce) {
      return;
    }

    TiltAction? action;
    if (z > downThreshold) {
      action = TiltAction.correct;
    } else if (z < upThreshold) {
      action = TiltAction.skip;
    }

    if (action != null) {
      _lastEmittedAt = now;
      _isNeutral = false;
      lastAction = action;
      if (!_controller.isClosed) {
        _controller.add(action);
      }
    }
  }

  /// إيقاف الاستماع لمقياس التسارع (عند انتهاء الجولة مثلًا).
  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  /// إيقاف الاستماع وإغلاق البث نهائيًا.
  Future<void> dispose() async {
    await stop();
    await _controller.close();
  }
}
