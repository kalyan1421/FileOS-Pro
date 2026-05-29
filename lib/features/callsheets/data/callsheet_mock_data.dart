import 'package:flutter/material.dart';

import '../domain/callsheet_models.dart';

class CallSheetMockData {
  CallSheetMockData._();

  static List<Scene> _todaysScenes() => const [
        Scene(
          id: 's-35',
          number: '35',
          synopsis: 'Wedding ceremony — temple courtyard',
          intExt: 'EXT',
          dayNight: 'DAY',
          pageCount: 8.0,
          estHours: 3.0,
          cast: ['Arjun', 'Priya', 'Pandit'],
          specialReqs: ['Crowd 80+', 'Drone'],
        ),
        Scene(
          id: 's-36',
          number: '36',
          synopsis: 'Villain reveal — temple offering hall',
          intExt: 'INT',
          dayNight: 'DAY',
          pageCount: 4.0,
          estHours: 1.5,
          cast: ['Arjun', 'Villain'],
          specialReqs: ['Smoke FX'],
        ),
        Scene(
          id: 's-36a',
          number: '36A',
          synopsis: 'Insert — sacred thread close-up',
          intExt: 'INT',
          dayNight: 'DAY',
          pageCount: 0.5,
          estHours: 0.5,
          cast: ['Pandit'],
        ),
      ];

  static List<CastCall> _todaysCast() => const [
        CastCall(
          id: 'cc-1',
          actorName: 'Arjun Verma',
          characterName: 'Vikram (lead)',
          agentContact: 'Ravi Talents · +91 98765 12345',
          onSetTime: TimeOfDay(hour: 7, minute: 0),
          makeupMinutes: 90,
          costumeMinutes: 30,
        ),
        CastCall(
          id: 'cc-2',
          actorName: 'Priya Shankar',
          characterName: 'Anjali (lead)',
          agentContact: 'Self · +91 98765 67890',
          onSetTime: TimeOfDay(hour: 7, minute: 0),
          makeupMinutes: 150,
          costumeMinutes: 60,
        ),
        CastCall(
          id: 'cc-3',
          actorName: 'Raghav Reddy',
          characterName: 'Villain (supporting)',
          agentContact: 'Reddy Stars · +91 98765 33333',
          onSetTime: TimeOfDay(hour: 13, minute: 0),
          makeupMinutes: 60,
          costumeMinutes: 30,
        ),
        CastCall(
          id: 'cc-4',
          actorName: 'Murthy Sharma',
          characterName: 'Pandit',
          onSetTime: TimeOfDay(hour: 7, minute: 0),
          makeupMinutes: 30,
          costumeMinutes: 15,
        ),
      ];

  static List<DeptNote> _todaysDeptNotes() => const [
        DeptNote(
          id: 'dn-1',
          deptCode: 'CAM-002',
          deptName: 'Camera',
          callTime: TimeOfDay(hour: 5, minute: 30),
          crewCount: 14,
          notes:
              'A-cam: Alexa Mini + 28-80. B-cam: Komodo on Steadicam for Sc35. Drone cleared for aerial — coordinator on site.',
        ),
        DeptNote(
          id: 'dn-2',
          deptCode: 'ART-003',
          deptName: 'Art',
          callTime: TimeOfDay(hour: 3, minute: 0),
          crewCount: 28,
          notes:
              'Wedding set dressed from night before. Final flower garlands at 06:00. Mandap centerpiece — verify with director.',
        ),
        DeptNote(
          id: 'dn-3',
          deptCode: 'SND-005',
          deptName: 'Sound',
          callTime: TimeOfDay(hour: 5, minute: 30),
          crewCount: 6,
          notes:
              'Boom + 4× lavs. Pandit Sc36A — wireless. NO playback for Sc35 — live mantras.',
        ),
        DeptNote(
          id: 'dn-4',
          deptCode: 'COS-006',
          deptName: 'Costume',
          callTime: TimeOfDay(hour: 4, minute: 30),
          crewCount: 9,
          notes:
              'Bridal lehenga steam-pressed by 05:30. Villain charge-and-go from costume truck.',
        ),
        DeptNote(
          id: 'dn-5',
          deptCode: 'MKP-007',
          deptName: 'Makeup',
          callTime: TimeOfDay(hour: 4, minute: 30),
          crewCount: 7,
          notes:
              '5 mehndi artists at 05:30. Villain SFX scar Sc36 — 45 min. Touch-ups every 90 min outdoors.',
        ),
        DeptNote(
          id: 'dn-6',
          deptCode: 'LGT-004',
          deptName: 'Lighting',
          callTime: TimeOfDay(hour: 5, minute: 0),
          crewCount: 11,
          notes:
              'Bounce setup ready at 06:30. HMI 18K rigged for backlight from north entrance.',
        ),
      ];

