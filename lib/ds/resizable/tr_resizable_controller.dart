import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Controller managing normalized panel proportions for [TrResizable].
///
/// Guarantees that [ratios] always contain at least 2 entries, stay non-negative,
/// sum to `1.0`, and respect per-panel `minExtent` and `maxExtent` constraints.
class TrResizableController extends ChangeNotifier {
  /// Creates a [TrResizableController].
  ///
  /// [initialRatios] must contain at least 2 finite non-negative values whose
  /// sum is strictly positive; they are normalized automatically to sum `1.0`.
  TrResizableController({
    List<double> initialRatios = const <double>[0.5, 0.5],
    List<double>? minExtents,
    List<double>? maxExtents,
    this.minExtent = 0.0,
    this.minRatio = 0.0,
  }) : assert(minExtent >= 0.0, 'minExtent must not be negative'),
       assert(
         minRatio >= 0.0 && minRatio < 0.5,
         'minRatio must be in [0.0, 0.5)',
       ),
       _minExtents = minExtents != null ? List<double>.from(minExtents) : null {
    if (initialRatios.length < 2) {
      throw ArgumentError.value(
        initialRatios,
        'initialRatios',
        'TrResizableController requires at least 2 panels.',
      );
    }
    if (_minExtents != null) {
      for (var i = 0; i < _minExtents!.length; i++) {
        if (_minExtents![i] < 0 || !_minExtents![i].isFinite) {
          throw ArgumentError.value(
            _minExtents![i],
            'minExtents[$i]',
            'Minimum extent must be finite and non-negative.',
          );
        }
      }
    }

    final normalized = _normalizeRatios(initialRatios);
    _initialRatios = List<double>.unmodifiable(normalized);
    _ratios = List<double>.from(normalized);

    if (maxExtents != null) {
      _validateMaxExtents(maxExtents);
      _maxExtents = List<double>.from(maxExtents);
    }
  }

  static const double _epsilon = 1e-12;

  bool _resizeNotifyScheduled = false;

  late final List<double> _initialRatios;
  late List<double> _ratios;
  List<double>? _minExtents;
  List<double>? _maxExtents;

  /// Default minimum panel extent in logical pixels when [minExtents] does not
  /// specify a value for a given panel index.
  final double minExtent;

  /// Fallback minimum normalized ratio used when [resize] is invoked without
  /// `totalExtent`.
  final double minRatio;

  /// Unmodifiable view of the current normalized panel proportions summing `1.0`.
  List<double> get ratios => List<double>.unmodifiable(_ratios);

  /// Unmodifiable view of the initial normalized panel proportions.
  List<double> get initialRatios => _initialRatios;

  /// Number of managed panels.
  int get panelCount => _ratios.length;

  /// Unmodifiable view of the configured per-panel maximum pixel extents, or
  /// `null` when no maximum extents are configured.
  List<double>? get maxExtents =>
      _maxExtents != null ? List<double>.unmodifiable(_maxExtents!) : null;

  /// Returns the configured minimum pixel extent for panel [index].
  double minExtentFor(int index) {
    RangeError.checkValidIndex(index, _ratios, 'index');
    final list = _minExtents;
    if (list != null && index < list.length) {
      return list[index];
    }
    return minExtent;
  }

  /// Returns the configured maximum pixel extent for panel [index], or `null`
  /// when no upper bound is configured for that panel.
  double? maxExtentFor(int index) {
    RangeError.checkValidIndex(index, _ratios, 'index');
    final list = _maxExtents;
    if (list != null && index < list.length) {
      return list[index];
    }
    return null;
  }

  /// Updates per-panel minimum pixel extents without notifying listeners.
  void updateMinExtents(List<double>? minExtents) {
    if (minExtents != null) {
      for (var i = 0; i < minExtents.length; i++) {
        if (minExtents[i] < 0 || !minExtents[i].isFinite) {
          throw ArgumentError.value(
            minExtents[i],
            'minExtents[$i]',
            'Minimum extent must be finite and non-negative.',
          );
        }
      }
      _minExtents = List<double>.from(minExtents);
    } else {
      _minExtents = null;
    }
  }

  /// Updates per-panel maximum pixel extents without notifying listeners.
  ///
  /// Throws an [ArgumentError] without mutating the current bounds if any entry
  /// is negative, non-finite, or smaller than [minExtentFor] at the same index.
  void updateMaxExtents(List<double>? maxExtents) {
    if (maxExtents != null) {
      _validateMaxExtents(maxExtents);
      _maxExtents = List<double>.from(maxExtents);
    } else {
      _maxExtents = null;
    }
  }

