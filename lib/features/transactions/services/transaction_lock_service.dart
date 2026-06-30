import 'dart:async';

import 'package:flutter/foundation.dart';

//////////////////////////////////////////////////
// TRANSACTION LOCK SERVICE
//////////////////////////////////////////////////

class TransactionLockService {
  //////////////////////////////////////////////////
  // CONSTRUCTOR
  //////////////////////////////////////////////////

  TransactionLockService._();

  //////////////////////////////////////////////////
  // INITIALIZATION
  //////////////////////////////////////////////////

  static bool _isInitialized =
      false;

  //////////////////////////////////////////////////
  // ACTIVE LOCKS
  //////////////////////////////////////////////////

  static final Set<String>
      _activeLocks = {};

  //////////////////////////////////////////////////
  // LOCK TIMES
  //////////////////////////////////////////////////

  static final Map<String, DateTime>
      _lockTimes = {};

  //////////////////////////////////////////////////
  // LOCK OWNERS
  //////////////////////////////////////////////////

  static final Map<String, String>
      _lockOwners = {};

  //////////////////////////////////////////////////
  // FORCED RELEASES
  //////////////////////////////////////////////////

  static final Set<String>
      _forcedReleases = {};

  //////////////////////////////////////////////////
  // CLEANING STATE
  //////////////////////////////////////////////////

  static bool _isCleaning =
      false;

  //////////////////////////////////////////////////
  // CLEANUP TIMER
  //////////////////////////////////////////////////

  static Timer? _cleanupTimer;

  //////////////////////////////////////////////////
  // CONFIGURATION
  //////////////////////////////////////////////////

  static const Duration
      _lockTimeout =
      Duration(
    minutes: 5,
  );

  static const Duration
      _deadlockThreshold =
      Duration(
    minutes: 10,
  );

  static const Duration
      _cleanupInterval =
      Duration(
    minutes: 1,
  );

  //////////////////////////////////////////////////
  // INITIALIZE
  //////////////////////////////////////////////////

