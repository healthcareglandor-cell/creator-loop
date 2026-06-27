import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'services/convex_api.dart';
import 'youtube_embed.dart';

void main() {
  runApp(const CreatorLoopApp());
}

const _orange = Color(0xffff7a1a);
const _purple = Color(0xff8b5cf6);
const _surface = Color(0xffffffff);
const _surface2 = Color(0xfff3f3f3);
const _muted = Color(0xff5d5e63);

class CreatorLoopApp extends StatelessWidget {
  const CreatorLoopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return CreatorLoopScope(
      child: MaterialApp(
        title: 'CreatorLoop',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.light,
          scaffoldBackgroundColor: const Color(0xfff5f5f5),
          colorScheme: ColorScheme.light(
            primary: Colors.black,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: const Color(0xff1a1c1c),
            secondary: const Color(0xff5d5e63),
            outline: const Color(0xff7e7576),
            outlineVariant: const Color(0xffcfc4c5),
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.black),
            actionsIconTheme: IconThemeData(color: Colors.black),
          ),
          navigationBarTheme: NavigationBarThemeData(
            backgroundColor: Colors.white,
            indicatorColor: const Color(0xffe2e2e2),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const IconThemeData(color: Colors.black);
              }
              return const IconThemeData(color: Color(0xff5d5e63));
            }),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                );
              }
              return const TextStyle(
                color: Color(0xff5d5e63),
                fontSize: 11,
              );
            }),
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xffe2e2e2)),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xfff3f3f3),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        initialRoute: '/login',
        routes: {
          '/login': (_) => const LoginPage(),
          '/onboarding': (_) => const OnboardingPage(),
          '/feed': (_) => const CreatorShell(initialTab: 0),
          '/submit': (_) => const CreatorShell(initialTab: 1),
          '/dashboard': (_) => const CreatorShell(initialTab: 2),
          '/creator-hub': (_) => const CreatorShell(initialTab: 3),
          '/creator-hub/create': (_) => const CreatorShell(initialTab: 3),
          '/creator-hub/my-requests': (_) => const CreatorShell(initialTab: 3),
          '/creator-hub/my-work': (_) => const CreatorShell(initialTab: 3),
          '/creator-hub/disputes': (_) => const CreatorShell(initialTab: 3),
          '/creator-hub/profile': (_) => const CreatorShell(initialTab: 3),
          '/profile': (_) => const CreatorShell(initialTab: 4),
          '/admin': (_) => const AdminPage(),
        },
      ),
    );
  }
}

class CreatorLoopScope extends StatefulWidget {
  const CreatorLoopScope({super.key, required this.child});

  final Widget child;

  static CreatorLoopState of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_CreatorLoopInherited>()!
        .state;
  }

  @override
  State<CreatorLoopScope> createState() => CreatorLoopState();
}

class CreatorLoopState extends State<CreatorLoopScope> {
  String activeAuthSubject = '';
  String get authSubject => activeAuthSubject;

  final backend = ConvexApi();
  final List<Profile> profiles = [];
  final List<CreatorVideo> videos = [];
  final List<WatchRecord> watchHistory = [];
  final List<CreatorFeedback> feedback = [];
  final List<CreditTransaction> transactions = [];
  final List<HubRequest> hubRequests = [];
  final List<HubApplication> hubApplications = [];
  final List<HubSubmission> hubSubmissions = [];
  final List<HubReview> hubReviews = [];
  final List<HubDispute> hubDisputes = [];
  final List<HubApplicationMessage> hubApplicationMessages = [];
  final List<CreatorNotification> notifications = [];
  final Set<String> pendingWatchRewards = {};

  late Profile currentUser;
  bool backendConnected = false;
  bool backendLoading = true;
  String? backendError;
  int dailyWatchRewards = 0;
  int dailySubmissions = 0;

  CreatorLoopState() {
    currentUser = Profile(
      id: 'u1',
      name: 'Maya Rivers',
      niche: 'Creator Education',
      language: 'English',
      channelLink: 'https://youtube.com/@mayarivers',
      credits: 14,
      trustScore: 92,
      isAdmin: true,
      creatorLevel: 4,
      dailyStreak: 3,
      isPremium: true,
    );
    profiles.addAll([
      currentUser,
      Profile(
        id: 'u2',
        name: 'Arjun Frames',
        niche: 'Filmmaking',
        language: 'English',
        channelLink: 'https://youtube.com/@arjunframes',
        credits: 7,
        trustScore: 84,
        creatorLevel: 2,
        dailyStreak: 1,
        isPremium: false,
      ),
      Profile(
        id: 'u3',
        name: 'Nila Eats',
        niche: 'Food',
        language: 'Tamil',
        channelLink: 'https://youtube.com/@nilaeats',
        credits: 21,
        trustScore: 76,
        suspicious: true,
        creatorLevel: 5,
        dailyStreak: 12,
        isPremium: true,
      ),
    ]);
    videos.addAll([
      CreatorVideo(
        id: 'v1',
        ownerId: 'u2',
        videoUrl: 'https://www.youtube.com/watch?v=_0nDNM0ZZag',
        videoId: '_0nDNM0ZZag',
        title:
            'Varaha Roopam Climax Version - Kantara Chapter 1 | Rishab Shetty',
        niche: 'Creator Education',
        language: 'English',
        description: 'Creator video discovered on CreatorLoop',
        thumbnailUrl:
            'https://lh3.googleusercontent.com/aida-public/AB6AXuBTlEyhZLphgqTBwyMdcYrlxwgO4r1sI_lzennekz-AYwGRspiY8nVNCB837uECNjQE37a0MlkmV9FQ_B14lBxkImDw9DRk73RaHbbU2EPHHFJq5lxxgJUfPY-la_uC08Fay3HkzS3KHsE4vCvOo1BDUJ4CUBMT5_J-K7vGnrLh7_k3kQSORM2pzuQ7D-x7QCTKJf5mVoRnBVHap72lowBGpkEt6J8JeA-aAmhmuN-ATwpX1e3JbZweO34YlpLmbeTQnU4-g8aWA75u',
        channelName: 'Hombale Films',
        publishedAt: '2026-05-01T00:00:00Z',
        feedbackGoal: 'Opening hook and pacing for music discovery',
        status: VideoStatus.active,
        requiredFeedback: true,
        declaredDurationSeconds: 223,
        inAppEngagements: 18,
        boostCredits: 3,
      ),
      CreatorVideo(
        id: 'v2',
        ownerId: 'u3',
        videoUrl: 'https://youtube.com/shorts/aqz-KE-bpKQ',
        videoId: 'aqz-KE-bpKQ',
        title: 'Street food plating in 20 seconds',
        niche: 'Food',
        language: 'Tamil',
        description: 'Does the title match the payoff?',
        thumbnailUrl: 'https://i.ytimg.com/vi/aqz-KE-bpKQ/hqdefault.jpg',
        channelName: 'CreatorLoop demo',
        publishedAt: '2026-05-01T00:00:00Z',
        feedbackGoal: 'Title and payoff match',
        status: VideoStatus.active,
        requiredFeedback: false,
        declaredDurationSeconds: 25,
        inAppEngagements: 31,
        reports: 2,
      ),
      CreatorVideo(
        id: 'v3',
        ownerId: 'u1',
        videoUrl: 'https://www.youtube.com/watch?v=ysz5S6PUM-U',
        videoId: 'ysz5S6PUM-U',
        title: 'How I plan a creator feedback sprint',
        niche: 'Creator Education',
        language: 'English',
        description: 'Need feedback from other education creators.',
        thumbnailUrl: 'https://i.ytimg.com/vi/ysz5S6PUM-U/hqdefault.jpg',
        channelName: 'Maya Rivers',
        publishedAt: '2026-05-12T00:00:00Z',
        feedbackGoal: 'Creator education clarity',
        status: VideoStatus.active,
        requiredFeedback: true,
        declaredDurationSeconds: 122,
        inAppEngagements: 9,
        boostCredits: 5,
      ),
    ]);
    feedback.addAll([
      CreatorFeedback(
        id: 'f1',
        videoId: 'v3',
        authorId: 'u2',
        hookRating: 4,
        titleRating: 5,
        wouldContinue: true,
        text: 'Strong promise. The first example could arrive a little sooner.',
        meaningful: true,
      ),
      CreatorFeedback(
        id: 'f2',
        videoId: 'v3',
        authorId: 'u3',
        hookRating: 3,
        titleRating: 4,
        wouldContinue: false,
        text: 'Useful topic, but the thumbnail needs a clearer focal point.',
        meaningful: true,
      ),
    ]);
    transactions.addAll([
      CreditTransaction('c1', 'u1', 8, 'earned', 'Meaningful feedback rewards'),
      CreditTransaction('c2', 'u1', -5, 'spent', 'Boost inside CreatorLoop'),
    ]);
    hubRequests.addAll([
      HubRequest(
        id: 'hr1',
        creatorId: 'u2',
        type: HubRequestType.thumbnail,
        linkedVideoId: 'v1',
        title: 'Need stronger thumbnail for music discovery',
        description:
            'Looking for two bold thumbnail directions with readable text and a clearer focal point.',
        niche: 'Creator Education',
        language: 'English',
        budgetType: HubBudgetType.credits,
        budgetAmount: 6,
        deadline: DateTime.now().add(const Duration(days: 3)),
        requirements: 'Submit image URL and notes explaining the visual hook.',
        status: HubRequestStatus.open,
        escrowCredits: 6,
        createdAt: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      HubRequest(
        id: 'hr2',
        creatorId: 'u3',
        type: HubRequestType.title,
        title: 'Rewrite title for Tamil food short',
        description: 'Need 3-5 title options that make the payoff clearer.',
        niche: 'Food',
        language: 'Tamil',
        budgetType: HubBudgetType.credits,
        budgetAmount: 4,
        deadline: DateTime.now().add(const Duration(days: 1)),
        requirements: 'Keep titles short and mobile-readable.',
        status: HubRequestStatus.open,
        escrowCredits: 4,
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
      ),
      HubRequest(
        id: 'hr3',
        creatorId: 'u2',
        type: HubRequestType.collaboration,
        title: 'Collab with creator education channel',
        description:
            'Looking for an English-speaking creator to co-create a feedback sprint video.',
        niche: 'Creator Education',
        language: 'English',
        budgetType: HubBudgetType.cash,
        budgetAmount: 2500,
        deadline: DateTime.now().add(const Duration(days: 10)),
        requirements: 'Share channel link, audience fit, and 2 collaboration ideas.',
        status: HubRequestStatus.open,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ]);
  }

  @override
  void initState() {
    super.initState();
    connectBackend();
  }

  @override
  Widget build(BuildContext context) {
    return _CreatorLoopInherited(state: this, child: widget.child);
  }

  Future<SubmitResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final snapshot = await backend.mutation('app:loginUser', {
        'email': email,
        'password': password,
      });
      if (mounted) {
        setState(() {
          activeAuthSubject = 'email|${email.trim().toLowerCase()}';
          applyRemoteSnapshot(snapshot);
          backendConnected = true;
          backendLoading = false;
          backendError = null;
        });
      }
      return SubmitResult(true, 'Login successful.');
    } catch (error) {
      return SubmitResult(false, error.toString());
    }
  }

  Future<SubmitResult> register({
    required String email,
    required String password,
    required String name,
    required String niche,
    required String language,
    required String youtubeChannelLink,
  }) async {
    try {
      final snapshot = await backend.mutation('app:registerUser', {
        'email': email,
        'password': password,
        'name': name,
        'niche': niche,
        'language': language,
        'youtubeChannelLink': youtubeChannelLink,
      });
      if (mounted) {
        setState(() {
          activeAuthSubject = 'email|${email.trim().toLowerCase()}';
          applyRemoteSnapshot(snapshot);
          backendConnected = true;
          backendLoading = false;
          backendError = null;
        });
      }
      return SubmitResult(true, 'Registration successful.');
    } catch (error) {
      return SubmitResult(false, error.toString());
    }
  }

  void logout() {
    setState(() {
      activeAuthSubject = '';
      backendConnected = false;
      backendLoading = false;
    });
  }

  Future<void> resetWatchHistory() async {
    try {
      final snapshot = await backend.mutation('app:resetWatchHistory', {
        'authSubject': authSubject,
      });
      if (mounted) {
        setState(() {
          applyRemoteSnapshot(snapshot);
        });
      }
    } catch (e) {
      debugPrint("Error resetting watch history: $e");
    }
  }

  Future<void> connectBackend() async {
    final requestedAuthSubject = authSubject;
    if (requestedAuthSubject.isEmpty || !requestedAuthSubject.startsWith('email|')) {
      setState(() {
        backendConnected = false;
        backendLoading = false;
      });
      return;
    }
    try {
      final snapshot = await backend.mutation('app:bootstrap', {
        'authSubject': requestedAuthSubject,
        'name': currentUser.name,
        'niche': currentUser.niche,
        'language': currentUser.language,
        'youtubeChannelLink': currentUser.channelLink,
      });
      if (!mounted) return;
      if (requestedAuthSubject != authSubject) return;
      setState(() {
        applyRemoteSnapshot(snapshot);
        backendConnected = true;
        backendLoading = false;
        backendError = null;
      });
    } catch (error) {
      if (!mounted) return;
      if (requestedAuthSubject != authSubject) return;
      setState(() {
        backendConnected = false;
        backendLoading = false;
        backendError = error.toString();
      });
    }
  }

  void applyRemoteSnapshot(Map<String, dynamic> snapshot) {
    final remoteProfiles = (snapshot['profiles'] as List<dynamic>? ?? [])
        .map((value) => Profile.fromJson(value as Map<String, dynamic>))
        .toList();
    final remoteVideos = (snapshot['videos'] as List<dynamic>? ?? [])
        .map((value) => CreatorVideo.fromJson(value as Map<String, dynamic>))
        .toList();
    final remoteFeedback = (snapshot['feedback'] as List<dynamic>? ?? [])
        .map((value) => CreatorFeedback.fromJson(value as Map<String, dynamic>))
        .toList();
    final remoteWatchHistory =
        (snapshot['watchHistory'] as List<dynamic>? ?? [])
            .map((value) => WatchRecord.fromJson(value as Map<String, dynamic>))
            .toList();
    final remoteTransactions =
        (snapshot['creditTransactions'] as List<dynamic>? ?? [])
            .map(
              (value) =>
                  CreditTransaction.fromJson(value as Map<String, dynamic>),
            )
            .toList();
    final remoteHubRequests = (snapshot['hubRequests'] as List<dynamic>? ?? [])
        .map((value) => HubRequest.fromJson(value as Map<String, dynamic>))
        .toList();
    final remoteHubApplications = (snapshot['hubApplications'] as List<dynamic>? ?? [])
        .map((value) => HubApplication.fromJson(value as Map<String, dynamic>))
        .toList();
    final remoteHubSubmissions = (snapshot['hubSubmissions'] as List<dynamic>? ?? [])
        .map((value) => HubSubmission.fromJson(value as Map<String, dynamic>))
        .toList();
    final remoteHubReviews = (snapshot['hubReviews'] as List<dynamic>? ?? [])
        .map((value) => HubReview.fromJson(value as Map<String, dynamic>))
        .toList();
    final remoteHubDisputes = (snapshot['hubDisputes'] as List<dynamic>? ?? [])
        .map((value) => HubDispute.fromJson(value as Map<String, dynamic>))
        .toList();
    final remoteHubApplicationMessages = (snapshot['hubApplicationMessages'] as List<dynamic>? ?? [])
        .map((value) => HubApplicationMessage.fromJson(value as Map<String, dynamic>))
        .toList();
    final remoteNotifications = (snapshot['notifications'] as List<dynamic>? ?? [])
        .map((value) => CreatorNotification.fromJson(value as Map<String, dynamic>))
        .toList();

    final currentUserId = snapshot['currentUserId'] as String?;
    final remoteCurrent = remoteProfiles.where((p) => p.id == currentUserId);

    if (remoteProfiles.isEmpty || remoteCurrent.isEmpty) return;

    profiles
      ..clear()
      ..addAll(remoteProfiles);
    videos
      ..clear()
      ..addAll(remoteVideos);
    feedback
      ..clear()
      ..addAll(remoteFeedback);
    watchHistory
      ..clear()
      ..addAll(remoteWatchHistory);
    transactions
      ..clear()
      ..addAll(remoteTransactions);
    hubRequests
      ..clear()
      ..addAll(remoteHubRequests);
    hubApplications
      ..clear()
      ..addAll(remoteHubApplications);
    hubSubmissions
      ..clear()
      ..addAll(remoteHubSubmissions);
    hubReviews
      ..clear()
      ..addAll(remoteHubReviews);
    hubDisputes
      ..clear()
      ..addAll(remoteHubDisputes);
    hubApplicationMessages
      ..clear()
      ..addAll(remoteHubApplicationMessages);
    notifications
      ..clear()
      ..addAll(remoteNotifications);
    currentUser = remoteCurrent.first;
  }

