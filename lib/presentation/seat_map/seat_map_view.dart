import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/seat.dart';
import '../../domain/selection_rules.dart';
import '../../state/booking_controller.dart';
import '../../state/venue_controller.dart';
import 'held_seat_card.dart';
import 'seat_painter.dart';
import 'spatial_index.dart';

class SeatMapView extends ConsumerStatefulWidget {
  const SeatMapView({super.key});

  @override
  ConsumerState<SeatMapView> createState() => _SeatMapViewState();
}

class _SeatMapViewState extends ConsumerState<SeatMapView>
    with TickerProviderStateMixin {
  static const _canvas = Size(1200, 760);

  final _transform = TransformationController();
  late final _zoom = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 350),
  );
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );
  Animation<Matrix4>? _animation;
  SpatialIndex? _index;
  Size? _viewport;

  @override
  void initState() {
    super.initState();
    _zoom.addListener(() => _transform.value = _animation!.value);
  }

  @override
  void dispose() {
    _zoom.dispose();
    _pulse.dispose();
    _transform.dispose();
    super.dispose();
  }

  Matrix4 _matrix(double s, double tx, double ty) =>
      Matrix4(s, 0, 0, 0, 0, s, 0, 0, 0, 0, s, 0, tx, ty, 0, 1);

  void _onTap(Offset p) {
    final venue = ref.read(venueProvider).value;
    final view = _viewport!;
    if (venue == null) return;

    // zoomed out: first tap zooms in
    if (_transform.value.storage[0] < 1.8) {
      const s = 3.0;
      _animation = Matrix4Tween(
        begin: _transform.value,
        end: _matrix(s, view.width / 2 - p.dx * s, view.height / 2 - p.dy * s),
      ).animate(CurvedAnimation(parent: _zoom, curve: Curves.easeOutCubic));
      _zoom.forward(from: 0);
      return;
    }

    final id = (_index ??= SpatialIndex(venue.seats.values)).nearest(p);
    if (id == null) return;
    HapticFeedback.selectionClick();

    if (venue.seats[id]!.status == SeatStatus.held) {
      showHeldSeatCard(context, id);
      return;
    }

    final result = ref.read(bookingProvider.notifier).toggle(id);
    final message = switch (result) {
      SelectionResult.limitReached =>
        'You can pick up to ${venue.maxSeats} seats',
      SelectionResult.unavailable => 'That seat is not available',
      _ => null,
    };
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final venue = ref.watch(venueProvider).value;
    final selected = ref.watch(bookingProvider.select((b) => b.selected));
    final waiting = ref.watch(bookingProvider.select((b) => b.waiting));
    final seats = [for (final id in selected) venue!.seats[id]!];
    final queued = [for (final id in waiting) venue!.seats[id]!];
    final newest = selected.isEmpty ? null : selected.last;

    if (queued.isEmpty) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final view = constraints.biggest;
        final byWidth = view.width / _canvas.width;
        final byHeight = view.height / _canvas.height;
        final fit = byWidth < byHeight ? byWidth : byHeight;
        if (view != _viewport) {
          _viewport = view;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _transform.value = _matrix(
                fit,
                (view.width - _canvas.width * fit) / 2,
                (view.height - _canvas.height * fit) / 2,
              );
            }
          });
        }

        return InteractiveViewer(
          transformationController: _transform,
          constrained: false,
          minScale: fit * .9,
          maxScale: 6,
          boundaryMargin: const EdgeInsets.all(600),
          onInteractionStart: (_) => _zoom.stop(),
          child: GestureDetector(
            onTapUp: (d) => _onTap(d.localPosition),
            child: SizedBox.fromSize(
              size: _canvas,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RepaintBoundary(
                    child: CustomPaint(painter: SeatPainter(venue)),
                  ),
                  RepaintBoundary(
                    child: TweenAnimationBuilder<double>(
                      key: ValueKey(newest),
                      tween: Tween(begin: .4, end: 1),
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutBack,
                      builder: (_, pop, _) => CustomPaint(
                        painter: SelectionPainter(seats, newest, pop),
                      ),
                    ),
                  ),
                  if (queued.isNotEmpty)
                    RepaintBoundary(
                      child: CustomPaint(
                        painter: WaitingPainter(queued, _pulse),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