  static List<TransportItem> _todaysTransport() => const [
        TransportItem(
          id: 't-1',
          vehicle: 'Innova Crysta #1',
          pickupLocation: 'Taj Krishna · Banjara Hills',
          pickupTime: TimeOfDay(hour: 4, minute: 15),
          passengers: ['Arjun Verma'],
        ),
        TransportItem(
          id: 't-2',
          vehicle: 'Innova Crysta #2',
          pickupLocation: 'Taj Krishna · Banjara Hills',
          pickupTime: TimeOfDay(hour: 4, minute: 0),
          passengers: ['Priya Shankar'],
        ),
        TransportItem(
          id: 't-3',
          vehicle: 'Mini Bus · 25 seater',
          pickupLocation: 'Base camp · Madhapur',
          pickupTime: TimeOfDay(hour: 4, minute: 30),
          passengers: [
            'Camera dept (14)',
            'Sound (6)',
            'Costume (5)',
          ],
        ),
        TransportItem(
          id: 't-4',
          vehicle: 'Tempo Traveller',
          pickupLocation: 'Base camp · Madhapur',
          pickupTime: TimeOfDay(hour: 4, minute: 30),
          passengers: ['Art dept (15)'],
        ),
      ];

  static CallSheet buildToday() {
    final today = DateTime.now();
    return CallSheet(
      id: 'cs-today',
      dayNumber: 12,
      totalDays: 45,
      shootDate: DateTime(today.year, today.month, today.day),
      revisionNum: 1,
      status: CallSheetStatus.sent,
      locationName: 'Annapurna Studios — Floor 3',
      locationAddress: 'Road No. 2, Banjara Hills, Hyderabad — 500034',
      nearestHospital: 'Apollo Hospitals · 2.4 km · 040-2360-7777',
      weather: 'Partly cloudy · 28°C · light breeze',
      sunrise: '05:58 AM',
      generalCall: const TimeOfDay(hour: 5, minute: 30),
      firstShot: const TimeOfDay(hour: 7, minute: 0),
      wrap: const TimeOfDay(hour: 19, minute: 0),
      scenes: _todaysScenes(),
      castCalls: _todaysCast(),
      deptNotes: _todaysDeptNotes(),
      transport: _todaysTransport(),
      receipts: [
        CallSheetReceipt(
          userId: 'u-1',
          name: 'Vikram (DOP)',
          deptCode: 'CAM-002',
          channel: CallSheetChannel.whatsapp,
          confirmedAt: today.subtract(const Duration(hours: 9)),
        ),
        CallSheetReceipt(
          userId: 'u-2',
          name: 'Manisha (Art)',
          deptCode: 'ART-003',
          channel: CallSheetChannel.whatsapp,
          confirmedAt: today.subtract(const Duration(hours: 8)),
        ),
        CallSheetReceipt(
          userId: 'u-3',
          name: 'Anand (Sound)',
          deptCode: 'SND-005',
          channel: CallSheetChannel.app,
          confirmedAt: today.subtract(const Duration(hours: 7)),
        ),
        CallSheetReceipt(
          userId: 'u-4',
          name: 'Priya (Costume)',
          deptCode: 'COS-006',
          channel: CallSheetChannel.whatsapp,
          confirmedAt: today.subtract(const Duration(hours: 6)),
        ),
        CallSheetReceipt(
          userId: 'u-5',
          name: 'Ramesh (Lighting)',
          deptCode: 'LGT-004',
          channel: CallSheetChannel.whatsapp,
          confirmedAt: today.subtract(const Duration(hours: 6)),
        ),
      ],
      expectedReceipts: 6,
      safetyNotes: const [
        'Stunt sequence in Sc 36 — safety coordinator on set from 12:00',
        'Outdoor temperatures — hydration stations at 4 corners',
      ],
      advanceSchedule: const [
        'Day 13 (tomorrow): Sc 37-38 — Song "Roja" — EXT Vizag beach',
        'Day 14: Sc 39-40 — EXT Vizag (cont.)',
      ],
      sentAt: today.subtract(const Duration(hours: 11)),
      sentBy: 'Kiran (1st AD)',
      whatsappSent: true,
      emailSent: true,
    );
  }

  static CallSheet buildHistory({
    required int dayNumber,
    required int daysAgo,
    required String location,
    required CallSheetStatus status,
  }) {
    final date = DateTime.now().subtract(Duration(days: daysAgo));
    return CallSheet(
      id: 'cs-d$dayNumber',
      dayNumber: dayNumber,
      totalDays: 45,
      shootDate: DateTime(date.year, date.month, date.day),
      status: status,
      locationName: location,
      locationAddress: 'Hyderabad',
      generalCall: const TimeOfDay(hour: 5, minute: 30),
      firstShot: const TimeOfDay(hour: 6, minute: 45),
      wrap: const TimeOfDay(hour: 19, minute: 30),
      scenes: const [],
      castCalls: const [],
      deptNotes: const [],
      transport: const [],
      sentAt: date,
      sentBy: 'Kiran (1st AD)',
      whatsappSent: true,
      emailSent: true,
    );
  }