  List<CreatorVideo> feedVideos() {
    final random = Random(7);
    final shuffled =
        videos
            .where(
              (video) =>
                  video.ownerId != currentUser.id &&
                  video.status == VideoStatus.active &&
                  video.campaignStatus == CampaignStatus.active &&
                  video.remainingBudgetCredits >=
                      engagementCreditCost(video.engagementMode),
            )
            .toList()
          ..shuffle(random);
    shuffled.sort((a, b) => scoreFor(b).compareTo(scoreFor(a)));
    return shuffled;
  }

  double scoreFor(CreatorVideo video) {
    final owner = profileFor(video.ownerId);
    final remainingBudget = max(
      video.remainingBudgetCredits,
      video.boostCredits,
    );
    final modeWeight = switch (video.engagementMode) {
      EngagementMode.deep => 4,
      EngagementMode.standard => 3,
      EngagementMode.quick => 2,
    };
    var score = randomBase(video.id).toDouble();
    if (video.niche == currentUser.niche) score += 15;
    if (video.language == currentUser.language) score += 10;
    score += owner.trustScore / 10;
    score += log(remainingBudget + 1) * modeWeight;
    score += video.completionRate * 10;
    score += video.avgSessionQualityScore / 10;
    if (owner.suspicious) score -= 12;
    if (video.campaignStatus != CampaignStatus.active) score -= 1000;
    return score;
  }

  double randomBase(String id) =>
      id.codeUnits.fold<int>(0, (a, b) => a + b) % 11;

  Profile profileFor(String id) {
    return profiles.firstWhere(
      (p) => p.id == id,
      orElse: () => Profile(
        id: id,
        name: 'Unknown Creator',
        niche: 'Creator',
        language: 'English',
        channelLink: '',
        credits: 0,
        trustScore: 80,
        creatorLevel: 1,
        dailyStreak: 0,
        isPremium: false,
      ),
    );
  }

  bool hasRewardedWatch(String videoId) {
    return watchHistory.any(
      (w) => w.videoId == videoId && w.viewerId == currentUser.id,
    );
  }

  bool canRewardWatch(String videoId) {
    return !hasRewardedWatch(videoId) && dailyWatchRewards < 20;
  }

  Future<void> rewardWatch(
    CreatorVideo video,
    int watchedSeconds,
    int requiredSeconds, {
    String validationMethod = "active_engagement",
  }) async {
    if (!canRewardWatch(video.id)) return;
    if (backendConnected) {
      if (!pendingWatchRewards.add(video.id)) return;
      try {
        final snapshot = await backend.mutation('app:recordInAppEngagement', {
          'authSubject': authSubject,
          'videoId': video.id,
          'watchedSeconds': watchedSeconds,
          'requiredSeconds': requiredSeconds,
          'pageVisible': true,
          'cardFocused': true,
          'activeWatchSeconds': watchedSeconds,
          'requiredWatchSeconds': requiredSeconds,
          'completedAt': DateTime.now().toIso8601String(),
          'validationMethod': validationMethod,
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      } finally {
        pendingWatchRewards.remove(video.id);
      }
      return;
    }

    setState(() {
      final creditCost = engagementCreditCost(video.engagementMode);
      final viewerReward = engagementCreditReward(video.engagementMode);
      dailyWatchRewards += 1;
      currentUser.credits += viewerReward;
      video.inAppEngagements += 1;
      video.deliveredEngagements += 1;
      video.remainingBudgetCredits = max(
        0,
        video.remainingBudgetCredits - creditCost,
      );
      video.completionRate = video.targetEngagements > 0
          ? min(1, video.deliveredEngagements / video.targetEngagements)
          : 1;
      if (video.remainingBudgetCredits < creditCost ||
          video.deliveredEngagements >= video.targetEngagements) {
        video.campaignStatus = CampaignStatus.completed;
      }
      watchHistory.add(
        WatchRecord(
          id: 'w${watchHistory.length + 1}',
          videoId: video.id,
          viewerId: currentUser.id,
          watchedSeconds: watchedSeconds,
          rewarded: true,
          activeWatchSeconds: watchedSeconds,
          requiredWatchSeconds: requiredSeconds,
          completedAt: DateTime.now().toIso8601String(),
          validationMethod: validationMethod,
        ),
      );
      transactions.add(
        CreditTransaction(
          'c${transactions.length + 1}',
          currentUser.id,
          viewerReward,
          'earned',
          '${video.engagementMode.title} in-app engagement',
        ),
      );
    });
  }

  Future<SubmitResult> submitVideo({
    required String url,
    required String niche,
    required String language,
    required String feedbackGoal,
    required EngagementMode engagementMode,
    required int targetEngagements,
  }) async {
    final videoId = extractYouTubeVideoId(url);
    if (videoId == null) {
      return SubmitResult(false, 'Enter a valid YouTube link.');
    }
    final duplicate = videos.any((v) => v.videoId == videoId);
    if (duplicate) {
      return SubmitResult(
        false,
        'This video has already been submitted by a creator.',
      );
    }
    if (dailySubmissions >= 3) {
      return SubmitResult(false, 'Daily submit limit reached.');
    }
    final campaignCost =
        targetEngagements * engagementCreditCost(engagementMode);
    if (currentUser.credits < campaignCost) {
      return SubmitResult(
        false,
        'Not enough exposure credits. Need $campaignCost.',
      );
    }

    if (backendConnected) {
      try {
        final snapshot = await backend.action('app:submitVideoFromUrl', {
          'authSubject': authSubject,
          'videoUrl': url,
          'niche': niche,
          'language': language,
          'feedbackGoal': feedbackGoal,
          'requiredFeedback': true,
          'engagementMode': engagementMode.label,
          'targetEngagements': targetEngagements,
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
        return SubmitResult(true, 'Submitted to Convex.');
      } catch (error) {
        return SubmitResult(false, error.toString());
      }
    }

    setState(() {
      dailySubmissions += 1;
      currentUser.credits -= campaignCost;
      videos.add(
        CreatorVideo(
          id: 'v${videos.length + 1}',
          ownerId: currentUser.id,
          videoUrl: url,
          videoId: videoId,
          title: 'YouTube video $videoId',
          niche: niche,
          language: language,
          description: feedbackGoal,
          feedbackGoal: feedbackGoal,
          status: VideoStatus.active,
          requiredFeedback: true,
          declaredDurationSeconds: 90,
          engagementMode: engagementMode,
          baseRequiredSeconds: baseRequiredWatchSeconds(90),
          requiredWatchSecondsValue: engagementRequiredWatchSeconds(
            90,
            engagementMode,
          ),
          targetEngagements: targetEngagements,
          deliveredEngagements: 0,
          campaignBudgetCredits:
              targetEngagements * engagementCreditCost(engagementMode),
          remainingBudgetCredits:
              targetEngagements * engagementCreditCost(engagementMode),
          campaignStatus: CampaignStatus.active,
        ),
      );
      transactions.add(
        CreditTransaction(
          'c${transactions.length + 1}',
          currentUser.id,
          -campaignCost,
          'spent',
          '${engagementMode.title} campaign budget',
        ),
      );
    });
    return SubmitResult(true, 'Submitted for creator discovery.');
  }

  Future<void> addFeedback({
    required CreatorVideo video,
    required int hookRating,
    required int titleRating,
    required bool wouldContinue,
    required String text,
  }) async {
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:createFeedback', {
          'authSubject': authSubject,
          'videoId': video.id,
          'hookRating': hookRating,
          'titleRating': titleRating,
          'wouldContinue': wouldContinue,
          'text': text,
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    final meaningful = text.trim().split(RegExp(r'\s+')).length >= 6;
    setState(() {
      feedback.add(
        CreatorFeedback(
          id: 'f${feedback.length + 1}',
          videoId: video.id,
          authorId: currentUser.id,
          hookRating: hookRating,
          titleRating: titleRating,
          wouldContinue: wouldContinue,
          text: text.trim(),
          meaningful: meaningful,
        ),
      );
      if (meaningful) {
        currentUser.credits += 2;
        transactions.add(
          CreditTransaction(
            'c${transactions.length + 1}',
            currentUser.id,
            2,
            'earned',
            'Meaningful feedback reward',
          ),
        );
      }
    });
  }

  Future<void> reportVideo(CreatorVideo video) async {
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:reportVideo', {
          'authSubject': authSubject,
          'videoId': video.id,
          'reason': 'Reported from feedback sheet',
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    setState(() {
      video.reports += 1;
      if (video.reports >= 3) video.status = VideoStatus.paused;
    });
  }

  Future<void> boost(CreatorVideo video) async {
    if (currentUser.credits <= 0) return;
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:boostVideo', {
          'authSubject': authSubject,
          'videoId': video.id,
          'credits': 1,
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    setState(() {
      currentUser.credits -= 1;
      video.boostCredits += 1;
      video.campaignBudgetCredits += 1;
      video.remainingBudgetCredits += 1;
      video.campaignStatus = CampaignStatus.active;
      transactions.add(
        CreditTransaction(
          'c${transactions.length + 1}',
          currentUser.id,
          -1,
          'spent',
          'Boost inside CreatorLoop',
        ),
      );
    });
  }

  Future<void> moderate(CreatorVideo video, VideoStatus status) async {
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:moderateVideo', {
          'authSubject': authSubject,
          'videoId': video.id,
          'status': status.label,
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    setState(() => video.status = status);
  }

  Future<SubmitResult> createHubRequest({
    required HubRequestType type,
    String? linkedVideoId,
    required String title,
    required String description,
    required String niche,
    required String language,
    required HubBudgetType budgetType,
    required int budgetAmount,
    required DateTime deadline,
    required String requirements,
  }) async {
    if (title.trim().isEmpty || description.trim().isEmpty) {
      return SubmitResult(false, 'Add a title and description.');
    }
    if (budgetAmount <= 0) {
      return SubmitResult(false, 'Budget must be greater than 0.');
    }
    if (budgetType == HubBudgetType.credits && currentUser.credits < budgetAmount) {
      return SubmitResult(false, 'Not enough credits for escrow.');
    }
    if (budgetAmount >= 50 && currentUser.trustScore < 70) {
      return SubmitResult(false, 'High-budget jobs require trust score 70+.');
    }

    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:createHubRequest', {
          'authSubject': authSubject,
          'requestType': type.label,
          'linkedVideoId': linkedVideoId,
          'title': title.trim(),
          'description': description.trim(),
          'niche': niche,
          'language': language,
          'budgetType': budgetType.label,
          'budgetAmount': budgetAmount,
          'deadline': deadline.toIso8601String(),
          'requirements': requirements.trim(),
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
        return SubmitResult(true, 'Creator Hub request published.');
      } catch (error) {
        return SubmitResult(false, error.toString());
      }
    }

    final today = DateTime.now();
    final createdToday = hubRequests.where((request) {
      return request.creatorId == currentUser.id &&
          request.createdAt.year == today.year &&
          request.createdAt.month == today.month &&
          request.createdAt.day == today.day;
    }).length;
    if (createdToday >= 3) {
      return SubmitResult(false, 'Daily Creator Hub request limit reached.');
    }

    setState(() {
      if (budgetType == HubBudgetType.credits) {
        currentUser.credits -= budgetAmount;
      }
      final request = HubRequest(
        id: 'hr${hubRequests.length + 1}',
        creatorId: currentUser.id,
        type: type,
        linkedVideoId: linkedVideoId,
        title: title.trim(),
        description: description.trim(),
        niche: niche,
        language: language,
        budgetType: budgetType,
        budgetAmount: budgetAmount,
        deadline: deadline,
        requirements: requirements.trim(),
        status: HubRequestStatus.open,
        escrowCredits: budgetType == HubBudgetType.credits ? budgetAmount : 0,
        createdAt: DateTime.now(),
      );
      hubRequests.insert(0, request);
      if (budgetType == HubBudgetType.credits) {
        transactions.add(
          CreditTransaction(
            'c${transactions.length + 1}',
            currentUser.id,
            -budgetAmount,
            'spent',
            'Creator Hub escrow locked',
          ),
        );
      }
    });
    return SubmitResult(true, 'Creator Hub request published.');
  }

  Future<SubmitResult> applyToHubRequest(
    HubRequest request, {
    required String message,
    required String portfolioLinks,
    required String expectedDelivery,
    int? proposedBudget,
  }) async {
    if (request.creatorId == currentUser.id) {
      return SubmitResult(false, 'You cannot apply to your own request.');
    }
    if (hubApplications.any((app) => app.requestId == request.id && app.applicantId == currentUser.id)) {
      return SubmitResult(false, 'You already applied to this request.');
    }

    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:applyToHubRequest', {
          'authSubject': authSubject,
          'requestId': request.id,
          'message': message.trim(),
          'portfolioLinks': portfolioLinks.trim(),
          'expectedDelivery': expectedDelivery.trim(),
          'proposedBudget': proposedBudget,
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
        return SubmitResult(true, 'Application sent.');
      } catch (error) {
        return SubmitResult(false, error.toString());
      }
    }

    setState(() {
      hubApplications.add(
        HubApplication(
          id: 'ha${hubApplications.length + 1}',
          requestId: request.id,
          applicantId: currentUser.id,
          message: message.trim(),
          portfolioLinks: portfolioLinks.trim(),
          expectedDelivery: expectedDelivery.trim(),
          proposedBudget: proposedBudget,
          status: HubApplicationStatus.pending,
          createdAt: DateTime.now(),
        ),
      );
      notifications.add(
        CreatorNotification(
          id: 'n${notifications.length + 1}',
          userId: request.creatorId,
          type: 'new_application',
          title: 'New application received',
          body: '${currentUser.name} applied to ${request.title}.',
          createdAt: DateTime.now(),
        ),
      );
    });
    return SubmitResult(true, 'Application sent.');
  }

  Future<void> acceptHubApplication(HubRequest request, HubApplication application) async {
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:acceptHubApplication', {
          'authSubject': authSubject,
          'requestId': request.id,
          'applicationId': application.id,
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    setState(() {
      request.status = HubRequestStatus.inProgress;
      request.acceptedApplicationId = application.id;
      request.helperId = application.applicantId;
      application.status = HubApplicationStatus.accepted;
      for (final app in hubApplications.where((app) => app.requestId == request.id && app.id != application.id)) {
        app.status = HubApplicationStatus.rejected;
      }
      notifications.add(
        CreatorNotification(
          id: 'n${notifications.length + 1}',
          userId: application.applicantId,
          type: 'application_accepted',
          title: 'Application accepted',
          body: 'Your application for ${request.title} was accepted.',
          createdAt: DateTime.now(),
        ),
      );
    });
  }

  Future<void> rejectHubApplication(HubRequest request, HubApplication application) async {
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:rejectHubApplication', {
          'authSubject': authSubject,
          'applicationId': application.id,
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    setState(() {
      application.status = HubApplicationStatus.rejected;
      notifications.add(
        CreatorNotification(
          id: 'n${notifications.length + 1}',
          userId: application.applicantId,
          type: 'application_rejected',
          title: 'Application rejected',
          body: 'Your application for ${request.title} was rejected.',
          createdAt: DateTime.now(),
        ),
      );
    });
  }

  Future<void> sendApplicationMessage(HubApplication application, String text) async {
    if (text.trim().isEmpty) return;
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:sendApplicationMessage', {
          'authSubject': authSubject,
          'applicationId': application.id,
          'text': text.trim(),
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    setState(() {
      final msg = HubApplicationMessage(
        id: 'msg${hubApplicationMessages.length + 1}',
        applicationId: application.id,
        senderId: currentUser.id,
        text: text.trim(),
        createdAt: DateTime.now(),
      );
      hubApplicationMessages.add(msg);
      
      final request = hubRequests.firstWhere((r) => r.id == application.requestId);
      final recipientId = currentUser.id == request.creatorId ? application.applicantId : request.creatorId;
      notifications.add(
        CreatorNotification(
          id: 'n${notifications.length + 1}',
          userId: recipientId,
          type: 'new_application_message',
          title: 'New application message',
          body: '${currentUser.name} sent a message.',
          createdAt: DateTime.now(),
        ),
      );
    });
  }

  Future<void> submitHubWork(HubRequest request, String content, String notes) async {
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:submitHubWork', {
          'authSubject': authSubject,
          'requestId': request.id,
          'content': content.trim(),
          'notes': notes.trim(),
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    setState(() {
      request.status = HubRequestStatus.submitted;
      hubSubmissions.add(
        HubSubmission(
          id: 'hs${hubSubmissions.length + 1}',
          requestId: request.id,
          helperId: currentUser.id,
          content: content.trim(),
          notes: notes.trim(),
          status: HubSubmissionStatus.submitted,
          createdAt: DateTime.now(),
        ),
      );
      notifications.add(
        CreatorNotification(
          id: 'n${notifications.length + 1}',
          userId: request.creatorId,
          type: 'work_submitted',
          title: 'Work submitted',
          body: '${profileFor(currentUser.id).name} submitted work for ${request.title}.',
          createdAt: DateTime.now(),
        ),
      );
    });
  }

  Future<void> requestHubRevision(HubRequest request, String feedback) async {
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:requestHubRevision', {
          'authSubject': authSubject,
          'requestId': request.id,
          'feedback': feedback.trim(),
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    setState(() {
      request.status = HubRequestStatus.inProgress;
      final sub = hubSubmissions.where((s) => s.requestId == request.id).lastOrNull;
      if (sub != null) {
        sub.status = HubSubmissionStatus.revisionRequested;
      }
      if (request.helperId != null) {
        notifications.add(
          CreatorNotification(
            id: 'n${notifications.length + 1}',
            userId: request.helperId!,
            type: 'revision_requested',
            title: 'Revision requested',
            body: 'Revision requested on ${request.title}.',
            createdAt: DateTime.now(),
          ),
        );
      }
    });
  }

