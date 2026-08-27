import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../src/queue/model/queue_token.dart';
import '../src/queue/model/service_type.dart';

import '../src/queue/model/offline_action.dart';

class QueueService extends GetxService with WidgetsBindingObserver {
  final RxList<QueueToken> tokens = <QueueToken>[].obs;
  final RxList<OfflineAction> offlineActions = <OfflineAction>[].obs;
  final RxBool isOnline = true.obs;
  
  final Map<String, int> _counters = {
    'A': 100,
    'P': 100,
    'B': 100,
    'D': 100,
  };
  
  String? currentServingId;
  int _priorityStreak = 0;
  Timer? _autoTimer;
  final RxBool isAutoAdvanceEnabled = false.obs;
  
  static const String _tokensCacheKey = 'queueflow_tokens_cache';
  static const String _offlineActionsKey = 'queueflow_offline_actions';

  Future<QueueService> init() async {
    WidgetsBinding.instance.addObserver(this);
    await _loadFromCache();
    if (tokens.isEmpty) {
      _seed();
    }
    return this;
  }

  void _seed() {
    final seedPlan = [
      (ServiceTypeKey.general, false),
      (ServiceTypeKey.general, false),
      (ServiceTypeKey.priority, true),
      (ServiceTypeKey.documents, false),
      (ServiceTypeKey.general, false),
      (ServiceTypeKey.payments, false),
      (ServiceTypeKey.priority, true),
      (ServiceTypeKey.general, false),
    ];
    
    for (var plan in seedPlan) {
      _createToken(plan.$1, plan.$2);
    }
    advanceQueue();
    advanceQueue();
  }

  String _generateId() {
    return Random().nextInt(9999999).toString();
  }

  QueueToken _createToken(ServiceTypeKey type, bool isMine) {
    final svc = ServiceType.fromKey(type);
    _counters[svc.prefix] = (_counters[svc.prefix] ?? 100) + 1;
    
    final token = QueueToken(
      id: _generateId(),
      tokenNumber: '${svc.prefix}-${_counters[svc.prefix]}',
      serviceType: type,
      priority: type == ServiceTypeKey.priority,
      status: TokenStatus.waiting,
      createdAt: DateTime.now(),
      isMine: isMine,
    );
    
    tokens.add(token);
    _saveToCache();
    return token;
  }

  QueueToken? getNextToken(List<QueueToken> list) {
    final waiting = list.where((t) => t.status == TokenStatus.waiting).toList();
    if (waiting.isEmpty) return null;
    
    final priorityWaiting = waiting.where((t) => t.priority).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final generalWaiting = waiting.where((t) => !t.priority).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    if (priorityWaiting.isNotEmpty && _priorityStreak < 2) {
      return priorityWaiting.first;
    }
    if (generalWaiting.isNotEmpty) {
      return generalWaiting.first;
    }
    if (priorityWaiting.isNotEmpty) {
      return priorityWaiting.first;
    }
    return null;
  }

  List<QueueToken> simulateServeOrder(List<QueueToken> list) {
    final pool = list.where((t) => t.status == TokenStatus.waiting).map((t) => t.copyWith()).toList();
    final order = <QueueToken>[];
    int streak = 0;
    
    while (pool.isNotEmpty) {
      final priorityWaiting = pool.where((t) => t.priority).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      final generalWaiting = pool.where((t) => !t.priority).toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
        
      QueueToken? pick;
      if (priorityWaiting.isNotEmpty && streak < 2) {
        pick = priorityWaiting.first;
        streak++;
      } else if (generalWaiting.isNotEmpty) {
        pick = generalWaiting.first;
        streak = 0;
      } else if (priorityWaiting.isNotEmpty) {
        pick = priorityWaiting.first;
        streak++;
      } else {
        break;
      }
      
      order.add(pick);
      pool.removeWhere((t) => t.id == pick!.id);
    }
    return order;
  }