  /// Replaces [ratios] with values normalized to sum `1.0`, notifying listeners
  /// only when at least one proportion changes beyond epsilon.
  ///
  /// Throws an [ArgumentError] without mutating state when [ratios] length does
  /// not match [panelCount], contains negative/non-finite entries, or sums to
  /// `0`.
  void setRatios(List<double> ratios) {
    if (ratios.length != _ratios.length) {
      throw ArgumentError.value(
        ratios,
        'ratios',
        'Expected ${_ratios.length} panel ratios, got ${ratios.length}.',
      );
    }

    final normalized = _normalizeRatios(ratios, paramName: 'ratios');
    var changed = false;
    for (var i = 0; i < _ratios.length; i++) {
      if ((normalized[i] - _ratios[i]).abs() > _epsilon) {
        changed = true;
        break;
      }
    }
    if (!changed) {
      return;
    }

    _ratios = normalized;
    notifyListeners();
  }

  /// Adjusts the split at [index] (`0 .. panelCount - 2`) by normalized
  /// [deltaRatio], shifting space between panels `index` and `index + 1`
  /// while enforcing `minExtent` and `maxExtent` constraints and preserving
  /// sum `1.0`.
  ///
  /// Does not notify listeners when the effective state does not change.
  void resize(
    int index,
    double deltaRatio, {
    double? totalExtent,
    List<double>? minExtents,
    List<double>? maxExtents,
    double? minExtentOverride,
    bool coalesceNotify = false,
  }) {
    RangeError.checkValueInInterval(index, 0, _ratios.length - 2, 'index');
    if (!deltaRatio.isFinite || deltaRatio.abs() <= _epsilon) {
      return;
    }

    final currentLeft = _ratios[index];
    final currentRight = _ratios[index + 1];
    final pairSum = currentLeft + currentRight;

    var minLeft = _effectiveMinRatio(
      index,
      totalExtent: totalExtent,
      minExtents: minExtents,
      minExtentOverride: minExtentOverride,
    );
    var minRight = _effectiveMinRatio(
      index + 1,
      totalExtent: totalExtent,
      minExtents: minExtents,
      minExtentOverride: minExtentOverride,
    );

    if (minLeft + minRight > pairSum) {
      final minTotal = minLeft + minRight;
      if (minTotal > 0) {
        final scale = pairSum / minTotal;
        minLeft *= scale;
        minRight *= scale;
      } else {
        minLeft = 0.0;
        minRight = 0.0;
      }
    }

    final maxLeftRatio = _effectiveMaxRatio(
      index,
      totalExtent: totalExtent,
      maxExtents: maxExtents,
    );
    final maxRightRatio = _effectiveMaxRatio(
      index + 1,
      totalExtent: totalExtent,
      maxExtents: maxExtents,
    );

    final maxFromRightMin = math.max(minLeft, pairSum - minRight);
    final maxFromLeftMax = maxLeftRatio != null
        ? math.min(pairSum, maxLeftRatio)
        : pairSum;
    var maxLeft = math.min(maxFromRightMin, maxFromLeftMax);
    if (maxLeft < minLeft) {
      maxLeft = minLeft;
    }

    var effectiveMinLeft = minLeft;
    if (maxRightRatio != null) {
      final minFromRightMax = math.max(0.0, pairSum - maxRightRatio);
      effectiveMinLeft = math.max(effectiveMinLeft, minFromRightMax);
    }
    if (effectiveMinLeft > maxLeft) {
      effectiveMinLeft = maxLeft;
    }

    final newLeft = (currentLeft + deltaRatio).clamp(effectiveMinLeft, maxLeft);
    final newRight = pairSum - newLeft;

    if ((newLeft - currentLeft).abs() <= _epsilon) {
      return;
    }

    _ratios[index] = newLeft;
    _ratios[index + 1] = newRight;
    _reconcileSum();
    if (coalesceNotify) {
      _notifyResizeListenersCoalesced();
    } else {
      notifyListeners();
    }
  }

  /// Durante arraste, no máximo uma notificação por frame.
  void _notifyResizeListenersCoalesced() {
    if (_resizeNotifyScheduled) return;
    notifyListeners();
    _resizeNotifyScheduled = true;
    SchedulerBinding.instance.scheduleFrameCallback((_) {
      _resizeNotifyScheduled = false;
    });
  }

  @override
  void dispose() {
    _resizeNotifyScheduled = false;
    super.dispose();
  }

  /// Sets the proportion of panel [index] relative to the combined extent of
  /// `[index, index + 1]`, enforcing constraints and preserving sum `1.0`.
  void setPairRatio(
    int index,
    double targetLeftRatio, {
    double? totalExtent,
    List<double>? minExtents,
    List<double>? maxExtents,
    double? minExtentOverride,
    bool coalesceNotify = false,
  }) {
    RangeError.checkValueInInterval(index, 0, _ratios.length - 2, 'index');
    if (!targetLeftRatio.isFinite) {
      return;
    }
    resize(
      index,
      targetLeftRatio - _ratios[index],
      totalExtent: totalExtent,
      minExtents: minExtents,
      maxExtents: maxExtents,
      minExtentOverride: minExtentOverride,
      coalesceNotify: coalesceNotify,
    );
  }