  Future<void> rejectHubSubmission(HubRequest request, String reason) async {
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:rejectHubSubmission', {
          'authSubject': authSubject,
          'requestId': request.id,
          'reason': reason.trim(),
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    setState(() {
      final helperId = request.helperId;
      request.status = HubRequestStatus.open;
      request.helperId = null;
      request.acceptedApplicationId = null;
      
      if (helperId != null) {
        notifications.add(
          CreatorNotification(
            id: 'n${notifications.length + 1}',
            userId: helperId,
            type: 'work_rejected',
            title: 'Submission rejected',
            body: 'Your submission for ${request.title} was rejected.',
            createdAt: DateTime.now(),
          ),
        );
      }
    });
  }

  Future<void> completeHubRequest(
    HubRequest request, {
    required int quality,
    required int communication,
    required int delivery,
    required String review,
  }) async {
    if (request.helperId == null) return;
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:completeHubRequest', {
          'authSubject': authSubject,
          'requestId': request.id,
          'qualityRating': quality,
          'communicationRating': communication,
          'deliveryRating': delivery,
          'review': review.trim(),
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    setState(() {
      request.status = HubRequestStatus.completed;
      final helper = profileFor(request.helperId!);
      if (request.budgetType == HubBudgetType.credits && request.escrowCredits > 0) {
        helper.credits += request.escrowCredits;
        transactions.add(
          CreditTransaction(
            'c${transactions.length + 1}',
            helper.id,
            request.escrowCredits,
            'earned',
            'Creator Hub job completed',
          ),
        );
        request.escrowCredits = 0;
      }
      hubReviews.add(
        HubReview(
          id: 'hrev${hubReviews.length + 1}',
          requestId: request.id,
          reviewerId: currentUser.id,
          helperId: helper.id,
          qualityRating: quality,
          communicationRating: communication,
          deliveryRating: delivery,
          review: review.trim(),
          createdAt: DateTime.now(),
        ),
      );
      notifications.add(
        CreatorNotification(
          id: 'n${notifications.length + 1}',
          userId: helper.id,
          type: 'request_completed',
          title: 'Request completed',
          body: 'Credits released for ${request.title}.',
          createdAt: DateTime.now(),
        ),
      );
      
      helper.jobsCompleted += 1;
      final reviews = hubReviews.where((r) => r.helperId == helper.id).toList();
      final sum = reviews.fold<double>(0.0, (acc, r) => acc + r.averageRating);
      helper.averageRating = reviews.isEmpty ? 5.0 : sum / reviews.length;
    });
  }

  Future<void> openHubDispute(HubRequest request, String reason) async {
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:openHubDispute', {
          'authSubject': authSubject,
          'requestId': request.id,
          'reason': reason.trim(),
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    setState(() {
      request.status = HubRequestStatus.disputed;
      hubDisputes.add(
        HubDispute(
          id: 'hd${hubDisputes.length + 1}',
          requestId: request.id,
          openedById: currentUser.id,
          reason: reason.trim(),
          status: 'open',
          createdAt: DateTime.now(),
        ),
      );
    });
  }

  Future<void> resolveHubDispute(HubDispute dispute, String resolution, String note) async {
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:resolveHubDispute', {
          'authSubject': authSubject,
          'disputeId': dispute.id,
          'resolution': resolution,
          'note': note.trim(),
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    setState(() {
      final request = hubRequests.firstWhere((r) => r.id == dispute.requestId);
      final creator = profileFor(request.creatorId);
      final helper = request.helperId != null ? profileFor(request.helperId!) : null;
      
      if (resolution == 'helper') {
        if (request.budgetType == HubBudgetType.credits && request.escrowCredits > 0 && helper != null) {
          helper.credits += request.escrowCredits;
          request.escrowCredits = 0;
        }
        request.status = HubRequestStatus.completed;
      } else {
        if (request.budgetType == HubBudgetType.credits && request.escrowCredits > 0) {
          creator.credits += request.escrowCredits;
          request.escrowCredits = 0;
        }
        request.status = HubRequestStatus.cancelled;
      }
      hubDisputes.removeWhere((d) => d.id == dispute.id);
    });
  }

  Future<void> moderateHubRequest(HubRequest request, String action) async {
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:moderateHubRequest', {
          'authSubject': authSubject,
          'requestId': request.id,
          'action': action,
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    setState(() {
      if (action == 'block') {
        final creator = profileFor(request.creatorId);
        if (request.budgetType == HubBudgetType.credits && request.escrowCredits > 0) {
          creator.credits += request.escrowCredits;
          request.escrowCredits = 0;
        }
        request.status = HubRequestStatus.cancelled;
      }
    });
  }

  Future<void> reportHubRequest(HubRequest request, String reason) async {
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:reportHubRequest', {
          'authSubject': authSubject,
          'requestId': request.id,
          'reason': reason.trim(),
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    setState(() {
      request.status = HubRequestStatus.cancelled;
    });
  }

  Future<void> reportProfile(Profile profile, String reason) async {
    if (backendConnected) {
      try {
        final snapshot = await backend.mutation('app:reportProfile', {
          'authSubject': authSubject,
          'userId': profile.id,
          'reason': reason.trim(),
        });
        if (mounted) {
          setState(() => applyRemoteSnapshot(snapshot));
        }
      } catch (error) {
        if (mounted) setState(() => backendError = error.toString());
      }
      return;
    }

    setState(() {
      profile.suspicious = true;
    });
  }

  Future<void> clearNotifications() async {
    setState(() {
      notifications.clear();
    });
  }
}

class _CreatorLoopInherited extends InheritedWidget {
  const _CreatorLoopInherited({required this.state, required super.child});

  final CreatorLoopState state;

