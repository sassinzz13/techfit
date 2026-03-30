/// GPS-based workout tracking service for running/walking exercises.
///
/// Uses the Geolocator package to stream location updates, compute cumulative
/// distance, and convert milestones into XP events.
library;

import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../Models/workout_session.dart';

// ---------------------------------------------------------------------------
// GPS Workout Service
// ---------------------------------------------------------------------------

class GpsWorkoutService {
  StreamSubscription<Position>? _positionSub;
  Position? _lastPosition;

  /// Total distance covered in this session (meters).
  double _totalDistance = 0.0;

  /// How many 100 m milestones have already been rewarded.
  int _lastMilestoneCount = 0;

  /// Emits the cumulative distance in meters on every location update.
  Stream<double> get distanceStream => _distanceController.stream;
  final _distanceController = StreamController<double>.broadcast();

  /// Emits whenever a new 100 m milestone is reached, carrying the total meters.
  Stream<double> get milestoneStream => _milestoneController.stream;
  final _milestoneController = StreamController<double>.broadcast();

  /// Current pace in minutes per km (0 if not moving).
  double currentPaceMinPerKm = 0;

  // ---- Lifecycle -----------------------------------------------------------

  /// Request permissions and start listening for GPS updates.
  Future<bool> start() async {
    final ok = await _ensurePermissions();
    if (!ok) return false;

    _totalDistance = 0;
    _lastMilestoneCount = 0;
    _lastPosition = null;

    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 5, // update every 5 meters
    );

    _positionSub = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen(_onPosition);

    return true;
  }

  /// Stop the location stream.
  Future<void> stop() async {
    await _positionSub?.cancel();
    _positionSub = null;
  }

  /// Release resources.
  Future<void> dispose() async {
    await stop();
    await _distanceController.close();
    await _milestoneController.close();
  }

  /// Apply accumulated distance to a [WorkoutSession] and emit XP events for
  /// each new 100 m milestone.
  void syncToSession(WorkoutSession session) {
    final milestones = (_totalDistance / 100).floor();
    if (milestones > _lastMilestoneCount) {
      session.addDistanceMilestone(_totalDistance);
      _lastMilestoneCount = milestones;
    }
    session.distanceCovered = _totalDistance;
  }

  // ---- Internal ------------------------------------------------------------

  void _onPosition(Position position) {
    if (_lastPosition != null) {
      final delta = Geolocator.distanceBetween(
        _lastPosition!.latitude,
        _lastPosition!.longitude,
        position.latitude,
        position.longitude,
      );
      _totalDistance += delta;

      // Pace (min/km) from speed (m/s).
      if (position.speed > 0.3) {
        currentPaceMinPerKm = (1000 / position.speed) / 60;
      } else {
        currentPaceMinPerKm = 0;
      }

      _distanceController.add(_totalDistance);

      // Check milestones.
      final milestones = (_totalDistance / 100).floor();
      if (milestones > _lastMilestoneCount) {
        _milestoneController.add(_totalDistance);
      }
    }
    _lastPosition = position;
  }

  Future<bool> _ensurePermissions() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return false;
    }
    if (permission == LocationPermission.deniedForever) return false;

    return true;
  }
}