  static void initialize() {
    try {
      //////////////////////////////////////////////////
      // ALREADY INITIALIZED
      //////////////////////////////////////////////////

      if (_isInitialized) {
        return;
      }

      //////////////////////////////////////////////////
      // PREVENT DUPLICATE TIMERS
      //////////////////////////////////////////////////

      _cleanupTimer?.cancel();

      //////////////////////////////////////////////////
      // START PERIODIC CLEANUP
      //////////////////////////////////////////////////

      _cleanupTimer =
          Timer.periodic(
        _cleanupInterval,
        (_) async {
          await cleanupStaleLocks();
        },
      );

      //////////////////////////////////////////////////
      // MARK INITIALIZED
      //////////////////////////////////////////////////

      _isInitialized = true;

      debugPrint(
        'TRANSACTION LOCK SERVICE INITIALIZED',
      );
    } catch (e) {
      debugPrint(
        'LOCK INITIALIZATION ERROR -> $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // DISPOSE
  //////////////////////////////////////////////////

  static void dispose() {
    try {
      //////////////////////////////////////////////////
      // CANCEL TIMER
      //////////////////////////////////////////////////

      _cleanupTimer?.cancel();

      _cleanupTimer = null;

      //////////////////////////////////////////////////
      // RESET
      //////////////////////////////////////////////////

      _isInitialized = false;

      debugPrint(
        'TRANSACTION LOCK SERVICE DISPOSED',
      );
    } catch (e) {
      debugPrint(
        'LOCK DISPOSE ERROR -> $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // VALIDATE TRANSACTION ID
  //////////////////////////////////////////////////

  static bool isValidId(
    String transactionId,
  ) {
    return transactionId
        .trim()
        .isNotEmpty;
  }

  //////////////////////////////////////////////////
  // GENERATE OWNER
  //////////////////////////////////////////////////

  static String generateOwner() {
    return DateTime.now()
        .microsecondsSinceEpoch
        .toString();
  }

  //////////////////////////////////////////////////
  // ACQUIRE LOCK
  //////////////////////////////////////////////////

  static Future<void>
      acquireLock(
    String transactionId, {
    String? ownerId,
  }) async {
    //////////////////////////////////////////////////
    // INVALID
    //////////////////////////////////////////////////

    if (!isValidId(
      transactionId,
    )) {
      throw Exception(
        'Invalid transaction ID.',
      );
    }

    try {
      //////////////////////////////////////////////////
      // CLEANUP
      //////////////////////////////////////////////////

      await cleanupStaleLocks();

      //////////////////////////////////////////////////
      // LOCK EXISTS
      //////////////////////////////////////////////////

      if (_activeLocks.contains(
        transactionId,
      )) {
        //////////////////////////////////////////////////
        // DEADLOCK
        //////////////////////////////////////////////////

        if (isDeadlocked(
          transactionId,
        )) {
          await forceReleaseLock(
            transactionId,
          );
        } else {
          throw Exception(
            'Transaction already locked.',
          );
        }
      }

      //////////////////////////////////////////////////
      // OWNER
      //////////////////////////////////////////////////

      final owner =
          ownerId ??
              generateOwner();

      //////////////////////////////////////////////////
      // REGISTER
      //////////////////////////////////////////////////

      _activeLocks.add(
        transactionId,
      );

      _lockTimes[transactionId] =
          DateTime.now();

      _lockOwners[transactionId] =
          owner;

      debugPrint(
        'LOCK ACQUIRED -> $transactionId',
      );
    } catch (e) {
      debugPrint(
        'ACQUIRE LOCK ERROR -> $e',
      );

      rethrow;
    }
  }

  //////////////////////////////////////////////////
  // RELEASE LOCK
  //////////////////////////////////////////////////

  static Future<void>
      releaseLock(
    String transactionId, {
    String? ownerId,
  }) async {
    //////////////////////////////////////////////////
    // INVALID
    //////////////////////////////////////////////////

    if (!isValidId(
      transactionId,
    )) {
      return;
    }

    try {
      //////////////////////////////////////////////////
      // OWNER VALIDATION
      //////////////////////////////////////////////////

      if (ownerId != null) {
        final currentOwner =
            _lockOwners[
                transactionId];

        if (currentOwner !=
            ownerId) {
          debugPrint(
            'LOCK OWNER MISMATCH -> $transactionId',
          );

          return;
        }
      }

      //////////////////////////////////////////////////
      // REMOVE
      //////////////////////////////////////////////////

      _activeLocks.remove(
        transactionId,
      );

      _lockTimes.remove(
        transactionId,
      );

      _lockOwners.remove(
        transactionId,
      );

      _forcedReleases.remove(
        transactionId,
      );

      debugPrint(
        'LOCK RELEASED -> $transactionId',
      );
    } catch (e) {
      debugPrint(
        'RELEASE LOCK ERROR -> $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // FORCE RELEASE
  //////////////////////////////////////////////////

  static Future<void>
      forceReleaseLock(
    String transactionId,
  ) async {
    try {
      //////////////////////////////////////////////////
      // TRACK
      //////////////////////////////////////////////////

      _forcedReleases.add(
        transactionId,
      );

      //////////////////////////////////////////////////
      // RELEASE
      //////////////////////////////////////////////////

      await releaseLock(
        transactionId,
      );

      debugPrint(
        'FORCE LOCK RELEASE -> $transactionId',
      );
    } catch (e) {
      debugPrint(
        'FORCE RELEASE ERROR -> $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // IS LOCKED
  //////////////////////////////////////////////////

  static bool isLocked(
    String transactionId,
  ) {
    if (!isValidId(
      transactionId,
    )) {
      return false;
    }

    return _activeLocks.contains(
      transactionId,
    );
  }

  //////////////////////////////////////////////////
  // FORCE RELEASE CHECK
  //////////////////////////////////////////////////

  static bool wasForceReleased(
    String transactionId,
  ) {
    return _forcedReleases
        .contains(
      transactionId,
    );
  }

  //////////////////////////////////////////////////
  // LOCK OWNER
  //////////////////////////////////////////////////

  static String? getLockOwner(
    String transactionId,
  ) {
    return _lockOwners[
        transactionId];
  }

  //////////////////////////////////////////////////
  // LOCK TIME
  //////////////////////////////////////////////////

  static DateTime? getLockTime(
    String transactionId,
  ) {
    return _lockTimes[
        transactionId];
  }

  //////////////////////////////////////////////////
  // LOCK AGE
  //////////////////////////////////////////////////

  static Duration?
      getLockAge(
    String transactionId,
  ) {
    try {
      final lockTime =
          _lockTimes[
              transactionId];

      if (lockTime == null) {
        return null;
      }

      return DateTime.now()
          .difference(
        lockTime,
      );
    } catch (_) {
      return null;
    }
  }

  //////////////////////////////////////////////////
  // EXPIRED
  //////////////////////////////////////////////////

  static bool isExpired(
    String transactionId,
  ) {
    try {
      final age =
          getLockAge(
        transactionId,
      );

      if (age == null) {
        return false;
      }

      return age >
          _lockTimeout;
    } catch (_) {
      return false;
    }
  }

  //////////////////////////////////////////////////
  // DEADLOCK
  //////////////////////////////////////////////////

  static bool isDeadlocked(
    String transactionId,
  ) {
    try {
      final age =
          getLockAge(
        transactionId,
      );

      if (age == null) {
        return false;
      }

      return age >
          _deadlockThreshold;
    } catch (_) {
      return false;
    }
  }

  //////////////////////////////////////////////////
  // WAIT FOR UNLOCK
  //////////////////////////////////////////////////

  static Future<bool>
      waitForUnlock(
    String transactionId, {
    Duration timeout =
        const Duration(
      seconds: 10,
    ),
  }) async {
    if (!isValidId(
      transactionId,
    )) {
      return false;
    }

    try {
      final start =
          DateTime.now();

      while (isLocked(
        transactionId,
      )) {
        final elapsed =
            DateTime.now()
                .difference(
          start,
        );

        if (elapsed >
            timeout) {
          return false;
        }

        await Future.delayed(
          const Duration(
            milliseconds: 200,
          ),
        );
      }

      return true;
    } catch (_) {
      return false;
    }
  }

  //////////////////////////////////////////////////
  // CLEANUP EXPIRED LOCKS
  //////////////////////////////////////////////////

  static Future<void>
      cleanupExpiredLocks() async {
    //////////////////////////////////////////////////
    // DUPLICATE CLEANING
    //////////////////////////////////////////////////

    if (_isCleaning) {
      return;
    }

    try {
      _isCleaning = true;

      final List<String>
          expiredLocks = [];

      //////////////////////////////////////////////////
      // SAFE ITERATION
      //////////////////////////////////////////////////

      for (final id
          in List<String>.from(
        _activeLocks,
      )) {
        if (isExpired(id)) {
          expiredLocks.add(
            id,
          );
        }
      }

      //////////////////////////////////////////////////
      // REMOVE EXPIRED
      //////////////////////////////////////////////////

      for (final id
          in expiredLocks) {
        await releaseLock(
          id,
        );

        debugPrint(
          'EXPIRED LOCK REMOVED -> $id',
        );
      }
    } catch (e) {
      debugPrint(
        'CLEANUP EXPIRED LOCKS ERROR -> $e',
      );
    } finally {
      _isCleaning = false;
    }
  }

  //////////////////////////////////////////////////
  // LEGACY COMPATIBILITY
  //////////////////////////////////////////////////

  static Future<void>
      clearExpiredLocks() async {
    await cleanupExpiredLocks();
  }

  //////////////////////////////////////////////////
  // CLEAR DEADLOCKS
  //////////////////////////////////////////////////

  static Future<void>
      clearDeadlocks() async {
    try {
      final List<String>
          deadlocks = [];

      //////////////////////////////////////////////////
      // SAFE ITERATION
      //////////////////////////////////////////////////

      for (final id
          in List<String>.from(
        _activeLocks,
      )) {
        if (isDeadlocked(id)) {
          deadlocks.add(
            id,
          );
        }
      }

      //////////////////////////////////////////////////
      // FORCE RELEASE
      //////////////////////////////////////////////////

      for (final id
          in deadlocks) {
        await forceReleaseLock(
          id,
        );

        debugPrint(
          'DEADLOCK CLEARED -> $id',
        );
      }
    } catch (e) {
      debugPrint(
        'CLEAR DEADLOCKS ERROR -> $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // CLEANUP STALE LOCKS
  //////////////////////////////////////////////////

  static Future<void>
      cleanupStaleLocks() async {
    try {
      //////////////////////////////////////////////////
      // CLEAN EXPIRED
      //////////////////////////////////////////////////

      await cleanupExpiredLocks();

      //////////////////////////////////////////////////
      // CLEAN DEADLOCKS
      //////////////////////////////////////////////////

      await clearDeadlocks();

      debugPrint(
        'STALE LOCK CLEANUP COMPLETED',
      );
    } catch (e) {
      debugPrint(
        'CLEANUP STALE LOCKS ERROR -> $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // CLEAR ALL LOCKS
  //////////////////////////////////////////////////

  static Future<void>
      clearAllLocks() async {
    try {
      _activeLocks.clear();

      _lockTimes.clear();

      _lockOwners.clear();

      _forcedReleases.clear();

      debugPrint(
        'ALL LOCKS CLEARED',
      );
    } catch (e) {
      debugPrint(
        'CLEAR ALL LOCKS ERROR -> $e',
      );
    }
  }

  //////////////////////////////////////////////////
  // ACTIVE LOCK COUNT
  //////////////////////////////////////////////////

  static int getActiveLockCount() {
    return _activeLocks.length;
  }

  //////////////////////////////////////////////////
  // ACTIVE LOCKS
  //////////////////////////////////////////////////

  static List<String>
      getActiveLocks() {
    return _activeLocks
        .toList();
  }

  //////////////////////////////////////////////////
  // EXPIRED LOCKS
  //////////////////////////////////////////////////

  static List<String>
      getExpiredLocks() {
    final List<String>
        expired = [];

    for (final id
        in List<String>.from(
      _activeLocks,
    )) {
      if (isExpired(id)) {
        expired.add(id);
      }
    }

    return expired;
  }

  //////////////////////////////////////////////////
  // DEADLOCKS
  //////////////////////////////////////////////////

  static List<String>
      getDeadlocks() {
    final List<String>
        deadlocks = [];

    for (final id
        in List<String>.from(
      _activeLocks,
    )) {
      if (isDeadlocked(id)) {
        deadlocks.add(id);
      }
    }

    return deadlocks;
  }

  //////////////////////////////////////////////////
  // LOCK SNAPSHOT
  //////////////////////////////////////////////////

  static List<
          Map<String, dynamic>>
      getLockSnapshot() {
    final List<
            Map<String, dynamic>>
        snapshot = [];

    for (final id
        in List<String>.from(
      _activeLocks,
    )) {
      snapshot.add({
        'transactionId': id,
        'owner':
            _lockOwners[id],
        'createdAt':
            _lockTimes[id]
                ?.toIso8601String(),
        'expired':
            isExpired(id),
        'deadlocked':
            isDeadlocked(id),
        'forceReleased':
            wasForceReleased(
          id,
        ),
      });
    }

    return snapshot;
  }
}