  @override
  bool updateShouldNotify(covariant _CreatorLoopInherited oldWidget) => true;
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final state = CreatorLoopScope.of(context);
    final result = await state.login(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.ok) {
      Navigator.pushReplacementNamed(context, '/feed');
    } else {
      setState(() => _errorMessage = result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _BrandHeader(),
                    const SizedBox(height: 32),
                    Card(
                      elevation: 4,
                      shadowColor: Colors.black45,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: Color(0xff3a3a50)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Welcome back',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Discover creators, get feedback, and earn exposure credits for visibility inside CreatorLoop.',
                              style: TextStyle(color: _muted, height: 1.4),
                            ),
                            const SizedBox(height: 24),
                            if (_errorMessage != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0x20ef5350),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xffef5350),
                                  ),
                                ),
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(
                                    color: Color(0xffef5350),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                            TextFormField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(
                                  Icons.email_outlined,
                                  color: _muted,
                                ),
                              ),
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your email';
                                }
                                if (!RegExp(
                                  r'^[^@]+@[^@]+\.[^@]+$',
                                ).hasMatch(value.trim())) {
                                  return 'Please enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'Password',
                                prefixIcon: Icon(
                                  Icons.lock_outlined,
                                  color: _muted,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your password';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 28),
                            FilledButton(
                              onPressed: _isLoading ? null : _submit,
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        valueColor: AlwaysStoppedAnimation(
                                          Colors.white,
                                        ),
                                      ),
                                    )
                                  : const Text(
                                      'Log in',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: _isLoading
                                  ? null
                                  : () => Navigator.pushReplacementNamed(
                                      context,
                                      '/onboarding',
                                    ),
                              child: const Text(
                                'Create creator profile',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nicheController = TextEditingController();
  final _languageController = TextEditingController();
  final _youtubeController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nicheController.dispose();
    _languageController.dispose();
    _youtubeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final state = CreatorLoopScope.of(context);
    final result = await state.register(
      email: _emailController.text,
      password: _passwordController.text,
      name: _nameController.text,
      niche: _nicheController.text,
      language: _languageController.text,
      youtubeChannelLink: _youtubeController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result.ok) {
      Navigator.pushReplacementNamed(context, '/feed');
    } else {
      setState(() => _errorMessage = result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Creator Profile Setup'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _BrandHeader(),
                    const SizedBox(height: 24),
                    Card(
                      elevation: 4,
                      shadowColor: Colors.black45,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: Color(0xff3a3a50)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Join the exposure ecosystem',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Register to discover peer shorts, submit videos for exposure, get feedback, and build your level.',
                              style: TextStyle(color: _muted, height: 1.4),
                            ),
                            const SizedBox(height: 24),
                            if (_errorMessage != null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0x20ef5350),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: const Color(0xffef5350),
                                  ),
                                ),
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(
                                    color: Color(0xffef5350),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                            TextFormField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                labelText: 'Name',
                                prefixIcon: Icon(
                                  Icons.person_outline,
                                  color: _muted,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(
                                  Icons.email_outlined,
                                  color: _muted,
                                ),
                              ),
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your email';
                                }
                                if (!RegExp(
                                  r'^[^@]+@[^@]+\.[^@]+$',
                                ).hasMatch(value.trim())) {
                                  return 'Please enter a valid email';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: 'Password',
                                prefixIcon: Icon(
                                  Icons.lock_outlined,
                                  color: _muted,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your password';
                                }
                                if (value.length < 3) {
                                  return 'Password must be at least 3 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _nicheController,
                              decoration: const InputDecoration(
                                labelText:
                                    'Creator Niche (e.g. Gaming, Tech, Food)',
                                prefixIcon: Icon(
                                  Icons.category_outlined,
                                  color: _muted,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your niche';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _languageController,
                              decoration: const InputDecoration(
                                labelText:
                                    'Language (e.g. English, Spanish, Tamil)',
                                prefixIcon: Icon(
                                  Icons.language_outlined,
                                  color: _muted,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your language';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _youtubeController,
                              decoration: const InputDecoration(
                                labelText: 'YouTube Channel Link',
                                prefixIcon: Icon(
                                  Icons.link_outlined,
                                  color: _muted,
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter your YouTube channel link';
                                }
                                if (!value.trim().contains('youtube.com') &&
                                    !value.trim().contains('youtu.be')) {
                                  return 'Please enter a valid YouTube channel link';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 24),
                            _MetricStrip(
                              metrics: [
                                _Metric('Credits', '10 (Bonus!)'),
                                _Metric('Trust', '80'),
                              ],
                            ),
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: _isLoading ? null : _submit,
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        valueColor: AlwaysStoppedAnimation(
                                          Colors.white,
                                        ),
                                      ),
                                    )
                                  : const Text(
                                      'Start discovering',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CreatorShell extends StatefulWidget {
  const CreatorShell({super.key, required this.initialTab});

  final int initialTab;

  @override
  State<CreatorShell> createState() => _CreatorShellState();
}

class _CreatorShellState extends State<CreatorShell> {
  late int index = widget.initialTab;

  final pages = const [
    FeedPage(),
    SubmitPage(),
    DashboardPage(),
    CreatorHubPage(),
    ProfilePage(),
  ];

  void _showNotificationTray(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final state = CreatorLoopScope.of(context);
            final list = state.notifications.reversed.toList();
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.75,
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.notifications_active, color: _orange),
                          const SizedBox(width: 8),
                          Text(
                            'Notifications',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                      if (list.isNotEmpty)
                        TextButton.icon(
                          onPressed: () async {
                            await state.clearNotifications();
                            setSheetState(() {});
                          },
                          icon: const Icon(Icons.clear_all, size: 18, color: Colors.redAccent),
                          label: const Text('Clear All', style: TextStyle(color: Colors.redAccent)),
                        ),
                    ],
                  ),
                  const Divider(height: 20),
                  if (list.isEmpty)
                    const Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.notifications_none, size: 48, color: _muted),
                            SizedBox(height: 12),
                            Text('You\'re all caught up!', style: TextStyle(color: _muted)),
                          ],
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.separated(
                        itemCount: list.length,
                        separatorBuilder: (context, index) => const Divider(height: 12, color: Color(0xff222230)),
                        itemBuilder: (context, index) {
                          final item = list[index];
                          IconData iconData = Icons.info_outline;
                          Color iconColor = _muted;

                          if (item.type.contains('apply') || item.type.contains('application')) {
                            iconData = Icons.handshake;
                            iconColor = _orange;
                          } else if (item.type.contains('message')) {
                            iconData = Icons.chat_bubble_outline;
                            iconColor = _purple;
                          } else if (item.type.contains('submit') || item.type.contains('work')) {
                            iconData = Icons.upload_file;
                            iconColor = Colors.blueAccent;
                          } else if (item.type.contains('complete')) {
                            iconData = Icons.check_circle_outline;
                            iconColor = Colors.green;
                          } else if (item.type.contains('dispute')) {
                            iconData = Icons.gavel;
                            iconColor = Colors.redAccent;
                          }

                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: iconColor.withOpacity(0.1),
                              child: Icon(iconData, color: iconColor),
                            ),
                            title: Text(
                              item.title,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(item.body, style: const TextStyle(fontSize: 13, color: _muted)),
                                const SizedBox(height: 4),
                                Text(
                                  formatShortDate(item.createdAt),
                                  style: const TextStyle(fontSize: 11, color: _muted),
                                ),
                              ],
                            ),
                            contentPadding: EdgeInsets.zero,
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = CreatorLoopScope.of(context);

    // Enforce email-only login. Redirect to /login if not authenticated via email.
    if (state.authSubject.isEmpty || !state.authSubject.startsWith('email|')) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final notificationCount = state.notifications.length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: _surface,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: const LinearGradient(colors: [_orange, _purple]),
              ),
              child: const Icon(Icons.loop, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Text(
              'CreatorLoop',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
            ),
          ],
        ),
        actions: [
          if (state.currentUser.isAdmin)
            IconButton(
              tooltip: 'Admin Panel',
              icon: const Icon(Icons.gavel_outlined, color: _muted),
              onPressed: () => Navigator.pushNamed(context, '/admin'),
            ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: 'Notifications',
                icon: const Icon(Icons.notifications_outlined, color: _muted),
                onPressed: () => _showNotificationTray(context),
              ),
              if (notificationCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '$notificationCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(
            color: const Color(0xff1d1d2b),
            height: 1.0,
          ),
        ),
      ),
      body: SafeArea(child: _PageWidth(child: pages[index])),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.smart_display), label: 'Feed'),
          NavigationDestination(icon: Icon(Icons.add_box), label: 'Submit'),
          NavigationDestination(icon: Icon(Icons.insights), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.handshake), label: 'Hub'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  State<FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  String? currentVideoId;

  void _advance(List<CreatorVideo> feed) {
    if (feed.isEmpty) {
      setState(() {
        currentVideoId = null;
      });
      return;
    }
    final currentIndex = feed.indexWhere((v) => v.id == currentVideoId);
    if (currentIndex == -1) {
      setState(() {
        currentVideoId = feed.first.id;
      });
    } else {
      final nextIndex = (currentIndex + 1) % feed.length;
      setState(() {
        currentVideoId = feed[nextIndex].id;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = CreatorLoopScope.of(context);
    final feed = state.feedVideos();

    CreatorVideo? video;
    if (feed.isNotEmpty) {
      final existingIndex = feed.indexWhere((v) => v.id == currentVideoId);
      if (existingIndex != -1) {
        video = feed[existingIndex];
      } else {
        // Fallback: If not in feed, check if the video still exists globally to prevent sudden disappearances
        final globalIndex = state.videos.indexWhere(
          (v) => v.id == currentVideoId,
        );
        if (globalIndex != -1 &&
            state.videos[globalIndex].status == VideoStatus.active) {
          video = state.videos[globalIndex];
        } else {
          video = feed.first;
          currentVideoId = video.id;
        }
      }
    } else {
      if (currentVideoId != null) {
        final globalIndex = state.videos.indexWhere(
          (v) => v.id == currentVideoId,
        );
        if (globalIndex != -1 &&
            state.videos[globalIndex].status == VideoStatus.active) {
          video = state.videos[globalIndex];
        }
      }
      if (video == null) {
        currentVideoId = null;
      }
    }

    return SafeArea(
      child: Center(
        child: SizedBox(
          width: 480,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            children: [
              const _BackendStatus(),
              const SizedBox(height: 24),
              if (video == null)
                const _EmptyState(text: 'No active creator videos are available yet.')
              else
                VideoFeedCard(
                  key: ValueKey(video.id),
                  video: video,
                  onSkip: () => _advance(feed),
                  onWatched: () => _advance(feed),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  const GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.015)
      ..strokeWidth = 1.0;

    const double step = 30.0;

    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class WavyMaskClipper extends CustomClipper<Path> {
  const WavyMaskClipper();

  @override
  Path getClip(Size size) {
    final double w = size.width;
    final double h = size.height;

    double nx(double x) => (x + 100.0) / 200.0 * w;
    double ny(double y) => (y + 100.0) / 200.0 * h;

    final path = Path();
    path.moveTo(nx(44.7), ny(-76.4));
    path.cubicTo(nx(58.8), ny(-69.2), nx(71.8), ny(-59.1), nx(81.3), ny(-46.3));
    path.cubicTo(nx(90.8), ny(-33.5), nx(96.8), ny(-18.0), nx(95.5), ny(-2.9));
    path.cubicTo(nx(94.2), ny(12.2), nx(85.6), ny(26.9), nx(75.1), ny(39.3));
    path.cubicTo(nx(64.6), ny(51.7), nx(52.2), ny(61.8), nx(38.6), ny(70.5));
    path.cubicTo(nx(25.0), ny(79.2), nx(10.2), ny(86.5), nx(-4.4), ny(85.9));
    path.cubicTo(nx(-19.1), ny(85.3), nx(-33.5), ny(76.8), nx(-46.5), ny(67.3));
    path.cubicTo(nx(-59.5), ny(57.8), nx(-71.1), ny(47.3), nx(-79.1), ny(34.0));
    path.cubicTo(nx(-87.1), ny(20.7), nx(-91.5), ny(4.6), nx(-88.4), ny(-10.1));
    path.cubicTo(nx(-85.3), ny(-24.8), nx(-74.7), ny(-38.1), nx(-62.7), ny(-48.9));
    path.cubicTo(nx(-50.7), ny(-59.7), nx(-37.3), ny(-68.0), nx(-23.5), ny(-73.4));
    path.cubicTo(nx(-9.7), ny(-78.8), nx(4.5), ny(-81.3), nx(18.8), ny(-80.7));
    path.cubicTo(nx(33.1), ny(-80.1), nx(47.4), ny(-76.4), nx(59.3), ny(-69.2));
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class WavyBackgroundPainter extends CustomPainter {
  const WavyBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    double nx(double x) => (x + 100.0) / 200.0 * w;
    double ny(double y) => (y + 100.0) / 200.0 * h;

    final path = Path();
    path.moveTo(nx(42.7), ny(-73.4));
    path.cubicTo(nx(55.9), ny(-65.8), nx(67.6), ny(-54.6), nx(76.5), ny(-41.2));
    path.cubicTo(nx(85.4), ny(-27.8), nx(91.5), ny(-12.2), nx(90.2), ny(3.0));
    path.cubicTo(nx(88.9), ny(18.2), nx(80.2), ny(33.0), nx(70.1), ny(45.8));
    path.cubicTo(nx(60.0), ny(58.6), nx(48.5), ny(69.4), nx(34.8), ny(76.6));
    path.cubicTo(nx(21.1), ny(83.8), nx(5.2), ny(87.4), nx(-9.4), ny(85.6));
    path.cubicTo(nx(-24.0), ny(83.8), nx(-37.3), ny(76.6), nx(-49.2), ny(67.3));
    path.cubicTo(nx(-61.1), ny(58.0), nx(-71.6), ny(46.6), nx(-78.9), ny(33.1));
    path.cubicTo(nx(-86.2), ny(19.6), nx(-90.3), ny(4.0), nx(-88.4), ny(-10.8));
    path.cubicTo(nx(-86.5), ny(-25.6), nx(-78.6), ny(-39.6), nx(-67.6), ny(-50.3));
    path.cubicTo(nx(-56.6), ny(-61.0), nx(-42.5), ny(-68.4), nx(-28.6), ny(-73.9));
    path.cubicTo(nx(-14.7), ny(-79.4), nx(0.0), ny(-83.1), nx(14.7), ny(-80.4));
    path.close();

    final paint = Paint()
      ..color = Colors.black.withOpacity(0.05)
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class VideoFeedCard extends StatefulWidget {
  const VideoFeedCard({
    super.key,
    required this.video,
    required this.onSkip,
    required this.onWatched,
  });

  final CreatorVideo video;
  final VoidCallback onSkip;
  final VoidCallback onWatched;

  @override
  State<VideoFeedCard> createState() => _VideoFeedCardState();
}

class _VideoFeedCardState extends State<VideoFeedCard>
    with WidgetsBindingObserver {
  final GlobalKey cardKey = GlobalKey();
  Timer? timer;
  int activeWatchSeconds = 0;
  bool pageVisible = true;
  bool cardFocused = true;
  bool isVideoPlaying = false;
  bool manualTracking = false;
  bool isTabHidden = false;

  late final int? attentionCheckSecond;
  bool attentionCheckActive = false;
  bool attentionCheckPassed = false;

  int get requiredSeconds {
    return widget.video.requiredWatchSecondsValue;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    final duration = widget.video.declaredDurationSeconds;
    // Schedule attention check for videos >= 60s
    if (duration >= 60 && requiredSeconds > 4) {
      attentionCheckSecond = Random().nextInt(requiredSeconds - 4) + 3;
    } else {
      attentionCheckSecond = null;
    }

    // Only tick the watch timer when manual tracking fallback is active.
    // Standard playback tracking is directly synced to the YouTube player's timeline.
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final cardVisible = isWidgetVisible(cardKey, 0.15);

      debugPrint(
        'Timer tick: mounted=$mounted, pageVisible=$pageVisible, manualTracking=$manualTracking, isTabHidden=$isTabHidden, cardVisible=$cardVisible, isVideoPlaying=$isVideoPlaying, activeWatchSeconds=$activeWatchSeconds',
      );

      if (!mounted ||
          !pageVisible ||
          isTabHidden ||
          !cardVisible ||
          !isVideoPlaying ||
          !manualTracking) {
        return;
      }
      if (attentionCheckActive) return;

      // Trigger attention check if scheduled
      if (attentionCheckSecond != null &&
          activeWatchSeconds == attentionCheckSecond &&
          !attentionCheckPassed &&
          !attentionCheckActive) {
        setState(() {
          attentionCheckActive = true;
        });
        return;
      }

      setState(() {
        activeWatchSeconds += 1;
      });

      _rewardIfComplete();
    });
  }

  void _rewardIfComplete() {
    if (activeWatchSeconds < requiredSeconds) return;
    CreatorLoopScope.of(context).rewardWatch(
      widget.video,
      activeWatchSeconds,
      requiredSeconds,
      validationMethod: manualTracking ? "manual_fallback" : "youtube_timeline",
    );
  }



  bool isWidgetVisible(GlobalKey key, double threshold) {
    try {
      final RenderObject? renderObject = key.currentContext?.findRenderObject();
      return renderObject != null && renderObject.attached;
    } catch (_) {
      return true;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (kIsWeb) {
      // On web, when the user clicks/interacts with the YouTube iframe, the window loses focus (blur).
      // Flutter Web incorrectly maps this blur event to AppLifecycleState.inactive or AppLifecycleState.paused.
      // To prevent tracking from pausing when the user is actively watching/interacting with the video,
      // we ignore lifecycle state focus changes on web and keep pageVisible = true.
      pageVisible = true;
    } else {
      pageVisible = state == AppLifecycleState.resumed;
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = CreatorLoopScope.of(context);
    final owner = state.profileFor(widget.video.ownerId);
    final rewarded = state.hasRewardedWatch(widget.video.id);
    final progress = (activeWatchSeconds / requiredSeconds)
        .clamp(0, 1)
        .toDouble();

    final statusText = rewarded
        ? 'In-app engagement recorded ✓'
        : isVideoPlaying
            ? 'Watching... (${activeWatchSeconds}s / ${requiredSeconds}s)'
            : 'Press play to start earning exposure credits (${activeWatchSeconds}s / ${requiredSeconds}s)';

    return Focus(
      autofocus: true,
      onFocusChange: (value) => cardFocused = value,
      child: Container(
        key: cardKey,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 1.0,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: Transform.translate(
                            offset: const Offset(16, 16),
                            child: const CustomPaint(
                              painter: WavyBackgroundPainter(),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          child: ClipPath(
                            clipper: const WavyMaskClipper(),
                            child: Container(
                              color: const Color(0xffe8e8e8),
                              child: YouTubeEmbed(
                                videoId: widget.video.videoId,
                                thumbnailUrl: widget.video.thumbnailUrl,
                                onProgressChanged: (playing, currentTime, tabHidden) {
                                  if (mounted) {
                                    final canSyncFromYouTube =
                                        !manualTracking &&
                                        playing &&
                                        !tabHidden &&
                                        isWidgetVisible(cardKey, 0.15);
                                    final syncedWatchSeconds = canSyncFromYouTube
                                        ? max(activeWatchSeconds, currentTime)
                                        : activeWatchSeconds;
                                    setState(() {
                                      isVideoPlaying = playing;
                                      isTabHidden = tabHidden;
                                      if (canSyncFromYouTube) {
                                        activeWatchSeconds = syncedWatchSeconds;
                                      }
                                    });
                                    if (canSyncFromYouTube) {
                                      _rewardIfComplete();
                                    }
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 60,
                          right: 60,
                          child: Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: Color(0xfffacc15),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 90,
                          left: 90,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: const BoxDecoration(
                              color: Color(0xfffacc15),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Positioned(
                          right: -6,
                          top: 160,
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: const BoxDecoration(
                              color: Color(0xfffacc15),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _Chip(widget.video.niche, Icons.category),
                        const SizedBox(width: 8),
                        _Chip(widget.video.language, Icons.translate),
                        const SizedBox(width: 8),
                        _Chip(
                          widget.video.engagementMode.title,
                          Icons.bolt,
                        ),
                        const SizedBox(width: 8),
                        _Chip('Trust ${owner.trustScore}', Icons.verified),
                        const SizedBox(width: 8),
                        _Chip(
                          'Duration ${formatDuration(widget.video.declaredDurationSeconds)}',
                          Icons.timer,
                        ),
                        if (widget.video.boostCredits > 0) ...[
                          const SizedBox(width: 8),
                          _Chip('Boosted', Icons.trending_up),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    widget.video.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                      color: Colors.black,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.video.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xff5d5e63),
                    ),
                  ),
                  if (widget.video.feedbackGoal.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Goal: ${widget.video.feedbackGoal}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xff7e7576),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Divider(color: Color(0x30cfc4c5), height: 1),
                  const SizedBox(height: 16),
                  Text(
                    statusText,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Color(0xff1a1c1c),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: SizedBox(
                      height: 4,
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 4,
                        backgroundColor: const Color(0xffe2e2e2),
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.black),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.black,
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: Colors.black, width: 1.5),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          onPressed: widget.onSkip,
                          icon: const Icon(Icons.close, size: 18),
                          label: const Text(
                            'Not interested',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: const Color(0xffe2e2e2),
                            disabledForegroundColor: const Color(0xff838486),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          onPressed: (rewarded ||
                                  activeWatchSeconds >= requiredSeconds)
                              ? widget.onWatched
                              : null,
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text(
                            'Watched',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: TextButton.icon(
                      onPressed: () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => FeedbackSheet(video: widget.video),
                      ),
                      icon: const Icon(
                        Icons.chat_bubble,
                        size: 16,
                        color: Color(0xff5d5e63),
                      ),
                      label: const Text(
                        'Give feedback',
                        style: TextStyle(
                          color: Color(0xff5d5e63),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (attentionCheckActive)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.85),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        margin: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xff15151f),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _orange, width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: _orange.withOpacity(0.3),
                              blurRadius: 16,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.face, color: _orange, size: 48),
                            const SizedBox(height: 12),
                            const Text(
                              'Attention Check',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Are you still watching this video?',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: _muted),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () {
                                setState(() {
                                  attentionCheckActive = false;
                                  attentionCheckPassed = true;
                                });
                              },
                              icon: const Icon(Icons.check),
                              label: const Text('Yes, continue watching'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class FeedbackSheet extends StatefulWidget {
  const FeedbackSheet({super.key, required this.video});

  final CreatorVideo video;

  @override
  State<FeedbackSheet> createState() => _FeedbackSheetState();
}

class _FeedbackSheetState extends State<FeedbackSheet> {
  int hook = 4;
  int title = 4;
  bool wouldContinue = true;
  final controller = TextEditingController();
  int wordCount = 0;

  @override
  void initState() {
    super.initState();
    controller.addListener(_updateWordCount);
  }

  void _updateWordCount() {
    final text = controller.text.trim();
    final words = text.isEmpty ? 0 : text.split(RegExp(r'\s+')).length;
    if (words != wordCount) {
      setState(() {
        wordCount = words;
      });
    }
  }

  @override
  void dispose() {
    controller.removeListener(_updateWordCount);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Creator feedback',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _RatingRow(
              label: 'Hook',
              value: hook,
              onChanged: (value) => setState(() => hook = value),
            ),
            _RatingRow(
              label: 'Thumbnail/title',
              value: title,
              onChanged: (value) => setState(() => title = value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: wouldContinue,
              onChanged: (value) => setState(() => wouldContinue = value),
              title: const Text('Would continue watching'),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Short feedback',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '$wordCount / 6 words',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: wordCount >= 6 ? Colors.greenAccent : Colors.redAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextField(
              controller: controller,
              minLines: 3,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'Provide clear pacing, script, or technical recommendations...',
                helperText: 'Minimum 6 words to qualify for exposure credits.',
                helperStyle: TextStyle(
                  color: wordCount >= 6 ? Colors.greenAccent : Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () {
                    CreatorLoopScope.of(context).reportVideo(widget.video);
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.flag),
                  label: const Text('Report spam'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: wordCount >= 6
                      ? () async {
                          await CreatorLoopScope.of(context).addFeedback(
                            video: widget.video,
                            hookRating: hook,
                            titleRating: title,
                            wouldContinue: wouldContinue,
                            text: controller.text,
                          );
                          if (!context.mounted) return;
                          Navigator.pop(context);
                        }
                      : null,
                  child: const Text('Submit'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SubmitPage extends StatefulWidget {
  const SubmitPage({super.key});

  @override
  State<SubmitPage> createState() => _SubmitPageState();
}

class _SubmitPageState extends State<SubmitPage> {
  final urlController = TextEditingController();
  String selectedNiche = 'Creator Education';
  String selectedLanguage = 'English';
  EngagementMode selectedMode = EngagementMode.quick;
  int targetEngagements = 10;
  final feedbackGoalController = TextEditingController();

  bool isUrlValid = false;
  bool isLoading = false;

  final List<String> niches = [
    'Creator Education',
    'Filmmaking',
    'Food',
    'Tech',
    'Travel',
    'Gaming',
    'Lifestyle',
    'Comedy',
    'Music',
    'Beauty & Fashion',
  ];

  final List<String> languages = [
    'English',
    'Spanish',
    'French',
    'German',
    'Hindi',
    'Tamil',
    'Telugu',
    'Japanese',
    'Korean',
    'Portuguese',
  ];

  @override
  void initState() {
    super.initState();
    urlController.addListener(_validateUrl);
  }

  void _validateUrl() {
    final videoId = extractYouTubeVideoId(urlController.text);
    final valid = videoId != null;
    if (valid != isUrlValid) {
      setState(() {
        isUrlValid = valid;
      });
    }
  }

  @override
  void dispose() {
    urlController.removeListener(_validateUrl);
    urlController.dispose();
    feedbackGoalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final videoId = extractYouTubeVideoId(urlController.text);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _PageTitle(
          title: 'Submit video',
          subtitle:
              'Drop your link. We will fetch titles, thumbnails, and durations automatically.',
        ),
        const SizedBox(height: 16),

        // Automated preview description card
        Card(
          color: _surface2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xff303043)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _orange.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: _orange,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'AI & API Automation Enabled',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'No need to write titles or durations manually. We sync directly with the YouTube API.',
                        style: TextStyle(color: _muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Input form card
        Card(
          color: _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xff222232)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // URL input field
                TextField(
                  controller: urlController,
                  enabled: !isLoading,
                  decoration: InputDecoration(
                    labelText: 'YouTube video or Shorts URL',
                    hintText: 'https://youtube.com/watch?v=...',
                    prefixIcon: const Icon(Icons.link, color: _muted),
                    suffixIcon: urlController.text.isEmpty
                        ? null
                        : isUrlValid
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : const Icon(Icons.error_outline, color: Colors.red),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Niche selection dropdown
                DropdownButtonFormField<String>(
                  value: selectedNiche,
                  decoration: InputDecoration(
                    labelText: 'Niche / Category',
                    prefixIcon: const Icon(
                      Icons.category_outlined,
                      color: _muted,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  dropdownColor: _surface2,
                  items: niches.map((n) {
                    return DropdownMenuItem(value: n, child: Text(n));
                  }).toList(),
                  onChanged: isLoading
                      ? null
                      : (val) {
                          if (val != null) {
                            setState(() => selectedNiche = val);
                          }
                        },
                ),
                const SizedBox(height: 18),

                // Language selection dropdown
                DropdownButtonFormField<String>(
                  value: selectedLanguage,
                  decoration: InputDecoration(
                    labelText: 'Language',
                    prefixIcon: const Icon(
                      Icons.translate_outlined,
                      color: _muted,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  dropdownColor: _surface2,
                  items: languages.map((l) {
                    return DropdownMenuItem(value: l, child: Text(l));
                  }).toList(),
                  onChanged: isLoading
                      ? null
                      : (val) {
                          if (val != null) {
                            setState(() => selectedLanguage = val);
                          }
                        },
                ),
                const SizedBox(height: 18),

                // Feedback goal text field
                TextField(
                  controller: feedbackGoalController,
                  enabled: !isLoading,
                  minLines: 3,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: 'Feedback goal',
                    hintText:
                        'What feedback do you need? (e.g. thumbnail style, hook retention, pacing...)',
                    alignLabelWithHint: true,
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 48.0),
                      child: Icon(Icons.flag_outlined, color: _muted),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Live Thumbnail preview if URL is valid
                if (isUrlValid && videoId != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Image.network(
                          'https://i.ytimg.com/vi/$videoId/hqdefault.jpg',
                          width: double.infinity,
                          height: 160,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 160,
                            color: _surface2,
                            child: const Icon(
                              Icons.movie,
                              size: 40,
                              color: _muted,
                            ),
                          ),
                        ),
                        Container(
                          color: Colors.black.withOpacity(0.4),
                          width: double.infinity,
                          height: 160,
                        ),
                        const Icon(
                          Icons.play_circle_fill,
                          size: 50,
                          color: Colors.white,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                Text(
                  'Engagement mode',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: EngagementMode.values.map((mode) {
                    final selected = selectedMode == mode;
                    return ChoiceChip(
                      selected: selected,
                      avatar: Icon(
                        mode.icon,
                        size: 18,
                        color: selected ? Colors.black : _orange,
                      ),
                      label: Text(mode.title),
                      onSelected: isLoading
                          ? null
                          : (_) => setState(() => selectedMode = mode),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                Text(
                  selectedMode.description,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
                const SizedBox(height: 18),

                DropdownButtonFormField<int>(
                  value: targetEngagements,
                  decoration: InputDecoration(
                    labelText: 'Target in-app engagements',
                    prefixIcon: const Icon(
                      Icons.groups_2_outlined,
                      color: _muted,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  dropdownColor: _surface2,
                  items: const [10, 25, 50, 100]
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: Text('$value engagements'),
                        ),
                      )
                      .toList(),
                  onChanged: isLoading
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => targetEngagements = value);
                          }
                        },
                ),
                const SizedBox(height: 12),
                Builder(
                  builder: (context) {
                    final unitCost = engagementCreditCost(selectedMode);
                    final totalCost = unitCost * targetEngagements;
                    final fallbackRequired = engagementRequiredWatchSeconds(
                      120,
                      selectedMode,
                    );
                    final canAfford =
                        CreatorLoopScope.of(context).currentUser.credits >=
                        totalCost;
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xff20202d),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: canAfford
                              ? const Color(0xff303043)
                              : Colors.redAccent,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$totalCost credits budget • $unitCost per qualified engagement',
                            style: TextStyle(
                              color: canAfford
                                  ? Colors.white
                                  : Colors.redAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Exact watch time is computed after YouTube duration is fetched. A 2m video would require about ${formatDuration(fallbackRequired)} in this mode.',
                            style: const TextStyle(color: _muted, fontSize: 12),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton.icon(
                    onPressed: (!isUrlValid || isLoading)
                        ? null
                        : () async {
                            setState(() => isLoading = true);
                            final messenger = ScaffoldMessenger.of(context);
                            final result = await CreatorLoopScope.of(context)
                                .submitVideo(
                                  url: urlController.text,
                                  niche: selectedNiche,
                                  language: selectedLanguage,
                                  feedbackGoal: feedbackGoalController.text,
                                  engagementMode: selectedMode,
                                  targetEngagements: targetEngagements,
                                );
                            if (mounted) {
                              setState(() => isLoading = false);
                              if (result.ok) {
                                urlController.clear();
                                feedbackGoalController.clear();
                              }
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(result.message),
                                  behavior: SnackBarBehavior.floating,
                                  backgroundColor: result.ok
                                      ? const Color(0xff1b5e20)
                                      : const Color(0xffc62828),
                                ),
                              );
                            }
                          },
                    icon: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.publish_outlined),
                    label: Text(
                      isLoading ? 'Fetching Metadata...' : 'Submit Video',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = CreatorLoopScope.of(context);
    final mine = state.videos
        .where((v) => v.ownerId == state.currentUser.id)
        .toList();
    final received = state.feedback
        .where((f) => mine.any((video) => video.id == f.videoId))
        .toList();
    final hookAvg = avg(received.map((f) => f.hookRating));
    final titleAvg = avg(received.map((f) => f.titleRating));
    final earned = state.transactions
        .where((t) => t.userId == state.currentUser.id && t.amount > 0)
        .fold<int>(0, (sum, t) => sum + t.amount);
    final spent = state.transactions
        .where((t) => t.userId == state.currentUser.id && t.amount < 0)
        .fold<int>(0, (sum, t) => sum + t.amount.abs());

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _PageTitle(
          title: 'Dashboard',
          subtitle: 'Your in-app engagements, feedback, credits, and boosts.',
        ),
        const SizedBox(height: 14),
        _MetricStrip(
          metrics: [
            _Metric(
              'Engagements',
              '${mine.fold<int>(0, (s, v) => s + v.inAppEngagements)}',
            ),
            _Metric('Hook avg', hookAvg.toStringAsFixed(1)),
            _Metric('Title avg', titleAvg.toStringAsFixed(1)),
            _Metric('Earned', '$earned'),
            _Metric('Spent', '$spent'),
          ],
        ),
        const SizedBox(height: 14),

        // Level & Streak Banner
        Card(
          color: _surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xff222232)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _orange.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.bolt, color: _orange, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Level ${state.currentUser.creatorLevel} Creator',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${state.currentUser.dailyStreak} Day Streak 🔥',
                            style: const TextStyle(
                              color: _orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // XP Progress bar (10 credits per level)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (state.currentUser.credits % 10) / 10.0,
                          minHeight: 6,
                          backgroundColor: const Color(0xff151522),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            _purple,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${10 - (state.currentUser.credits % 10)} exposure credits remaining until Level ${state.currentUser.creatorLevel + 1}',
                        style: const TextStyle(color: _muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        ...mine.map((video) => _DashboardVideo(video: video)),
      ],
    );
  }
}

class _DashboardVideo extends StatelessWidget {
  const _DashboardVideo({required this.video});

  final CreatorVideo video;

  @override
  Widget build(BuildContext context) {
    final state = CreatorLoopScope.of(context);
    final feedback = state.feedback
        .where((f) => f.videoId == video.id)
        .toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(video.title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Chip(
                  '${video.inAppEngagements} engagements',
                  Icons.visibility,
                ),
                _Chip('${feedback.length} feedback', Icons.forum),
                _Chip(video.engagementMode.title, video.engagementMode.icon),
                _Chip(
                  '${video.deliveredEngagements}/${video.targetEngagements} delivered',
                  Icons.task_alt,
                ),
                _Chip(
                  '${video.remainingBudgetCredits} credits left',
                  Icons.account_balance_wallet,
                ),
                _Chip(video.status.label, Icons.radio_button_checked),
                _Chip(video.campaignStatus.label, Icons.campaign),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: video.completionRate.clamp(0, 1),
                minHeight: 6,
                backgroundColor: const Color(0xff20202d),
              ),
            ),
            const SizedBox(height: 10),
            _CreatorInsightPanel(video: video, feedback: feedback),
            const SizedBox(height: 10),
            FilledButton.tonalIcon(
              onPressed: video.campaignStatus == CampaignStatus.active
                  ? () => state.boost(video)
                  : null,
              icon: const Icon(Icons.bolt),
              label: const Text('Add 1 legacy boost credit'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreatorInsightPanel extends StatelessWidget {
  const _CreatorInsightPanel({required this.video, required this.feedback});

  final CreatorVideo video;
  final List<CreatorFeedback> feedback;

  @override
  Widget build(BuildContext context) {
    final insight = CreatorInsight.from(video, feedback);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xff20202d),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xff303043)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: _orange, size: 18),
              const SizedBox(width: 8),
              Text(
                'Creator Insight',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                'Hook ${insight.hookScore.toStringAsFixed(1)}/10',
                style: const TextStyle(
                  color: _orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (feedback.isEmpty)
            const Text(
              'Collect a few qualified feedback entries to unlock a stronger summary.',
              style: TextStyle(color: _muted, fontSize: 12),
            )
          else ...[
            _InsightGroup(
              title: 'Most common feedback',
              items: insight.commonFeedback,
            ),
            const SizedBox(height: 8),
            _InsightGroup(title: 'Suggested fixes', items: insight.suggestions),
          ],
        ],
      ),
    );
  }
}

class _InsightGroup extends StatelessWidget {
  const _InsightGroup({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        ...items
            .take(3)
            .map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('- ', style: TextStyle(color: _muted)),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(color: _muted, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}

class CreatorHubPage extends StatefulWidget {
  const CreatorHubPage({super.key});

  @override
  State<CreatorHubPage> createState() => _CreatorHubPageState();
}

class _CreatorHubPageState extends State<CreatorHubPage> {
  HubRequestType? typeFilter;
  String? nicheFilter;
  String? languageFilter;
  int? minBudget;
  int? maxBudget;
  int? maxDeadlineDays;
  String sortBy = 'newest'; // 'newest' | 'highest_budget'
  String view = 'market';

  void _showAdvancedFiltersSheet(BuildContext context) {
    final nicheController = TextEditingController(text: nicheFilter);
    final langController = TextEditingController(text: languageFilter);
    final minBudgetController = TextEditingController(text: minBudget?.toString() ?? '');
    final maxBudgetController = TextEditingController(text: maxBudget?.toString() ?? '');
    final deadlineController = TextEditingController(text: maxDeadlineDays?.toString() ?? '');
    
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Advanced Filters', style: Theme.of(context).textTheme.titleLarge),
                    TextButton(
                      onPressed: () {
                        setSheetState(() {
                          nicheController.clear();
                          langController.clear();
                          minBudgetController.clear();
                          maxBudgetController.clear();
                          deadlineController.clear();
                        });
                        setState(() {
                          nicheFilter = null;
                          languageFilter = null;
                          minBudget = null;
                          maxBudget = null;
                          maxDeadlineDays = null;
                        });
                      },
                      child: const Text('Reset All', style: TextStyle(color: Colors.redAccent)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: nicheController,
                  decoration: const InputDecoration(
                    labelText: 'Niche',
                    hintText: 'e.g., Creator Education',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: langController,
                  decoration: const InputDecoration(
                    labelText: 'Language',
                    hintText: 'e.g., English, Tamil',
                    prefixIcon: Icon(Icons.translate_outlined),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: minBudgetController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Min Budget',
                          prefixIcon: Icon(Icons.attach_money_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: maxBudgetController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Max Budget',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: deadlineController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Max Deadline (Days remaining)',
                    prefixIcon: Icon(Icons.hourglass_empty_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Sort by', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: sortBy,
                  decoration: const InputDecoration(filled: true),
                  items: const [
                    DropdownMenuItem(value: 'newest', child: Text('Newest Requests')),
                    DropdownMenuItem(value: 'highest_budget', child: Text('Highest Budget')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setSheetState(() => sortBy = val);
                      setState(() => sortBy = val);
                    }
                  },
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    setState(() {
                      nicheFilter = nicheController.text.trim().isEmpty ? null : nicheController.text.trim();
                      languageFilter = langController.text.trim().isEmpty ? null : langController.text.trim();
                      minBudget = int.tryParse(minBudgetController.text);
                      maxBudget = int.tryParse(maxBudgetController.text);
                      maxDeadlineDays = int.tryParse(deadlineController.text);
                    });
                    Navigator.pop(sheetContext);
                  },
                  child: const Text('Apply Filters'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = CreatorLoopScope.of(context);
    final openRequests = state.hubRequests
        .where((request) => request.status == HubRequestStatus.open)
        .where((request) => typeFilter == null || request.type == typeFilter)
        .where((request) => nicheFilter == null || request.niche.toLowerCase().contains(nicheFilter!.toLowerCase()))
        .where((request) => languageFilter == null || request.language.toLowerCase().contains(languageFilter!.toLowerCase()))
        .where((request) => minBudget == null || request.budgetAmount >= minBudget!)
        .where((request) => maxBudget == null || request.budgetAmount <= maxBudget!)
        .where((request) => maxDeadlineDays == null || request.deadline.difference(DateTime.now()).inDays <= maxDeadlineDays!)
        .toList();

    if (sortBy == 'highest_budget') {
      openRequests.sort((a, b) => b.budgetAmount.compareTo(a.budgetAmount));
    } else {
      openRequests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    final myRequests = state.hubRequests
        .where((request) => request.creatorId == state.currentUser.id)
        .toList();
    final myWork = state.hubApplications
        .where((app) => app.applicantId == state.currentUser.id)
        .map((app) => state.hubRequests.firstWhere((request) => request.id == app.requestId))
        .toList();
    final disputes = state.hubDisputes
        .where((dispute) {
          final request = state.hubRequests.firstWhere((r) => r.id == dispute.requestId);
          return request.creatorId == state.currentUser.id || request.helperId == state.currentUser.id;
        })
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Expanded(
              child: _PageTitle(
                title: 'Creator Hub',
                subtitle: 'Hire creators for thumbnails, titles, hooks, scripts, editing, and collaborations.',
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Create request',
              onPressed: () => _showCreateRequestSheet(context),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _CashMvpNotice(),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'market', label: Text('Marketplace'), icon: Icon(Icons.storefront)),
              ButtonSegment(value: 'requests', label: Text('My requests'), icon: Icon(Icons.assignment)),
              ButtonSegment(value: 'work', label: Text('My work'), icon: Icon(Icons.work)),
              ButtonSegment(value: 'disputes', label: Text('Disputes'), icon: Icon(Icons.gavel)),
              ButtonSegment(value: 'profile', label: Text('Hub profile'), icon: Icon(Icons.badge)),
            ],
            selected: {view},
            onSelectionChanged: (value) => setState(() => view = value.first),
          ),
        ),
        const SizedBox(height: 12),
        if (view == 'market') ...[
          Row(
            children: [
              Expanded(
                child: _HubFilterBar(
                  selected: typeFilter,
                  onChanged: (value) => setState(() => typeFilter = value),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Advanced filters',
                onPressed: () => _showAdvancedFiltersSheet(context),
                icon: Icon(
                  (nicheFilter != null || languageFilter != null || minBudget != null || maxBudget != null || maxDeadlineDays != null)
                      ? Icons.filter_alt
                      : Icons.filter_alt_outlined,
                  color: (nicheFilter != null || languageFilter != null || minBudget != null || maxBudget != null || maxDeadlineDays != null)
                      ? _orange
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (openRequests.isEmpty)
            const _EmptyState(text: 'No open Creator Hub requests match this filter.')
          else
            ...openRequests.map((request) => _HubRequestCard(request: request)),
        ] else if (view == 'requests') ...[
          if (myRequests.isEmpty)
            const _EmptyState(text: 'You have not created any Creator Hub requests yet.')
          else
            ...myRequests.map((request) => _HubRequestCard(request: request, ownerTools: true)),
        ] else if (view == 'work') ...[
          if (myWork.isEmpty)
            const _EmptyState(text: 'Apply to open requests to build your Creator Hub work queue.')
          else
            ...myWork.map((request) => _HubRequestCard(request: request, helperTools: true)),
        ] else if (view == 'disputes') ...[
          if (disputes.isEmpty)
            const _EmptyState(text: 'No open disputes.')
          else
            ...disputes.map((dispute) => _HubDisputeTile(dispute: dispute)),
        ] else
          const _HubProfilePanel(),
      ],
    );
  }
}

void _showApplicationDetailsSheet(BuildContext context, HubRequest request, HubApplication app) {
  final messageController = TextEditingController();
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setSheetState) {
        final state = CreatorLoopScope.of(context);
        final applicant = state.profileFor(app.applicantId);
        final appMessages = state.hubApplicationMessages
            .where((m) => m.applicationId == app.id)
            .toList()
          ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
        
        final isOwner = request.creatorId == state.currentUser.id;

        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Application Details', style: Theme.of(context).textTheme.titleLarge),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Card(
                color: _surface2,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(applicant.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text('Niche: ${applicant.niche} • Trust Score: ${applicant.trustScore}'),
                      const Divider(height: 16),
                      Text('Proposal: ${app.message}'),
                      if (app.portfolioLinks.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text('Portfolio: ${app.portfolioLinks}', style: const TextStyle(color: _orange)),
                      ],
                      const SizedBox(height: 6),
                      Text('Expected Delivery: ${app.expectedDelivery}'),
                      if (app.proposedBudget != null) ...[
                        const SizedBox(height: 6),
                        Text('Proposed Budget: ${app.proposedBudget} ${request.budgetType.title}'),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text('Messages / Negotiation Log', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Container(
                height: 180,
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xff2c2c3a)),
                ),
                child: appMessages.isEmpty
                    ? const Center(child: Text('No messages yet. Start negotiating!', style: TextStyle(color: _muted)))
                    : ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: appMessages.length,
                        itemBuilder: (context, index) {
                          final msg = appMessages[index];
                          final sender = state.profileFor(msg.senderId);
                          final isMe = msg.senderId == state.currentUser.id;
                          return Align(
                            alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: isMe ? _orange.withOpacity(0.2) : _surface2,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: isMe ? _orange : const Color(0xff2c2c3a)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(sender.name, style: TextStyle(fontSize: 11, color: isMe ? _orange : _muted, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 2),
                                  Text(msg.text),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: messageController,
                      decoration: const InputDecoration(
                        hintText: 'Type negotiation message...',
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () async {
                      if (messageController.text.trim().isEmpty) return;
                      await state.sendApplicationMessage(app, messageController.text);
                      setSheetState(() {
                        messageController.clear();
                      });
                    },
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (isOwner && app.status == HubApplicationStatus.pending) ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent),
                        onPressed: () async {
                          await state.rejectHubApplication(request, app);
                          setSheetState(() {});
                        },
                        child: const Text('Reject Application'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        onPressed: () async {
                          await state.acceptHubApplication(request, app);
                          Navigator.pop(sheetContext);
                        },
                        child: const Text('Accept & Start'),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      'Status: ${app.status.label.toUpperCase()}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: app.status == HubApplicationStatus.accepted
                            ? Colors.green
                            : app.status == HubApplicationStatus.rejected
                                ? Colors.red
                                : Colors.amber,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    ),
  );
}

class _HubFilterBar extends StatelessWidget {
  const _HubFilterBar({required this.selected, required this.onChanged});

  final HubRequestType? selected;
  final ValueChanged<HubRequestType?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          selected: selected == null,
          label: const Text('All'),
          onSelected: (_) => onChanged(null),
        ),
        ...HubRequestType.values.map(
          (type) => ChoiceChip(
            selected: selected == type,
            avatar: Icon(type.icon, size: 16),
            label: Text(type.titleText),
            onSelected: (_) => onChanged(type),
          ),
        ),
      ],
    );
  }
}

class _HubRequestCard extends StatelessWidget {
  const _HubRequestCard({
    required this.request,
    this.ownerTools = false,
    this.helperTools = false,
  });

  final HubRequest request;
  final bool ownerTools;
  final bool helperTools;

  @override
  Widget build(BuildContext context) {
    final state = CreatorLoopScope.of(context);
    final creator = state.profileFor(request.creatorId);
    final applications = state.hubApplications
        .where((app) => app.requestId == request.id)
        .toList();
    final hasApplied = applications.any((app) => app.applicantId == state.currentUser.id);
    final cash = request.budgetType == HubBudgetType.cash;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(request.title, style: Theme.of(context).textTheme.titleMedium),
                ),
                _BudgetBadge(request: request),
                if (request.creatorId != state.currentUser.id) ...[
                  const SizedBox(width: 4),
                  PopupMenuButton<String>(
                    onSelected: (val) {
                      if (val == 'report') {
                        _showReportRequestDialog(context, request);
                      } else if (val == 'report_user') {
                        _showReportUserDialog(context, creator);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'report', child: Text('Report Request')),
                      const PopupMenuItem(value: 'report_user', child: Text('Report User')),
                    ],
                    icon: const Icon(Icons.more_vert),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Chip(request.type.titleText, request.type.icon),
                _Chip(request.niche, Icons.category),
                _Chip(request.language, Icons.translate),
                _Chip('Trust ${creator.trustScore}', Icons.verified_user),
                _Chip(request.status.label, Icons.radio_button_checked),
                _Chip('Due ${formatShortDate(request.deadline)}', Icons.event),
              ],
            ),
            const SizedBox(height: 10),
            Text(request.description, style: const TextStyle(color: _muted)),
            if (cash) ...[
              const SizedBox(height: 8),
              const Text(
                'Cash payments are handled outside CreatorLoop in MVP.',
                style: TextStyle(color: Colors.amber, fontSize: 12),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              'By ${creator.name} • ${applications.length} application${applications.length == 1 ? '' : 's'}',
              style: const TextStyle(color: _muted, fontSize: 12),
            ),
            const SizedBox(height: 12),
            if (!ownerTools && !helperTools && request.creatorId != state.currentUser.id)
              FilledButton.icon(
                onPressed: hasApplied ? null : () => _showApplySheet(context, request),
                icon: const Icon(Icons.send),
                label: Text(hasApplied ? 'Applied' : 'Apply'),
              ),
            if (ownerTools) _OwnerHubTools(request: request, applications: applications),
            if (helperTools) _HelperHubTools(request: request),
          ],
        ),
      ),
    );
  }
}

void _showReportRequestDialog(BuildContext context, HubRequest request) {
  final reasonController = TextEditingController();
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Report Request'),
      content: TextField(
        controller: reasonController,
        decoration: const InputDecoration(labelText: 'Reason for reporting'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () async {
            if (reasonController.text.trim().isEmpty) return;
            await CreatorLoopScope.of(context).reportHubRequest(request, reasonController.text);
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Request reported.')));
          },
          child: const Text('Report'),
        ),
      ],
    ),
  );
}

void _showReportUserDialog(BuildContext context, Profile profile) {
  final reasonController = TextEditingController();
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Report ${profile.name}'),
      content: TextField(
        controller: reasonController,
        decoration: const InputDecoration(labelText: 'Reason for reporting'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () async {
            if (reasonController.text.trim().isEmpty) return;
            await CreatorLoopScope.of(context).reportProfile(profile, reasonController.text);
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${profile.name} reported.')));
          },
          child: const Text('Report'),
        ),
      ],
    ),
  );
}

class _BudgetBadge extends StatelessWidget {
  const _BudgetBadge({required this.request});

  final HubRequest request;

  @override
  Widget build(BuildContext context) {
    final text = request.budgetType == HubBudgetType.credits
        ? '${request.budgetAmount} credits'
        : '₹${request.budgetAmount}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xff3a2a1b),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _orange),
      ),
      child: Text(
        text,
        style: const TextStyle(color: _orange, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _OwnerHubTools extends StatelessWidget {
  const _OwnerHubTools({required this.request, required this.applications});
  final HubRequest request;
  final List<HubApplication> applications;
  @override
  Widget build(BuildContext context) {
    final state = CreatorLoopScope.of(context);
    final submission = state.hubSubmissions.where((s) => s.requestId == request.id).lastOrNull;
    final canDispute = request.status == HubRequestStatus.inProgress || request.status == HubRequestStatus.submitted;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (applications.isNotEmpty) ...[
          const Divider(height: 18),
          Text('Applications (Tap to negotiate/accept)', style: Theme.of(context).textTheme.titleSmall),
          ...applications.map((app) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(state.profileFor(app.applicantId).name),
              subtitle: Text('${app.message}\nStatus: ${app.status.label.toUpperCase()}'),
              isThreeLine: true,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showApplicationDetailsSheet(context, request, app),
            );
          }),
        ],
        if (submission != null) ...[
          const Divider(height: 18),
          Text('Submitted work', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          Text(submission.content, style: const TextStyle(color: _muted)),
          if (submission.notes.isNotEmpty)
            Text(submission.notes, style: const TextStyle(color: _muted, fontSize: 12)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => _showCompleteSheet(context, request),
                icon: const Icon(Icons.check),
                label: const Text('Approve & Complete'),
              ),
              OutlinedButton.icon(
                onPressed: () => _showDisputeDialog(context, request),
                icon: const Icon(Icons.gavel),
                label: const Text('Dispute'),
              ),
            ],
          ),
        ] else if (canDispute) ...[
          const Divider(height: 18),
          OutlinedButton.icon(
            onPressed: () => _showDisputeDialog(context, request),
            icon: const Icon(Icons.gavel),
            label: const Text('Dispute Job'),
          ),
        ],
      ],
    );
  }

  void _showDisputeDialog(BuildContext context, HubRequest request) {
    final reasonController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Open Escrow Dispute'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(labelText: 'Dispute reason (for Admin review)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (reasonController.text.trim().isEmpty) return;
              await CreatorLoopScope.of(context).openHubDispute(request, reasonController.text);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dispute opened.')));
            },
            child: const Text('Open Dispute'),
          ),
        ],
      ),
    );
  }
}

class _HelperHubTools extends StatelessWidget {
  const _HelperHubTools({required this.request});
  final HubRequest request;
  @override
  Widget build(BuildContext context) {
    final state = CreatorLoopScope.of(context);
    final app = state.hubApplications
        .where((a) => a.requestId == request.id && a.applicantId == state.currentUser.id)
        .firstOrNull;
    if (app == null) return const SizedBox.shrink();
    final canSubmit = app.status == HubApplicationStatus.accepted && request.status == HubRequestStatus.inProgress;
    final canDispute = request.status == HubRequestStatus.inProgress || request.status == HubRequestStatus.submitted;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Application status: ${app.status.label.toUpperCase()}', style: const TextStyle(color: _muted)),
            TextButton.icon(
              icon: const Icon(Icons.chat_bubble_outline, size: 16),
              label: const Text('Chat/Details'),
              onPressed: () => _showApplicationDetailsSheet(context, request, app),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            if (canSubmit)
              FilledButton.icon(
                onPressed: () => _showSubmitWorkSheet(context, request),
                icon: const Icon(Icons.upload_file),
                label: const Text('Submit work'),
              ),
            if (canDispute)
              OutlinedButton.icon(
                onPressed: () => _showDisputeDialog(context, request),
                icon: const Icon(Icons.gavel),
                label: const Text('Dispute'),
              ),
          ],
        ),
      ],
    );
  }

  void _showDisputeDialog(BuildContext context, HubRequest request) {
    final reasonController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Open Escrow Dispute'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(labelText: 'Dispute reason (for Admin review)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (reasonController.text.trim().isEmpty) return;
              await CreatorLoopScope.of(context).openHubDispute(request, reasonController.text);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dispute opened.')));
            },
            child: const Text('Open Dispute'),
          ),
        ],
      ),
    );
  }
}

class _HubDisputeTile extends StatelessWidget {
  const _HubDisputeTile({required this.dispute});
  final HubDispute dispute;
  @override
  Widget build(BuildContext context) {
    final state = CreatorLoopScope.of(context);
    final request = state.hubRequests.firstWhere((r) => r.id == dispute.requestId);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.gavel, color: _orange),
        title: Text(request.title),
        subtitle: Text('Reason: ${dispute.reason}\nStatus: ${dispute.status}'),
      ),
    );
  }
}

class _HubProfilePanel extends StatelessWidget {
  const _HubProfilePanel();
  @override
  Widget build(BuildContext context) {
    final state = CreatorLoopScope.of(context);
    final completed = state.hubReviews.where((review) => review.helperId == state.currentUser.id).toList();
    final average = state.currentUser.averageRating;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Creator Hub Reputation', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _MetricStrip(
              metrics: [
                _Metric('Jobs completed', '${state.currentUser.jobsCompleted}'),
                _Metric('Avg rating', average == 0 ? '-' : average.toStringAsFixed(1)),
                _Metric('On-time rate', '${(state.currentUser.onTimeDeliveryRate * 100).toInt()}%'),
                _Metric('Revision rate', '${(state.currentUser.revisionRate * 100).toInt()}%'),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Reputation weights future applications and helps owners choose reliable collaborators.',
              style: TextStyle(color: _muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _CashMvpNotice extends StatelessWidget {
  const _CashMvpNotice();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xff241f16),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xff6d4c1b)),
      ),
      child: const Text(
        'Creator Hub is for creator services inside CreatorLoop. Cash payments are external in MVP; credit jobs use escrow.',
        style: TextStyle(color: _muted, fontSize: 12),
      ),
    );
  }
}

void _showCreateRequestSheet(BuildContext context) {
  final title = TextEditingController();
  final description = TextEditingController();
  final requirements = TextEditingController();
  var type = HubRequestType.thumbnail;
  var budgetType = HubBudgetType.credits;
  var budget = 5;
  var deadlineDays = 3;
  var niche = CreatorLoopScope.of(context).currentUser.niche;
  var language = CreatorLoopScope.of(context).currentUser.language;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setSheetState) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Create Creator Hub request', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              DropdownButtonFormField<HubRequestType>(
                value: type,
                decoration: const InputDecoration(labelText: 'Request type'),
                items: HubRequestType.values.map((v) => DropdownMenuItem(value: v, child: Text(v.titleText))).toList(),
                onChanged: (v) => setSheetState(() => type = v ?? type),
              ),
              const SizedBox(height: 10),
              TextField(controller: title, decoration: const InputDecoration(labelText: 'Title')),
              const SizedBox(height: 10),
              TextField(controller: description, minLines: 2, maxLines: 4, decoration: const InputDecoration(labelText: 'Description')),
              const SizedBox(height: 10),
              TextField(controller: requirements, minLines: 2, maxLines: 4, decoration: const InputDecoration(labelText: 'Requirements')),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(decoration: InputDecoration(labelText: 'Niche', hintText: niche), onChanged: (v) => niche = v.isEmpty ? niche : v)),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(decoration: InputDecoration(labelText: 'Language', hintText: language), onChanged: (v) => language = v.isEmpty ? language : v)),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<HubBudgetType>(
                value: budgetType,
                decoration: const InputDecoration(labelText: 'Budget type'),
                items: HubBudgetType.values.map((v) => DropdownMenuItem(value: v, child: Text(v.title))).toList(),
                onChanged: (v) => setSheetState(() => budgetType = v ?? budgetType),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: TextField(decoration: const InputDecoration(labelText: 'Budget'), keyboardType: TextInputType.number, onChanged: (v) => budget = int.tryParse(v) ?? budget)),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(decoration: const InputDecoration(labelText: 'Deadline days'), keyboardType: TextInputType.number, onChanged: (v) => deadlineDays = int.tryParse(v) ?? deadlineDays)),
                ],
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () async {
                  final result = await CreatorLoopScope.of(context).createHubRequest(
                    type: type,
                    title: title.text,
                    description: description.text,
                    niche: niche,
                    language: language,
                    budgetType: budgetType,
                    budgetAmount: budget,
                    deadline: DateTime.now().add(Duration(days: deadlineDays)),
                    requirements: requirements.text,
                  );
                  if (context.mounted) {
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.message)));
                  }
                },
                icon: const Icon(Icons.publish),
                label: const Text('Publish request'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

void _showApplySheet(BuildContext context, HubRequest request) {
  final message = TextEditingController();
  final portfolio = TextEditingController();
  final delivery = TextEditingController(text: '2 days');
  final budget = TextEditingController();
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Apply to request', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(controller: message, minLines: 2, maxLines: 4, decoration: const InputDecoration(labelText: 'Message')),
          const SizedBox(height: 10),
          TextField(controller: portfolio, decoration: const InputDecoration(labelText: 'Portfolio links')),
          const SizedBox(height: 10),
          TextField(controller: delivery, decoration: const InputDecoration(labelText: 'Expected delivery time')),
          const SizedBox(height: 10),
          TextField(
            controller: budget,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Proposed budget (Optional, defaults to request budget)',
              hintText: request.budgetAmount.toString(),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () async {
              final proposed = int.tryParse(budget.text);
              final result = await CreatorLoopScope.of(context).applyToHubRequest(
                request,
                message: message.text,
                portfolioLinks: portfolio.text,
                expectedDelivery: delivery.text,
                proposedBudget: proposed,
              );
              if (context.mounted) {
                Navigator.pop(sheetContext);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.message)));
              }
            },
            icon: const Icon(Icons.send),
            label: const Text('Send application'),
          ),
        ],
      ),
    ),
  );
}

void _showSubmitWorkSheet(BuildContext context, HubRequest request) {
  final content = TextEditingController();
  final notes = TextEditingController();
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(controller: content, minLines: 3, maxLines: 6, decoration: InputDecoration(labelText: request.type.submissionLabel)),
          const SizedBox(height: 10),
          TextField(controller: notes, minLines: 2, maxLines: 4, decoration: const InputDecoration(labelText: 'Notes')),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () async {
              await CreatorLoopScope.of(context).submitHubWork(request, content.text, notes.text);
              if (context.mounted) Navigator.pop(sheetContext);
            },
            icon: const Icon(Icons.upload_file),
            label: const Text('Submit work'),
          ),
        ],
      ),
    ),
  );
}

void _showCompleteSheet(BuildContext context, HubRequest request) {
  final reviewController = TextEditingController();
  var quality = 5;
  var communication = 5;
  var delivery = 5;
  
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setSheetState) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Complete Request & Rate Helper', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              const Text('Provide ratings and a short review to complete the job. This updates the helper\'s reputation score and releases credits from escrow.', style: TextStyle(color: _muted, fontSize: 13)),
              const SizedBox(height: 16),
              
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Quality of Work', style: TextStyle(fontWeight: FontWeight.bold)),
                  Row(
                    children: List.generate(5, (index) {
                      final star = index + 1;
                      return IconButton(
                        icon: Icon(star <= quality ? Icons.star : Icons.star_border, color: _orange),
                        onPressed: () => setSheetState(() => quality = star),
                      );
                    }),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Communication', style: TextStyle(fontWeight: FontWeight.bold)),
                  Row(
                    children: List.generate(5, (index) {
                      final star = index + 1;
                      return IconButton(
                        icon: Icon(star <= communication ? Icons.star : Icons.star_border, color: _orange),
                        onPressed: () => setSheetState(() => communication = star),
                      );
                    }),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('On-Time Delivery', style: TextStyle(fontWeight: FontWeight.bold)),
                  Row(
                    children: List.generate(5, (index) {
                      final star = index + 1;
                      return IconButton(
                        icon: Icon(star <= delivery ? Icons.star : Icons.star_border, color: _orange),
                        onPressed: () => setSheetState(() => delivery = star),
                      );
                    }),
                  ),
                ],
              ),
              
              const SizedBox(height: 10),
              TextField(
                controller: reviewController,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Short Review',
                  hintText: 'Share your experience working with this creator...',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  await CreatorLoopScope.of(context).completeHubRequest(
                    request,
                    quality: quality,
                    communication: communication,
                    delivery: delivery,
                    review: reviewController.text,
                  );
                  if (context.mounted) {
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Request completed, review submitted, and escrow released.')),
                    );
                  }
                },
                child: const Text('Approve & Release Escrow'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = CreatorLoopScope.of(context);
    final user = state.currentUser;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _PageTitle(
          title: 'Profile',
          subtitle: 'Creator identity, credits, trust, and safety status.',
        ),
        const SizedBox(height: 10),
        const _BackendStatus(),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      user.name,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    if (user.isPremium) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [_purple, Color(0xffc084fc)],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'PRO',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Text(user.channelLink, style: const TextStyle(color: _muted)),
                const SizedBox(height: 14),
                _MetricStrip(
                  metrics: [
                    _Metric('Level', 'Lvl ${user.creatorLevel}'),
                    _Metric('Streak', '${user.dailyStreak} Days 🔥'),
                    _Metric('Credits', '${user.credits}'),
                    _Metric('Trust', '${user.trustScore}'),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Chip(user.niche, Icons.category_outlined),
                    _Chip(user.language, Icons.translate_outlined),
                  ],
                ),
                const SizedBox(height: 14),
                if (user.isAdmin) ...[
                  OutlinedButton.icon(
                    onPressed: () => Navigator.pushNamed(context, '/admin'),
                    icon: const Icon(Icons.admin_panel_settings),
                    label: const Text('Open admin moderation'),
                  ),
                  const SizedBox(height: 12),
                ],
                ElevatedButton.icon(
                  onPressed: () async {
                    await state.resetWatchHistory();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Watch history reset! All videos are now unwatched.',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.refresh, color: Colors.amber),
                  label: const Text(
                    'Reset Watch History (Dev)',
                    style: TextStyle(color: Colors.amber),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff1e1b4b),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    state.logout();
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  icon: const Icon(Icons.logout, color: Colors.redAccent),
                  label: const Text(
                    'Log out',
                    style: TextStyle(color: Colors.redAccent),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const _SafetyNote(),
      ],
    );
  }
}

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = CreatorLoopScope.of(context);

    // Enforce email-only login and admin checks. Redirect to /login if not admin or not logged in.
    if (state.authSubject.isEmpty || !state.authSubject.startsWith('email|') || !state.currentUser.isAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final reported = state.videos.where((v) => v.reports > 0).toList();
    final suspicious = state.profiles.where((p) => p.suspicious).toList();
    final reportedRequests = state.hubRequests.where((r) => r.reportsCount > 0).toList();
    final disputes = state.hubDisputes.where((d) => d.status == 'open').toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Admin moderation')),
      body: _PageWidth(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _PageTitle(
              title: 'Reported videos',
              subtitle: 'Approve, pause, or reject content that may be spam.',
            ),
            const SizedBox(height: 12),
            if (reported.isEmpty) const _EmptyState(text: 'No reports yet.'),
            ...reported.map(
              (video) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      _Chip('${video.reports} reports', Icons.flag),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          FilledButton.tonal(
                            onPressed: () =>
                                state.moderate(video, VideoStatus.active),
                            child: const Text('Approve'),
                          ),
                          OutlinedButton(
                            onPressed: () =>
                                state.moderate(video, VideoStatus.paused),
                            child: const Text('Pause'),
                          ),
                          OutlinedButton(
                            onPressed: () =>
                                state.moderate(video, VideoStatus.rejected),
                            child: const Text('Reject'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const _PageTitle(
              title: 'Reported Hub Requests',
              subtitle: 'Review or block marketplace service postings.',
            ),
            const SizedBox(height: 12),
            if (reportedRequests.isEmpty) const _EmptyState(text: 'No reported requests.'),
            ...reportedRequests.map((req) => Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(req.title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 6),
                    _Chip('${req.reportsCount} reports', Icons.flag),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        FilledButton.tonal(
                          onPressed: () => state.moderateHubRequest(req, 'approve'),
                          child: const Text('Approve & Dismiss'),
                        ),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent),
                          onPressed: () => state.moderateHubRequest(req, 'block'),
                          child: const Text('Block Request'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )),
            const SizedBox(height: 24),
            const _PageTitle(
              title: 'Open Escrow Disputes',
              subtitle: 'Review dispute reasons and release or refund escrow credits.',
            ),
            const SizedBox(height: 12),
            if (disputes.isEmpty) const _EmptyState(text: 'No open disputes.'),
            ...disputes.map((dispute) {
              final req = state.hubRequests.firstWhere((r) => r.id == dispute.requestId);
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Job: ${req.title}', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text('Dispute Reason: ${dispute.reason}', style: const TextStyle(color: _muted)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _resolveDisputeDialog(context, dispute, 'requester'),
                              child: const Text('Refund Requester'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => _resolveDisputeDialog(context, dispute, 'helper'),
                              child: const Text('Pay Helper'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 24),
            const _PageTitle(
              title: 'Suspicious users',
              subtitle: 'Lower feed priority until trust improves.',
            ),
            const SizedBox(height: 12),
            ...suspicious.map(
              (profile) => ListTile(
                tileColor: _surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                leading: const Icon(Icons.warning_amber),
                title: Text(profile.name),
                subtitle: Text(
                  '${profile.niche} • trust ${profile.trustScore}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _resolveDisputeDialog(BuildContext context, HubDispute dispute, String resolution) {
    final noteController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(resolution == 'helper' ? 'Release Escrow to Helper' : 'Refund Escrow to Requester'),
        content: TextField(
          controller: noteController,
          decoration: const InputDecoration(labelText: 'Resolution note (reason)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              if (noteController.text.trim().isEmpty) return;
              await CreatorLoopScope.of(context).resolveHubDispute(dispute, resolution, noteController.text);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dispute resolved.')));
            },
            child: const Text('Resolve'),
          ),
        ],
      ),
    );
  }
}

class _PageWidth extends StatelessWidget {
  const _PageWidth({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: min(760, constraints.maxWidth),
            height: constraints.maxHeight,
            child: child,
          ),
        );
      },
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            gradient: const LinearGradient(colors: [_orange, _purple]),
          ),
          child: const Icon(Icons.loop, color: Colors.white, size: 30),
        ),
        const SizedBox(height: 16),
        Text('CreatorLoop', style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 6),
        const Text(
          'AI-powered creator discovery and feedback',
          style: TextStyle(color: _muted),
        ),
      ],
    );
  }
}

class _PageTitle extends StatelessWidget {
  const _PageTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: _muted)),
      ],
    );
  }
}