  /// Resizes the split at [index] by [deltaPixels] given [totalExtent] in
  /// logical pixels.
  void resizeByPixels(
    int index,
    double deltaPixels,
    double totalExtent, {
    List<double>? minExtents,
    List<double>? maxExtents,
    double? minExtentOverride,
  }) {
    if (!totalExtent.isFinite || totalExtent <= 0 || !deltaPixels.isFinite) {
      return;
    }
    resize(
      index,
      deltaPixels / totalExtent,
      totalExtent: totalExtent,
      minExtents: minExtents,
      maxExtents: maxExtents,
      minExtentOverride: minExtentOverride,
    );
  }

  /// Restores [ratios] back to [initialRatios], notifying listeners only if
  /// any ratio actually changed.
  void reset() {
    var changed = false;
    for (var i = 0; i < _ratios.length; i++) {
      if ((_ratios[i] - _initialRatios[i]).abs() > _epsilon) {
        changed = true;
        break;
      }
    }
    if (!changed) {
      return;
    }
    _ratios = List<double>.from(_initialRatios);
    notifyListeners();
  }

  double _effectiveMinRatio(
    int index, {
    required double? totalExtent,
    required List<double>? minExtents,
    required double? minExtentOverride,
  }) {
    final controllerPixelMin = minExtentFor(index);
    final widgetPixelMin = (minExtents != null && index < minExtents.length)
        ? minExtents[index]
        : (minExtentOverride ?? 0.0);
    final resolvedPixelMin = math.max(controllerPixelMin, widgetPixelMin);

    if (totalExtent != null && totalExtent > 0) {
      final pixelRatio = (resolvedPixelMin / totalExtent).clamp(0.0, 1.0);
      return math.max(minRatio, pixelRatio);
    }
    return minRatio;
  }

  double? _effectiveMaxRatio(
    int index, {
    required double? totalExtent,
    required List<double>? maxExtents,
  }) {
    if (totalExtent == null || !totalExtent.isFinite || totalExtent <= 0) {
      return null;
    }
    final controllerPixelMax = maxExtentFor(index);
    final rawWidgetPixelMax = (maxExtents != null && index < maxExtents.length)
        ? maxExtents[index]
        : null;
    final widgetPixelMax =
        (rawWidgetPixelMax != null &&
            rawWidgetPixelMax.isFinite &&
            rawWidgetPixelMax >= 0.0)
        ? rawWidgetPixelMax
        : null;

    final double? resolvedPixelMax;
    if (controllerPixelMax != null && widgetPixelMax != null) {
      resolvedPixelMax = math.min(controllerPixelMax, widgetPixelMax);
    } else {
      resolvedPixelMax = controllerPixelMax ?? widgetPixelMax;
    }

    if (resolvedPixelMax == null) {
      return null;
    }
    return (resolvedPixelMax / totalExtent).clamp(0.0, 1.0);
  }

  void _validateMaxExtents(List<double> maxExtents) {
    for (var i = 0; i < maxExtents.length; i++) {
      final value = maxExtents[i];
      if (!value.isFinite || value < 0.0) {
        throw ArgumentError.value(
          value,
          'maxExtents[$i]',
          'Maximum extent must be finite and non-negative.',
        );
      }
      final minForIndex = i < _ratios.length
          ? minExtentFor(i)
          : (_minExtents != null && i < _minExtents!.length
                ? _minExtents![i]
                : minExtent);
      if (value < minForIndex) {
        throw ArgumentError.value(
          value,
          'maxExtents[$i]',
          'Maximum extent must be greater than or equal to minimum extent '
              '($minForIndex).',
        );
      }
    }
  }

  static List<double> _normalizeRatios(
    List<double> raw, {
    String paramName = 'initialRatios',
  }) {
    var sum = 0.0;
    for (var i = 0; i < raw.length; i++) {
      final value = raw[i];
      if (!value.isFinite || value < 0.0) {
        throw ArgumentError.value(
          value,
          '$paramName[$i]',
          'Panel ratios must be finite and non-negative.',
        );
      }
      sum += value;
    }
    if (sum <= 0.0) {
      throw ArgumentError.value(
        raw,
        paramName,
        'Sum of $paramName must be strictly positive.',
      );
    }

    final normalized = List<double>.filled(raw.length, 0.0);
    var prefixSum = 0.0;
    for (var i = 0; i < raw.length - 1; i++) {
      final ratio = raw[i] / sum;
      normalized[i] = ratio;
      prefixSum += ratio;
    }
    normalized[raw.length - 1] = math.max(0.0, 1.0 - prefixSum);
    return normalized;
  }

  void _reconcileSum() {
    var prefixSum = 0.0;
    for (var i = 0; i < _ratios.length - 1; i++) {
      prefixSum += _ratios[i];
    }
    _ratios[_ratios.length - 1] = math.max(0.0, 1.0 - prefixSum);
  }
}