  static CallSheet buildTomorrowDraft() {
    final t = DateTime.now().add(const Duration(days: 1));
    return CallSheet(
      id: 'cs-tomorrow',
      dayNumber: 13,
      totalDays: 45,
      shootDate: DateTime(t.year, t.month, t.day),
      revisionNum: 1,
      status: CallSheetStatus.draft,
      locationName: 'Vizag Beach — Yarada',
      locationAddress: 'Yarada Beach, Visakhapatnam — 530005',
      nearestHospital: 'King George Hospital · 12 km',
      weather: 'Clear · 29°C · sea breeze 12 km/h',
      sunrise: '05:54 AM',
      generalCall: const TimeOfDay(hour: 5, minute: 30),
      firstShot: const TimeOfDay(hour: 6, minute: 45),
      wrap: const TimeOfDay(hour: 19, minute: 30),
      scenes: const [
        Scene(
          id: 's-37',
          number: '37',
          synopsis: 'Song "Roja" — beach montage, sunrise',
          intExt: 'EXT',
          dayNight: 'DAWN',
          pageCount: 3.0,
          estHours: 4.0,
          cast: ['Arjun', 'Priya'],
          specialReqs: ['Crane', 'Drone', 'Wind machine'],
        ),
        Scene(
          id: 's-38',
          number: '38',
          synopsis: 'Stunt — Arjun saves Priya from rough waves',
          intExt: 'EXT',
          dayNight: 'DAY',
          pageCount: 5.0,
          estHours: 4.0,
          cast: ['Arjun', 'Priya', 'Stunt double'],
          specialReqs: ['Stunt coord', 'Safety boat', 'Rescue divers'],
        ),
      ],
      castCalls: const [
        CastCall(
          id: 'cc-t1',
          actorName: 'Arjun Verma',
          characterName: 'Vikram',
          onSetTime: TimeOfDay(hour: 6, minute: 30),
          makeupMinutes: 60,
          costumeMinutes: 30,
        ),
        CastCall(
          id: 'cc-t2',
          actorName: 'Priya Shankar',
          characterName: 'Anjali',
          onSetTime: TimeOfDay(hour: 6, minute: 30),
          makeupMinutes: 120,
          costumeMinutes: 45,
        ),
      ],
      deptNotes: const [
        DeptNote(
          id: 'dn-t1',
          deptCode: 'CAM-002',
          deptName: 'Camera',
          callTime: TimeOfDay(hour: 4, minute: 30),
          crewCount: 14,
          notes: 'Crane setup before sunrise. Drone for aerial.',
        ),
        DeptNote(
          id: 'dn-t2',
          deptCode: 'STN-014',
          deptName: 'Stunts',
          callTime: TimeOfDay(hour: 5, minute: 0),
          crewCount: 8,
          notes:
              'Rescue divers + safety boat in water by 06:00. Tide chart attached.',
        ),
      ],
      transport: const [],
      safetyNotes: const [
        'Stunt coordinator must approve every shot involving water',
        'Tide times: high 09:14, low 15:20 — finish water shots before high',
      ],
      advanceSchedule: const ['Day 14: Sc 39-40 — EXT Vizag (cont.)'],
      expectedReceipts: 6,
    );
  }

  static CallSheetSnapshot build() {
    final today = buildToday();
    final history = [
      buildHistory(
          dayNumber: 11,
          daysAgo: 1,
          location: 'Annapurna Studios — Floor 3',
          status: CallSheetStatus.completed),
      buildHistory(
          dayNumber: 10,
          daysAgo: 2,
          location: 'Ramoji Film City — Outdoor Set 4',
          status: CallSheetStatus.completed),
      buildHistory(
          dayNumber: 9,
          daysAgo: 3,
          location: 'Ramoji Film City — Outdoor Set 4',
          status: CallSheetStatus.completed),
      buildHistory(
          dayNumber: 8,
          daysAgo: 4,
          location: 'Annapurna Studios — Floor 2',
          status: CallSheetStatus.completed),
    ];

    final dprs = [
      Dpr(
        id: 'dpr-11',
        callSheetId: 'cs-d11',
        dayNumber: 11,
        shootDate: DateTime.now().subtract(const Duration(days: 1)),
        firstShotActual: const TimeOfDay(hour: 7, minute: 12),
        lunchBreakMinutes: 60,
        wrapActual: const TimeOfDay(hour: 19, minute: 45),
        sceneOutcomes: const [
          SceneOutcome(sceneId: 's-33', status: SceneStatus.done, pagesShot: 6.0),
          SceneOutcome(sceneId: 's-34', status: SceneStatus.partial, pagesShot: 2.5, note: 'Carry to day 12'),
        ],
        crewByDept: const {'CAM': 14, 'ART': 28, 'SND': 6, 'LGT': 11},
        pettyCashTotal: 11200,
        incidents: '',
        notes: 'Smooth day. Carried half of Sc 34 to tomorrow.',
        signedBy: 'Kiran (1st AD)',
        signedAt: DateTime.now().subtract(const Duration(hours: 28)),
        sent: true,
      ),
    ];

    return CallSheetSnapshot(
      all: [today, ...history],
      today: today,
      tomorrowDraft: buildTomorrowDraft(),
      dprs: dprs,
    );
  }
}