class _MetricStrip extends StatelessWidget {
  const _MetricStrip({required this.metrics});

  final List<_Metric> metrics;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: metrics
          .map(
            (metric) => Container(
              constraints: const BoxConstraints(minWidth: 96),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _surface2,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xff303043)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    metric.label,
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    metric.value,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _Metric {
  const _Metric(this.label, this.value);

  final String label;
  final String value;
}

class _Chip extends StatelessWidget {
  const _Chip(this.text, this.icon);

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xffE5E5E7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.black87),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        SegmentedButton<int>(
          segments: List.generate(
            5,
            (index) =>
                ButtonSegment(value: index + 1, label: Text('${index + 1}')),
          ),
          selected: {value},
          onSelectionChanged: (selection) => onChanged(selection.first),
        ),
      ],
    );
  }
}

class _SafetyNote extends StatelessWidget {
  const _SafetyNote();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(14),
        child: Text(
          'CreatorLoop tracks only in-app engagement. Exposure credits improve placement inside this app and never promise YouTube views, subscribers, ranking, or metrics.',
          style: TextStyle(color: _muted),
        ),
      ),
    );
  }
}

class _BackendStatus extends StatelessWidget {
  const _BackendStatus();

  @override
  Widget build(BuildContext context) {
    final state = CreatorLoopScope.of(context);
    final label = state.backendLoading
        ? 'Convex connecting'
        : state.backendConnected
        ? 'Convex live'
        : 'Local fallback';
    final iconColor = state.backendConnected
        ? const Color(0xffFF5722)
        : const Color(0xff7e7576);
    final icon = state.backendConnected
        ? Icons.cloud
        : Icons.cloud_off;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: iconColor),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xff5d5e63),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Text(text, style: const TextStyle(color: _muted)),
      ),
    );
  }
}

