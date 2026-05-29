import 'package:flutter/material.dart';

enum CallSheetStatus { draft, sent, confirmed, completed }

extension CallSheetStatusX on CallSheetStatus {
  String get label => switch (this) {
        CallSheetStatus.draft => 'Draft',
        CallSheetStatus.sent => 'Sent',
        CallSheetStatus.confirmed => 'Confirmed',
        CallSheetStatus.completed => 'Completed',
      };
}

enum CallSheetChannel { whatsapp, email, app }

enum SceneStatus { notScheduled, scheduled, done, partial, carried, omitted }

extension SceneStatusX on SceneStatus {
  String get label => switch (this) {
        SceneStatus.notScheduled => 'Not scheduled',
        SceneStatus.scheduled => 'Scheduled',
        SceneStatus.done => 'Done',
        SceneStatus.partial => 'Partial',
        SceneStatus.carried => 'Carried',
        SceneStatus.omitted => 'Omitted',
      };
}

class Scene {
  final String id;
  final String number;
  final String synopsis;
  final String intExt; // INT / EXT
  final String dayNight; // DAY / NIGHT
  final double pageCount;
  final double estHours;
  final List<String> cast;
  final List<String> specialReqs;

  const Scene({
    required this.id,
    required this.number,
    required this.synopsis,
    required this.intExt,
    required this.dayNight,
    required this.pageCount,
    required this.estHours,
    this.cast = const [],
    this.specialReqs = const [],
  });
}

class CastCall {
  final String id;
  final String actorName;
  final String characterName;
  final String? agentContact;
  final TimeOfDay onSetTime;
  final int makeupMinutes;
  final int costumeMinutes;
  final String? transportVehicleId;

  const CastCall({
    required this.id,
    required this.actorName,
    required this.characterName,
    this.agentContact,
    required this.onSetTime,
    this.makeupMinutes = 60,
    this.costumeMinutes = 30,
    this.transportVehicleId,
  });

  TimeOfDay get makeupTime =>
      _offset(onSetTime, -(makeupMinutes + costumeMinutes));
  TimeOfDay get costumeTime => _offset(onSetTime, -costumeMinutes);

  CastCall copyWith({
    TimeOfDay? onSetTime,
    int? makeupMinutes,
    int? costumeMinutes,
  }) =>
      CastCall(
        id: id,
        actorName: actorName,
        characterName: characterName,
        agentContact: agentContact,
        onSetTime: onSetTime ?? this.onSetTime,
        makeupMinutes: makeupMinutes ?? this.makeupMinutes,
        costumeMinutes: costumeMinutes ?? this.costumeMinutes,
        transportVehicleId: transportVehicleId,
      );

  static TimeOfDay _offset(TimeOfDay t, int minutes) {
    final total = (t.hour * 60 + t.minute + minutes) % (24 * 60);
    final adjusted = total < 0 ? total + 24 * 60 : total;
    return TimeOfDay(hour: adjusted ~/ 60, minute: adjusted % 60);
  }
}

class DeptNote {
  final String id;
  final String deptCode;
  final String deptName;
  final TimeOfDay callTime;
  final int crewCount;
  final String notes;

  const DeptNote({
    required this.id,
    required this.deptCode,
    required this.deptName,
    required this.callTime,
    required this.crewCount,
    this.notes = '',
  });

  DeptNote copyWith({TimeOfDay? callTime, int? crewCount, String? notes}) =>
      DeptNote(
        id: id,
        deptCode: deptCode,
        deptName: deptName,
        callTime: callTime ?? this.callTime,
        crewCount: crewCount ?? this.crewCount,
        notes: notes ?? this.notes,
      );
}

class TransportItem {
  final String id;
  final String vehicle;
  final String pickupLocation;
  final TimeOfDay pickupTime;
  final List<String> passengers;

  const TransportItem({
    required this.id,
    required this.vehicle,
    required this.pickupLocation,
    required this.pickupTime,
    this.passengers = const [],
  });
}

class CallSheetReceipt {
  final String userId;
  final String name;
  final String deptCode;
  final CallSheetChannel channel;
  final DateTime confirmedAt;

  const CallSheetReceipt({
    required this.userId,
    required this.name,
    required this.deptCode,
    required this.channel,
    required this.confirmedAt,
  });
}

class CallSheet {
  final String id;
  final int dayNumber;
  final int totalDays;
  final DateTime shootDate;
  final int revisionNum;
  final CallSheetStatus status;

  final String locationName;
  final String? locationAddress;
  final String? nearestHospital;
  final String? weather;
  final String? sunrise;
  final TimeOfDay generalCall;
  final TimeOfDay firstShot;
  final TimeOfDay wrap;

  final List<Scene> scenes;
  final List<CastCall> castCalls;
  final List<DeptNote> deptNotes;
  final List<TransportItem> transport;

  final List<CallSheetReceipt> receipts;
  final int expectedReceipts;

  final List<String> safetyNotes;
  final List<String> advanceSchedule;

  final DateTime? sentAt;
  final String? sentBy;
  final bool whatsappSent;
  final bool emailSent;

  const CallSheet({
    required this.id,
    required this.dayNumber,
    required this.totalDays,
    required this.shootDate,
    this.revisionNum = 1,
    required this.status,
    required this.locationName,
    this.locationAddress,
    this.nearestHospital,
    this.weather,
    this.sunrise,
    required this.generalCall,
    required this.firstShot,
    required this.wrap,
    this.scenes = const [],
    this.castCalls = const [],
    this.deptNotes = const [],
    this.transport = const [],
    this.receipts = const [],
    this.expectedReceipts = 0,
    this.safetyNotes = const [],
    this.advanceSchedule = const [],
    this.sentAt,
    this.sentBy,
    this.whatsappSent = false,
    this.emailSent = false,
  });