  int estimateWaitMinutes(String tokenId) {
    final order = simulateServeOrder(tokens);
    final idx = order.indexWhere((t) => t.id == tokenId);
    if (idx == -1) return 0;
    
    int mins = 0;
    for (int i = 0; i < idx; i++) {
      mins += ServiceType.fromKey(order[i].serviceType).averageWaitMinutes;
    }
    
    if (currentServingId != null) {
      final currentToken = getToken(currentServingId!);
      if (currentToken != null) {
        mins += (ServiceType.fromKey(currentToken.serviceType).averageWaitMinutes / 2).ceil();
      }
    }
    return mins;
  }

  int peopleAhead(String tokenId) {
    final order = simulateServeOrder(tokens);
    final idx = order.indexWhere((t) => t.id == tokenId);
    return idx == -1 ? 0 : idx;
  }

  QueueToken? getToken(String id) {
    return tokens.firstWhereOrNull((t) => t.id == id);
  }

  void advanceQueue() {
    if (currentServingId != null) {
      final curIndex = tokens.indexWhere((t) => t.id == currentServingId);
      if (curIndex != -1 && tokens[curIndex].status == TokenStatus.serving) {
        tokens[curIndex] = tokens[curIndex].copyWith(
          status: TokenStatus.completed,
          completedAt: DateTime.now(),
        );
      }
    }
    
    final next = getNextToken(tokens);
    if (next != null) {
      final nextIndex = tokens.indexWhere((t) => t.id == next.id);
      tokens[nextIndex] = tokens[nextIndex].copyWith(
        status: TokenStatus.serving,
        calledAt: DateTime.now(),
      );
      if (next.priority) {
        _priorityStreak++;
      } else {
        _priorityStreak = 0;
      }
      currentServingId = next.id;
    } else {
      currentServingId = null;
    }
    tokens.refresh();
    _saveToCache();
  }

  void skipCurrent() {
    if (currentServingId == null) return;
    final curIndex = tokens.indexWhere((t) => t.id == currentServingId);
    if (curIndex != -1) {
      tokens[curIndex] = tokens[curIndex].copyWith(status: TokenStatus.skipped);
    }
    currentServingId = null;
    advanceQueue();
  }

  void cancelToken(String id) {
    final index = tokens.indexWhere((t) => t.id == id);
    if (index == -1) return;
    
    tokens[index] = tokens[index].copyWith(status: TokenStatus.cancelled);
    if (currentServingId == id) {
      currentServingId = null;
    }
    tokens.refresh();
    _saveToCache();
  }

  void joinQueue(ServiceTypeKey type) {
    _createToken(type, true);
    if (currentServingId == null) {
      advanceQueue();
    } else {
      tokens.refresh();
    }
  }

  void toggleOnline() {
    isOnline.value = !isOnline.value;
    if (isOnline.value) {
      _saveToCache();
      Get.snackbar('Back Online', 'Queue data synchronized.', 
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFF33C9B0),
        colorText: const Color(0xFFFFFFFF),
        margin: const EdgeInsets.all(16)
      );
    }
  }

  void toggleAutoAdvance(bool enabled) {
    isAutoAdvanceEnabled.value = enabled;
    if (enabled) {
      _autoTimer = Timer.periodic(const Duration(seconds: 4), (_) => advanceQueue());
    } else {
      _autoTimer?.cancel();
      _autoTimer = null;
    }
  }


  Future<void> _saveToCache() async {
    final prefs = await SharedPreferences.getInstance();
    final data = tokens.map((t) => t.toJson()).toList();
    await prefs.setString(_tokensCacheKey, jsonEncode(data));
    
    final offlineData = offlineActions.map((a) => a.toJson()).toList();
    await prefs.setString(_offlineActionsKey, jsonEncode(offlineData));
  }

  Future<void> _loadFromCache() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_tokensCacheKey);
    if (jsonStr != null) {
      final List<dynamic> data = jsonDecode(jsonStr);
      tokens.value = data.map((e) => QueueToken.fromJson(e)).toList();
      
      final servingToken = tokens.firstWhereOrNull((t) => t.status == TokenStatus.serving);
      currentServingId = servingToken?.id;
    }
    
    final offlineStr = prefs.getString(_offlineActionsKey);
    if (offlineStr != null) {
      final List<dynamic> oData = jsonDecode(offlineStr);
      offlineActions.value = oData.map((e) => OfflineAction.fromJson(e)).toList();
    }
  }
}