enum VideoStatus {
  active('active'),
  paused('paused'),
  rejected('rejected');

  const VideoStatus(this.label);

  final String label;

  static VideoStatus fromLabel(String? label) {
    return VideoStatus.values.firstWhere(
      (status) => status.label == label,
      orElse: () => VideoStatus.active,
    );
  }
}

enum EngagementMode {
  quick('quick', 'Quick Exposure', 'Lightweight discovery', Icons.flash_on),
  standard('standard', 'Standard Exposure', 'Balanced watch', Icons.visibility),
  deep(
    'deep',
    'Deep Engagement',
    'More attention + feedback',
    Icons.rate_review,
  );

  const EngagementMode(this.label, this.title, this.description, this.icon);

  final String label;
  final String title;
  final String description;
  final IconData icon;

  static EngagementMode fromLabel(String? label) {
    return EngagementMode.values.firstWhere(
      (mode) => mode.label == label,
      orElse: () => EngagementMode.quick,
    );
  }
}

enum CampaignStatus {
  draft('draft'),
  active('active'),
  paused('paused'),
  completed('completed');

  const CampaignStatus(this.label);

  final String label;

  static CampaignStatus fromLabel(String? label) {
    return CampaignStatus.values.firstWhere(
      (status) => status.label == label,
      orElse: () => CampaignStatus.active,
    );
  }
}