  double get pageCount =>
      scenes.fold(0.0, (sum, s) => sum + s.pageCount);

  CallSheet copyWith({
    int? revisionNum,
    CallSheetStatus? status,
    TimeOfDay? generalCall,
    TimeOfDay? firstShot,
    TimeOfDay? wrap,
    List<Scene>? scenes,
    List<CastCall>? castCalls,
    List<DeptNote>? deptNotes,
    List<TransportItem>? transport,
    List<CallSheetReceipt>? receipts,
    int? expectedReceipts,
    DateTime? sentAt,
    String? sentBy,
    bool? whatsappSent,
    bool? emailSent,
  }) =>
      CallSheet(
        id: id,
        dayNumber: dayNumber,
        totalDays: totalDays,
        shootDate: shootDate,
        revisionNum: revisionNum ?? this.revisionNum,
        status: status ?? this.status,
        locationName: locationName,
        locationAddress: locationAddress,
        nearestHospital: nearestHospital,
        weather: weather,
        sunrise: sunrise,
        generalCall: generalCall ?? this.generalCall,
        firstShot: firstShot ?? this.firstShot,
        wrap: wrap ?? this.wrap,
        scenes: scenes ?? this.scenes,
        castCalls: castCalls ?? this.castCalls,
        deptNotes: deptNotes ?? this.deptNotes,
        transport: transport ?? this.transport,
        receipts: receipts ?? this.receipts,
        expectedReceipts: expectedReceipts ?? this.expectedReceipts,
        safetyNotes: safetyNotes,
        advanceSchedule: advanceSchedule,
        sentAt: sentAt ?? this.sentAt,
        sentBy: sentBy ?? this.sentBy,
        whatsappSent: whatsappSent ?? this.whatsappSent,
        emailSent: emailSent ?? this.emailSent,
      );
}

class SceneOutcome {
  final String sceneId;
  final SceneStatus status;
  final double pagesShot;
  final String? note;

  const SceneOutcome({
    required this.sceneId,
    required this.status,
    this.pagesShot = 0,
    this.note,
  });

  SceneOutcome copyWith({SceneStatus? status, double? pagesShot, String? note}) =>
      SceneOutcome(
        sceneId: sceneId,
        status: status ?? this.status,
        pagesShot: pagesShot ?? this.pagesShot,
        note: note ?? this.note,
      );
}

class Dpr {
  final String id;
  final String callSheetId;
  final int dayNumber;
  final DateTime shootDate;
  final TimeOfDay? firstShotActual;
  final int lunchBreakMinutes;
  final TimeOfDay? wrapActual;
  final List<SceneOutcome> sceneOutcomes;
  final Map<String, int> crewByDept;
  final double pettyCashTotal;
  final String incidents;
  final String notes;
  final List<int> signatureStrokes; // simplified — bytes for v1
  final String? signedBy;
  final DateTime? signedAt;
  final bool sent;

  const Dpr({
    required this.id,
    required this.callSheetId,
    required this.dayNumber,
    required this.shootDate,
    this.firstShotActual,
    this.lunchBreakMinutes = 0,
    this.wrapActual,
    this.sceneOutcomes = const [],
    this.crewByDept = const {},
    this.pettyCashTotal = 0,
    this.incidents = '',
    this.notes = '',
    this.signatureStrokes = const [],
    this.signedBy,
    this.signedAt,
    this.sent = false,
  });

  Dpr copyWith({
    TimeOfDay? firstShotActual,
    int? lunchBreakMinutes,
    TimeOfDay? wrapActual,
    List<SceneOutcome>? sceneOutcomes,
    String? incidents,
    String? notes,
    String? signedBy,
    DateTime? signedAt,
    bool? sent,
  }) =>
      Dpr(
        id: id,
        callSheetId: callSheetId,
        dayNumber: dayNumber,
        shootDate: shootDate,
        firstShotActual: firstShotActual ?? this.firstShotActual,
        lunchBreakMinutes: lunchBreakMinutes ?? this.lunchBreakMinutes,
        wrapActual: wrapActual ?? this.wrapActual,
        sceneOutcomes: sceneOutcomes ?? this.sceneOutcomes,
        crewByDept: crewByDept,
        pettyCashTotal: pettyCashTotal,
        incidents: incidents ?? this.incidents,
        notes: notes ?? this.notes,
        signatureStrokes: signatureStrokes,
        signedBy: signedBy ?? this.signedBy,
        signedAt: signedAt ?? this.signedAt,
        sent: sent ?? this.sent,
      );

  int get totalScenes => sceneOutcomes.length;
  int get doneScenes =>
      sceneOutcomes.where((o) => o.status == SceneStatus.done).length;
  int get partialScenes =>
      sceneOutcomes.where((o) => o.status == SceneStatus.partial).length;
  int get carriedScenes =>
      sceneOutcomes.where((o) => o.status == SceneStatus.carried).length;
  double get pagesShot =>
      sceneOutcomes.fold(0.0, (s, o) => s + o.pagesShot);
}

class CallSheetSnapshot {
  final List<CallSheet> all;
  final CallSheet? today;
  final CallSheet? tomorrowDraft;
  final List<Dpr> dprs;

  const CallSheetSnapshot({
    required this.all,
    required this.today,
    required this.tomorrowDraft,
    required this.dprs,
  });
}