enum HubRequestType {
  thumbnail('thumbnail', 'Thumbnail', Icons.image, 'Thumbnail image URL or upload link'),
  title('title', 'Title', Icons.title, '3-5 title options'),
  hook('hook', 'Hook', Icons.bolt, 'Hook suggestions'),
  script('script', 'Script', Icons.description, 'Improved script'),
  editing('editing', 'Editing', Icons.movie_creation_outlined, 'Delivery/file link'),
  collaboration('collaboration', 'Collaboration', Icons.handshake, 'Collaboration proposal');

  const HubRequestType(this.label, this.titleText, this.icon, this.submissionLabel);
  final String label;
  final String titleText;
  final IconData icon;
  final String submissionLabel;
}

enum HubBudgetType {
  credits('credits', 'Credits'),
  cash('cash', 'Cash external');

  const HubBudgetType(this.label, this.title);
  final String label;
  final String title;
}

enum HubRequestStatus {
  open('open'),
  inProgress('in_progress'),
  submitted('submitted'),
  completed('completed'),
  cancelled('cancelled'),
  disputed('disputed');

  const HubRequestStatus(this.label);
  final String label;
}

enum HubApplicationStatus {
  pending('pending'),
  accepted('accepted'),
  rejected('rejected');

  const HubApplicationStatus(this.label);
  final String label;
}

enum HubSubmissionStatus {
  submitted('submitted'),
  revisionRequested('revision_requested'),
  approved('approved');

  const HubSubmissionStatus(this.label);
  final String label;
}

class HubRequest {
  HubRequest({
    required this.id,
    required this.creatorId,
    required this.type,
    this.linkedVideoId,
    required this.title,
    required this.description,
    required this.niche,
    required this.language,
    required this.budgetType,
    required this.budgetAmount,
    required this.deadline,
    required this.requirements,
    required this.status,
    this.acceptedApplicationId,
    this.helperId,
    this.escrowCredits = 0,
    this.reportsCount = 0,
    required this.createdAt,
  });

  final String id;
  final String creatorId;
  final HubRequestType type;
  final String? linkedVideoId;
  final String title;
  final String description;
  final String niche;
  final String language;
  final HubBudgetType budgetType;
  final int budgetAmount;
  final DateTime deadline;
  final String requirements;
  HubRequestStatus status;
  String? acceptedApplicationId;
  String? helperId;
  int escrowCredits;
  int reportsCount;
  final DateTime createdAt;

  factory HubRequest.fromJson(Map<String, dynamic> json) {
    return HubRequest(
      id: json['_id'].toString(),
      creatorId: json['creatorId'].toString(),
      type: HubRequestType.values.firstWhere(
        (e) => e.label == json['requestType'],
        orElse: () => HubRequestType.thumbnail,
      ),
      linkedVideoId: json['linkedVideoId']?.toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      niche: (json['niche'] ?? '').toString(),
      language: (json['language'] ?? '').toString(),
      budgetType: HubBudgetType.values.firstWhere(
        (e) => e.label == json['budgetType'],
        orElse: () => HubBudgetType.credits,
      ),
      budgetAmount: (json['budgetAmount'] as num? ?? 0).toInt(),
      deadline: DateTime.tryParse(json['deadline']?.toString() ?? '') ?? DateTime.now(),
      requirements: (json['requirements'] ?? '').toString(),
      status: HubRequestStatus.values.firstWhere(
        (e) => e.label == json['status'],
        orElse: () => HubRequestStatus.open,
      ),
      acceptedApplicationId: json['acceptedApplicationId']?.toString(),
      helperId: json['helperId']?.toString(),
      escrowCredits: (json['escrowCredits'] as num? ?? 0).toInt(),
      reportsCount: (json['reportsCount'] as num? ?? 0).toInt(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class HubApplication {
  HubApplication({
    required this.id,
    required this.requestId,
    required this.applicantId,
    required this.message,
    required this.portfolioLinks,
    required this.expectedDelivery,
    this.proposedBudget,
    required this.status,
    required this.createdAt,
  });
  final String id;
  final String requestId;
  final String applicantId;
  final String message;
  final String portfolioLinks;
  final String expectedDelivery;
  final int? proposedBudget;
  HubApplicationStatus status;
  final DateTime createdAt;

  factory HubApplication.fromJson(Map<String, dynamic> json) {
    return HubApplication(
      id: json['_id'].toString(),
      requestId: json['requestId'].toString(),
      applicantId: json['applicantId'].toString(),
      message: (json['message'] ?? '').toString(),
      portfolioLinks: (json['portfolioLinks'] ?? '').toString(),
      expectedDelivery: (json['expectedDelivery'] ?? '').toString(),
      proposedBudget: json['proposedBudget'] != null ? (json['proposedBudget'] as num).toInt() : null,
      status: HubApplicationStatus.values.firstWhere(
        (e) => e.label == json['status'],
        orElse: () => HubApplicationStatus.pending,
      ),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class HubSubmission {
  HubSubmission({
    required this.id,
    required this.requestId,
    required this.helperId,
    required this.content,
    required this.notes,
    required this.status,
    required this.createdAt,
  });
  final String id;
  final String requestId;
  final String helperId;
  final String content;
  final String notes;
  HubSubmissionStatus status;
  final DateTime createdAt;

  factory HubSubmission.fromJson(Map<String, dynamic> json) {
    return HubSubmission(
      id: json['_id'].toString(),
      requestId: json['requestId'].toString(),
      helperId: json['helperId'].toString(),
      content: (json['content'] ?? '').toString(),
      notes: (json['notes'] ?? '').toString(),
      status: HubSubmissionStatus.values.firstWhere(
        (e) => e.label == json['status'],
        orElse: () => HubSubmissionStatus.submitted,
      ),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class HubReview {
  HubReview({
    required this.id,
    required this.requestId,
    required this.reviewerId,
    required this.helperId,
    required this.qualityRating,
    required this.communicationRating,
    required this.deliveryRating,
    required this.review,
    required this.createdAt,
  });
  final String id;
  final String requestId;
  final String reviewerId;
  final String helperId;
  final int qualityRating;
  final int communicationRating;
  final int deliveryRating;
  final String review;
  final DateTime createdAt;
  double get averageRating => (qualityRating + communicationRating + deliveryRating) / 3;

  factory HubReview.fromJson(Map<String, dynamic> json) {
    return HubReview(
      id: json['_id'].toString(),
      requestId: json['requestId'].toString(),
      reviewerId: json['reviewerId'].toString(),
      helperId: json['helperId'].toString(),
      qualityRating: (json['qualityRating'] as num? ?? 5).toInt(),
      communicationRating: (json['communicationRating'] as num? ?? 5).toInt(),
      deliveryRating: (json['deliveryRating'] as num? ?? 5).toInt(),
      review: (json['review'] ?? '').toString(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class HubDispute {
  HubDispute({
    required this.id,
    required this.requestId,
    required this.openedById,
    required this.reason,
    required this.status,
    required this.createdAt,
  });
  final String id;
  final String requestId;
  final String openedById;
  final String reason;
  final String status;
  final DateTime createdAt;

  factory HubDispute.fromJson(Map<String, dynamic> json) {
    return HubDispute(
      id: json['_id'].toString(),
      requestId: json['requestId'].toString(),
      openedById: json['openedById'].toString(),
      reason: (json['reason'] ?? '').toString(),
      status: (json['status'] ?? 'open').toString(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class CreatorNotification {
  CreatorNotification({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.body,
    required this.createdAt,
  });
  final String id;
  final String userId;
  final String type;
  final String title;
  final String body;
  final DateTime createdAt;

  factory CreatorNotification.fromJson(Map<String, dynamic> json) {
    return CreatorNotification(
      id: json['_id'].toString(),
      userId: json['userId'].toString(),
      type: (json['type'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class HubApplicationMessage {
  HubApplicationMessage({
    required this.id,
    required this.applicationId,
    required this.senderId,
    required this.text,
    required this.createdAt,
  });
  final String id;
  final String applicationId;
  final String senderId;
  final String text;
  final DateTime createdAt;

  factory HubApplicationMessage.fromJson(Map<String, dynamic> json) {
    return HubApplicationMessage(
      id: json['_id'].toString(),
      applicationId: json['applicationId'].toString(),
      senderId: json['senderId'].toString(),
      text: (json['text'] ?? '').toString(),
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

class Profile {
  Profile({
    required this.id,
    required this.name,
    required this.niche,
    required this.language,
    required this.channelLink,
    required this.credits,
    required this.trustScore,
    this.isAdmin = false,
    this.suspicious = false,
    this.creatorLevel = 1,
    this.dailyStreak = 0,
    this.isPremium = false,
    this.jobsCompleted = 0,
    this.averageRating = 0.0,
    this.onTimeDeliveryRate = 1.0,
    this.revisionRate = 0.0,
    this.disputeCount = 0,
    this.portfolioCount = 0,
  });

  final String id;
  final String name;
  final String niche;
  final String language;
  final String channelLink;
  int credits;
  int trustScore;
  bool isAdmin;
  bool suspicious;
  int creatorLevel;
  int dailyStreak;
  bool isPremium;
  int jobsCompleted;
  double averageRating;
  double onTimeDeliveryRate;
  double revisionRate;
  int disputeCount;
  int portfolioCount;

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['_id'].toString(),
      name: (json['name'] ?? '').toString(),
      niche: (json['niche'] ?? '').toString(),
      language: (json['language'] ?? '').toString(),
      channelLink: (json['youtubeChannelLink'] ?? '').toString(),
      credits: (json['creditsBalance'] as num? ?? 0).toInt(),
      trustScore: (json['trustScore'] as num? ?? 80).toInt(),
      isAdmin: json['isAdmin'] == true,
      suspicious: json['suspicious'] == true,
      creatorLevel: (json['creatorLevel'] as num? ?? 1).toInt(),
      dailyStreak: (json['dailyStreak'] as num? ?? 0).toInt(),
      isPremium: json['isPremium'] == true,
      jobsCompleted: (json['jobsCompleted'] as num? ?? 0).toInt(),
      averageRating: (json['averageRating'] as num? ?? 0.0).toDouble(),
      onTimeDeliveryRate: (json['onTimeDeliveryRate'] as num? ?? 1.0).toDouble(),
      revisionRate: (json['revisionRate'] as num? ?? 0.0).toDouble(),
      disputeCount: (json['disputeCount'] as num? ?? 0).toInt(),
      portfolioCount: (json['portfolioCount'] as num? ?? 0).toInt(),
    );
  }
}

class CreatorVideo {
  CreatorVideo({
    required this.id,
    required this.ownerId,
    required this.videoUrl,
    required this.videoId,
    required this.title,
    required this.niche,
    required this.language,
    required this.description,
    this.thumbnailUrl = '',
    this.channelName = '',
    this.publishedAt = '',
    this.feedbackGoal = '',
    required this.status,
    required this.requiredFeedback,
    required this.declaredDurationSeconds,
    this.inAppEngagements = 0,
    this.boostCredits = 0,
    this.reports = 0,
    this.boostTier = 0,
    this.aiScore = 75,
    this.engagementMode = EngagementMode.quick,
    int? baseRequiredSeconds,
    int? requiredWatchSecondsValue,
    this.targetEngagements = 25,
    int? deliveredEngagements,
    this.campaignBudgetCredits = 25,
    this.remainingBudgetCredits = 25,
    this.campaignStatus = CampaignStatus.active,
    this.completionRate = 0,
    this.avgSessionQualityScore = 0,
    this.avgFeedbackQualityScore = 0,
  }) : baseRequiredSeconds =
           baseRequiredSeconds ??
           baseRequiredWatchSeconds(declaredDurationSeconds),
       requiredWatchSecondsValue =
           requiredWatchSecondsValue ??
           engagementRequiredWatchSeconds(
             declaredDurationSeconds,
             engagementMode,
           ),
       deliveredEngagements = deliveredEngagements ?? inAppEngagements;

  final String id;
  final String ownerId;
  final String videoUrl;
  final String videoId;
  final String title;
  final String niche;
  final String language;
  final String description;
  final String thumbnailUrl;
  final String channelName;
  final String publishedAt;
  final String feedbackGoal;
  VideoStatus status;
  final bool requiredFeedback;
  final int declaredDurationSeconds;
  int inAppEngagements;
  int boostCredits;
  int reports;
  int boostTier;
  int aiScore;
  final EngagementMode engagementMode;
  final int baseRequiredSeconds;
  final int requiredWatchSecondsValue;
  final int targetEngagements;
  int deliveredEngagements;
  int campaignBudgetCredits;
  int remainingBudgetCredits;
  CampaignStatus campaignStatus;
  double completionRate;
  int avgSessionQualityScore;
  int avgFeedbackQualityScore;

  factory CreatorVideo.fromJson(Map<String, dynamic> json) {
    return CreatorVideo(
      id: json['_id'].toString(),
      ownerId: json['ownerId'].toString(),
      videoUrl: (json['videoUrl'] ?? '').toString(),
      videoId: (json['videoId'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      niche: (json['niche'] ?? '').toString(),
      language: (json['language'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      thumbnailUrl: (json['thumbnailUrl'] ?? '').toString(),
      channelName: (json['channelName'] ?? '').toString(),
      publishedAt: (json['publishedAt'] ?? '').toString(),
      feedbackGoal: (json['feedbackGoal'] ?? '').toString(),
      status: VideoStatus.fromLabel(json['status']?.toString()),
      requiredFeedback: json['requiredFeedback'] == true,
      declaredDurationSeconds: (json['declaredDurationSeconds'] as num? ?? 90)
          .toInt(),
      inAppEngagements: (json['inAppEngagements'] as num? ?? 0).toInt(),
      boostCredits: (json['boostCredits'] as num? ?? 0).toInt(),
      reports: (json['reportsCount'] as num? ?? 0).toInt(),
      boostTier: (json['boostTier'] as num? ?? 0).toInt(),
      aiScore: (json['aiScore'] as num? ?? 75).toInt(),
      engagementMode: EngagementMode.fromLabel(
        json['engagementMode']?.toString(),
      ),
      baseRequiredSeconds: (json['baseRequiredSeconds'] as num?)?.toInt(),
      requiredWatchSecondsValue: (json['requiredWatchSeconds'] as num?)
          ?.toInt(),
      targetEngagements: (json['targetEngagements'] as num? ?? 25).toInt(),
      deliveredEngagements: (json['deliveredEngagements'] as num?)?.toInt(),
      campaignBudgetCredits: (json['campaignBudgetCredits'] as num? ?? 0)
          .toInt(),
      remainingBudgetCredits: (json['remainingBudgetCredits'] as num? ?? 0)
          .toInt(),
      campaignStatus: CampaignStatus.fromLabel(
        json['campaignStatus']?.toString(),
      ),
      completionRate: (json['completionRate'] as num? ?? 0).toDouble(),
      avgSessionQualityScore: (json['avgSessionQualityScore'] as num? ?? 0)
          .toInt(),
      avgFeedbackQualityScore: (json['avgFeedbackQualityScore'] as num? ?? 0)
          .toInt(),
    );
  }
}

class CreatorFeedback {
  CreatorFeedback({
    required this.id,
    required this.videoId,
    required this.authorId,
    required this.hookRating,
    required this.titleRating,
    required this.wouldContinue,
    required this.text,
    required this.meaningful,
  });

  final String id;
  final String videoId;
  final String authorId;
  final int hookRating;
  final int titleRating;
  final bool wouldContinue;
  final String text;
  final bool meaningful;

  factory CreatorFeedback.fromJson(Map<String, dynamic> json) {
    return CreatorFeedback(
      id: json['_id'].toString(),
      videoId: json['videoId'].toString(),
      authorId: json['authorId'].toString(),
      hookRating: (json['hookRating'] as num? ?? 0).toInt(),
      titleRating: (json['titleRating'] as num? ?? 0).toInt(),
      wouldContinue: json['wouldContinue'] == true,
      text: (json['text'] ?? '').toString(),
      meaningful: json['meaningful'] == true,
    );
  }
}

class CreatorInsight {
  const CreatorInsight({
    required this.hookScore,
    required this.commonFeedback,
    required this.suggestions,
  });

  final double hookScore;
  final List<String> commonFeedback;
  final List<String> suggestions;

  static CreatorInsight from(
    CreatorVideo video,
    List<CreatorFeedback> feedback,
  ) {
    if (feedback.isEmpty) {
      final fallbackScore = (video.avgSessionQualityScore / 10).clamp(5, 8.5);
      return CreatorInsight(
        hookScore: fallbackScore.toDouble(),
        commonFeedback: const [
          'No feedback pattern yet',
          'Campaign needs more qualified viewers',
        ],
        suggestions: const [
          'Collect at least 3 feedback entries',
          'Use Deep Engagement when you need detailed notes',
        ],
      );
    }

    final hookAverage = avg(feedback.map((f) => f.hookRating));
    final titleAverage = avg(feedback.map((f) => f.titleRating));
    final continueRate =
        feedback.where((f) => f.wouldContinue).length / feedback.length;
    final completionLift = video.completionRate.clamp(0, 1) * 1.5;
    final hookScore = (hookAverage * 1.2 + continueRate * 2.5 + completionLift)
        .clamp(1, 10)
        .toDouble();

    final text = feedback.map((f) => f.text.toLowerCase()).join(' ');
    final common = <String>[];
    final suggestions = <String>[];

    if (hookAverage < 3.5 || _containsAny(text, ['slow', 'boring', 'late'])) {
      common.add('Opening hook feels slow');
      suggestions.add('Show the strongest result in the first 2 seconds');
    }
    if (titleAverage < 3.5 || _containsAny(text, ['title', 'promise'])) {
      common.add('Title promise needs sharper alignment');
      suggestions.add('Rewrite the title around one clear curiosity gap');
    }
    if (_containsAny(text, ['thumbnail', 'cover', 'text'])) {
      common.add('Thumbnail or on-screen text is unclear');
      suggestions.add('Use fewer words and one stronger visual focal point');
    }
    if (_containsAny(text, ['pace', 'cut', 'editing', 'faster'])) {
      common.add('Pacing can be tighter');
      suggestions.add('Trim pauses and use faster cuts before the payoff');
    }
    if (continueRate < .5) {
      common.add('Many viewers would not continue watching');
      suggestions.add('Move the payoff earlier and remove setup friction');
    }
    if (common.isEmpty) {
      common.add('Viewers respond well to the core idea');
      common.add('Hook and title are performing consistently');
    }
    if (suggestions.isEmpty) {
      suggestions.add('Test a stronger first line against this version');
      suggestions.add(
        'Keep the current structure and improve thumbnail clarity',
      );
    }

    return CreatorInsight(
      hookScore: hookScore,
      commonFeedback: common,
      suggestions: suggestions,
    );
  }
}

class WatchRecord {
  WatchRecord({
    required this.id,
    required this.videoId,
    required this.viewerId,
    required this.watchedSeconds,
    required this.rewarded,
    this.activeWatchSeconds,
    this.requiredWatchSeconds,
    this.completedAt,
    this.validationMethod,
  });

  final String id;
  final String videoId;
  final String viewerId;
  final int watchedSeconds;
  final bool rewarded;
  final int? activeWatchSeconds;
  final int? requiredWatchSeconds;
  final String? completedAt;
  final String? validationMethod;

  factory WatchRecord.fromJson(Map<String, dynamic> json) {
    return WatchRecord(
      id: json['_id'].toString(),
      videoId: json['videoId'].toString(),
      viewerId: json['viewerId'].toString(),
      watchedSeconds: (json['watchedSeconds'] as num? ?? 0).toInt(),
      rewarded: json['rewarded'] == true,
      activeWatchSeconds: json['activeWatchSeconds'] != null
          ? (json['activeWatchSeconds'] as num).toInt()
          : null,
      requiredWatchSeconds: json['requiredWatchSeconds'] != null
          ? (json['requiredWatchSeconds'] as num).toInt()
          : null,
      completedAt: json['completedAt']?.toString(),
      validationMethod: json['validationMethod']?.toString(),
    );
  }
}

class CreditTransaction {
  CreditTransaction(this.id, this.userId, this.amount, this.kind, this.reason);

  final String id;
  final String userId;
  final int amount;
  final String kind;
  final String reason;

  factory CreditTransaction.fromJson(Map<String, dynamic> json) {
    return CreditTransaction(
      json['_id'].toString(),
      json['userId'].toString(),
      (json['amount'] as num? ?? 0).toInt(),
      (json['kind'] ?? '').toString(),
      (json['reason'] ?? '').toString(),
    );
  }
}

class SubmitResult {
  SubmitResult(this.ok, this.message);

  final bool ok;
  final String message;
}

String? extractYouTubeVideoId(String rawUrl) {
  final trimmed = rawUrl.trim();
  if (RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(trimmed)) {
    return trimmed;
  }
  final uri = Uri.tryParse(trimmed);
  if (uri == null) return null;
  final host = uri.host.replaceFirst('www.', '');
  if (host == 'youtu.be' && uri.pathSegments.isNotEmpty) {
    return _validVideoId(uri.pathSegments.first);
  }
  if (!host.endsWith('youtube.com')) return null;
  if (uri.pathSegments.contains('shorts')) {
    final index = uri.pathSegments.indexOf('shorts');
    if (uri.pathSegments.length > index + 1) {
      return _validVideoId(uri.pathSegments[index + 1]);
    }
  }
  if (uri.pathSegments.contains('embed')) {
    final index = uri.pathSegments.indexOf('embed');
    if (uri.pathSegments.length > index + 1) {
      return _validVideoId(uri.pathSegments[index + 1]);
    }
  }
  if (uri.pathSegments.contains('v')) {
    final index = uri.pathSegments.indexOf('v');
    if (uri.pathSegments.length > index + 1) {
      return _validVideoId(uri.pathSegments[index + 1]);
    }
  }
  return _validVideoId(uri.queryParameters['v']);
}

String? _validVideoId(String? value) {
  if (value == null) return null;
  final clean = value.trim();
  final valid = RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(clean);
  return valid ? clean : null;
}

double avg(Iterable<int> values) {
  if (values.isEmpty) return 0;
  return values.reduce((a, b) => a + b) / values.length;
}

bool _containsAny(String text, List<String> needles) {
  return needles.any(text.contains);
}

String formatShortDate(DateTime date) {
  return '${date.month}/${date.day}';
}

extension NullableIterableX<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
  T? get lastOrNull => isEmpty ? null : last;
}

int engagementCreditCost(EngagementMode mode) {
  return switch (mode) {
    EngagementMode.quick => 1,
    EngagementMode.standard => 2,
    EngagementMode.deep => 4,
  };
}

int engagementCreditReward(EngagementMode mode) {
  return mode == EngagementMode.deep ? 2 : 1;
}

int baseRequiredWatchSeconds(int durationSeconds) {
  final duration = max(1, durationSeconds);
  double percentage = .20;
  int minimum = 120;
  int cap = 300;
  if (duration < 30) {
    percentage = .80;
    minimum = 8;
    cap = 22;
  } else if (duration < 60) {
    percentage = .70;
    minimum = 18;
    cap = 40;
  } else if (duration < 180) {
    percentage = .55;
    minimum = 35;
    cap = 90;
  } else if (duration <= 600) {
    percentage = .35;
    minimum = 75;
    cap = 180;
  }
  final computed = (duration * percentage).ceil();
  return min((duration * .90).ceil(), max(minimum, min(computed, cap)));
}

int engagementRequiredWatchSeconds(int durationSeconds, EngagementMode mode) {
  final base = baseRequiredWatchSeconds(durationSeconds);
  final multiplier = switch (mode) {
    EngagementMode.quick => .75,
    EngagementMode.standard => 1.0,
    EngagementMode.deep => 1.4,
  };
  final cap = switch (mode) {
    EngagementMode.quick => 120,
    EngagementMode.standard => 240,
    EngagementMode.deep => 360,
  };
  return min(cap, (base * multiplier).ceil());
}

int requiredWatchSeconds(
  int durationSeconds, [
  EngagementMode mode = EngagementMode.standard,
]) {
  return engagementRequiredWatchSeconds(durationSeconds, mode);
}

String watchThresholdLabel(int durationSeconds) {
  if (durationSeconds < 60) return '75% of duration';
  if (durationSeconds < 180) return '60% of duration';
  if (durationSeconds <= 600) return '50% of duration';
  return 'minimum 5 minutes';
}

String formatDuration(int seconds) {
  if (seconds < 60) return '${seconds}s';
  final minutes = seconds ~/ 60;
  final remainingSeconds = seconds % 60;
  if (remainingSeconds == 0) return '${minutes}m';
  return '${minutes}m ${remainingSeconds}s';
}
