import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/api/api_client.dart';
import '../../data/datasources/remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/reel_repository_impl.dart';
import '../../data/repositories/social_repository_impl.dart';
import '../../core/errors/error_handler.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/entities/lesson_entity.dart';
import '../../domain/entities/reel_entity.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

/// Currently selected bottom-nav tab index (used to pause the feed off-screen).
final selectedTabProvider = StateProvider<int>((ref) => 0);

final secureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(),
);

final remoteDataSourceProvider = Provider<RemoteDataSource>(
  (ref) => RemoteDataSource(ref.read(apiClientProvider)),
);

final authRepositoryProvider = Provider<AuthRepositoryImpl>(
  (ref) => AuthRepositoryImpl(
    ref.read(remoteDataSourceProvider),
    ref.read(secureStorageProvider),
  ),
);

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(ref.read(authRepositoryProvider)),
);

final feedProvider = StateNotifierProvider<FeedNotifier, FeedState>(
  (ref) => FeedNotifier(ref.read(remoteDataSourceProvider)),
);

final reelRepositoryProvider = Provider<ReelRepositoryImpl>(
  (ref) => ReelRepositoryImpl(ref.read(remoteDataSourceProvider)),
);

final socialRepositoryProvider = Provider<SocialRepositoryImpl>(
  (ref) => SocialRepositoryImpl(ref.read(remoteDataSourceProvider)),
);

final reelFeedProvider = StateNotifierProvider<ReelFeedNotifier, ReelFeedState>(
  (ref) => ReelFeedNotifier(
    ref.read(reelRepositoryProvider),
    ref.read(socialControllerProvider.notifier),
  ),
);

final courseReelsProvider =
    StateNotifierProvider.family<CourseReelsNotifier, ReelFeedState, String>(
  (ref, courseId) => CourseReelsNotifier(
    ref.read(reelRepositoryProvider),
    ref.read(socialControllerProvider.notifier),
    courseId,
  ),
);

final socialControllerProvider =
    StateNotifierProvider<SocialController, SocialState>(
  (ref) => SocialController(ref.read(socialRepositoryProvider)),
);

final likedReelsProvider = FutureProvider.autoDispose<List<ReelEntity>>((ref) async {
  final reels = await ref.read(socialRepositoryProvider).likes();
  ref.read(socialControllerProvider.notifier).seed(reels);
  return reels;
});

final savedReelsProvider = FutureProvider.autoDispose<List<ReelEntity>>((ref) async {
  final reels = await ref.read(socialRepositoryProvider).bookmarks();
  ref.read(socialControllerProvider.notifier).seed(reels);
  return reels;
});

final creatorDashboardProvider =
    FutureProvider.autoDispose((ref) async {
  final dataSource = ref.read(remoteDataSourceProvider);
  return dataSource.getCreatorDashboard();
});

final creatorAnalyticsProvider =
    FutureProvider.autoDispose((ref) async {
  final dataSource = ref.read(remoteDataSourceProvider);
  return dataSource.getCreatorAnalytics();
});

final creatorVideosProvider = FutureProvider.autoDispose((ref) async {
  final dataSource = ref.read(remoteDataSourceProvider);
  return dataSource.getCreatorVideos();
});

enum AuthStatus { initial, authenticated, unauthenticated, loading }

class AuthState {
  final AuthStatus status;
  final UserEntity? user;
  final String? error;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserEntity? user,
    String? error,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      error: error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepositoryImpl _authRepo;

  AuthNotifier(this._authRepo) : super(const AuthState()) {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final loggedIn = await _authRepo.isLoggedIn();
    if (loggedIn) {
      try {
        final user = await _authRepo.getCurrentUser();
        state = AuthState(status: AuthStatus.authenticated, user: user);
      } catch (_) {
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    } else {
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final user = await _authRepo.login(email, password);
      state = AuthState(status: AuthStatus.authenticated, user: user);
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: parseError(e),
      );
    }
  }

  Future<void> register(
      String username, String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final user =
          await _authRepo.register(username, email, password);
      state = AuthState(status: AuthStatus.authenticated, user: user);
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        error: parseError(e),
      );
    }
  }

  Future<void> logout() async {
    await _authRepo.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}

class FeedState {
  final List<FeedItemEntity> items;
  final bool isLoading;
  final String? error;

  const FeedState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  FeedState copyWith({
    List<FeedItemEntity>? items,
    bool? isLoading,
    String? error,
  }) {
    return FeedState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class FeedNotifier extends StateNotifier<FeedState> {
  final RemoteDataSource _dataSource;

  FeedNotifier(this._dataSource) : super(const FeedState());

  Future<void> loadFeed({int limit = 20}) async {
    state = state.copyWith(isLoading: true);
    try {
      final feedItems = await _dataSource.getFeed(limit: limit);
      print("Feed loaded: ${feedItems.length} items");
      final entities = feedItems
          .map((item) => FeedItemEntity(
                lesson: LessonEntity(
                  id: item.lesson.id,
                  module: item.lesson.module,
                  title: item.lesson.title,
                  description: item.lesson.description,
                  videoUrl: item.lesson.videoUrl,
                  thumbnailUrl: item.lesson.thumbnailUrl,
                  duration: item.lesson.duration,
                  orderIndex: item.lesson.orderIndex,
                  autoGenerated: item.lesson.autoGenerated,
                  aiTags: item.lesson.aiTags,
                  viewCount: item.lesson.viewCount,
                ),
                recommendationScore: item.recommendationScore,
                reason: item.reason,
              ))
          .toList();
      state = FeedState(items: entities);
    } catch (e) {
      state = state.copyWith(error: parseError(e));
    }
  }
}

class CourseFeedState {
  final List<CourseFeedItemEntity> items;
  final bool isLoading;
  final String? error;

  const CourseFeedState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  CourseFeedState copyWith({
    List<CourseFeedItemEntity>? items,
    bool? isLoading,
    String? error,
  }) {
    return CourseFeedState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

final courseFeedProvider =
    StateNotifierProvider<CourseFeedNotifier, CourseFeedState>(
  (ref) => CourseFeedNotifier(ref.read(remoteDataSourceProvider)),
);

class CourseFeedNotifier extends StateNotifier<CourseFeedState> {
  final RemoteDataSource _dataSource;

  CourseFeedNotifier(this._dataSource) : super(const CourseFeedState());

  Future<void> loadCourseFeed({int limit = 10}) async {
    state = state.copyWith(isLoading: true);
    try {
      final feedItems = await _dataSource.getCourseFeed(limit: limit);
      final entities = feedItems
          .map((item) => CourseFeedItemEntity(
                courseId: item.course.id,
                courseTitle: item.course.title,
                courseDescription: item.course.description,
                instructorName: item.course.instructorName,
                category: item.course.category,
                lessonCount: item.course.lessonCount,
                recommendationScore: item.recommendationScore,
                reason: item.reason,
                lessons: item.lessons
                    .map((l) => LessonBriefEntity(
                          id: l.id,
                          title: l.title,
                          videoUrl: l.videoUrl,
                          thumbnailUrl: l.thumbnailUrl,
                          duration: l.duration,
                          orderIndex: l.orderIndex,
                          viewCount: l.viewCount,
                          startOffset: l.startOffset,
                          endOffset: l.endOffset,
                        ))
                    .toList(),
              ))
          .toList();
      state = CourseFeedState(items: entities);
    } catch (e) {
      state = state.copyWith(error: parseError(e));
    }
  }
}

// ────────────────────────── Reels ──────────────────────────

class ReelFeedState {
  final List<ReelEntity> reels;
  final bool isLoading;
  final String? error;

  const ReelFeedState({this.reels = const [], this.isLoading = false, this.error});

  ReelFeedState copyWith({List<ReelEntity>? reels, bool? isLoading, String? error}) {
    return ReelFeedState(
      reels: reels ?? this.reels,
      isLoading: isLoading ?? this.isLoading,
      error: error, // intentionally cleared unless explicitly provided
    );
  }
}

class ReelFeedNotifier extends StateNotifier<ReelFeedState> {
  final ReelRepositoryImpl _repo;
  final SocialController _social;
  ReelFeedNotifier(this._repo, this._social) : super(const ReelFeedState());

  Future<void> load({int limit = 20}) async {
    state = state.copyWith(isLoading: true);
    try {
      final reels = await _repo.getMainFeed(limit: limit);
      _social.seed(reels);
      state = ReelFeedState(reels: reels);
    } catch (e) {
      state = ReelFeedState(error: parseError(e));
    }
  }
}

class CourseReelsNotifier extends StateNotifier<ReelFeedState> {
  final ReelRepositoryImpl _repo;
  final SocialController _social;
  final String courseId;
  CourseReelsNotifier(this._repo, this._social, this.courseId)
      : super(const ReelFeedState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    try {
      final reels = await _repo.getCourseReels(courseId);
      _social.seed(reels);
      state = ReelFeedState(reels: reels);
    } catch (e) {
      state = ReelFeedState(error: parseError(e));
    }
  }
}

// ───────────────────── Social (single source of truth) ─────────────────────

class SocialState {
  final Set<String> liked;
  final Set<String> saved;
  final Map<String, int> likeCounts;

  const SocialState({
    this.liked = const {},
    this.saved = const {},
    this.likeCounts = const {},
  });

  SocialState copyWith({Set<String>? liked, Set<String>? saved, Map<String, int>? likeCounts}) {
    return SocialState(
      liked: liked ?? this.liked,
      saved: saved ?? this.saved,
      likeCounts: likeCounts ?? this.likeCounts,
    );
  }
}

/// Owns liked/saved state app-wide so the feed, course reels and Library all
/// reflect a toggle instantly. Optimistic with rollback on error.
class SocialController extends StateNotifier<SocialState> {
  final SocialRepositoryImpl _repo;
  final Set<String> _tracked = {};
  final Set<String> _inFlight = {};

  SocialController(this._repo) : super(const SocialState());

  /// Record the server-truth for reels we haven't seen yet (won't clobber
  /// ids that already have optimistic local state).
  void seed(Iterable<ReelEntity> reels) {
    final liked = {...state.liked};
    final saved = {...state.saved};
    final counts = {...state.likeCounts};
    var changed = false;
    for (final r in reels) {
      if (_tracked.contains(r.lessonId)) continue;
      _tracked.add(r.lessonId);
      if (r.liked) liked.add(r.lessonId);
      if (r.saved) saved.add(r.lessonId);
      counts[r.lessonId] = r.likeCount;
      changed = true;
    }
    if (changed) state = SocialState(liked: liked, saved: saved, likeCounts: counts);
  }

  bool isLiked(ReelEntity r) =>
      _tracked.contains(r.lessonId) ? state.liked.contains(r.lessonId) : r.liked;
  bool isSaved(ReelEntity r) =>
      _tracked.contains(r.lessonId) ? state.saved.contains(r.lessonId) : r.saved;
  int likeCountOf(ReelEntity r) => state.likeCounts[r.lessonId] ?? r.likeCount;

  Future<void> toggleLike(ReelEntity reel) async {
    final id = reel.lessonId;
    if (_inFlight.contains(id)) return;
    _inFlight.add(id);
    _tracked.add(id);
    final wasLiked = state.liked.contains(id);
    final base = state.likeCounts[id] ?? reel.likeCount;
    final liked = {...state.liked};
    final counts = {...state.likeCounts};
    if (wasLiked) {
      liked.remove(id);
      counts[id] = (base - 1) < 0 ? 0 : base - 1;
    } else {
      liked.add(id);
      counts[id] = base + 1;
    }
    state = state.copyWith(liked: liked, likeCounts: counts);
    try {
      final serverCount = wasLiked ? await _repo.unlike(id) : await _repo.like(id);
      state = state.copyWith(likeCounts: {...state.likeCounts, id: serverCount});
    } catch (e) {
      final rb = {...state.liked};
      wasLiked ? rb.add(id) : rb.remove(id);
      state = state.copyWith(liked: rb, likeCounts: {...state.likeCounts, id: base});
      rethrow;
    } finally {
      _inFlight.remove(id);
    }
  }

  /// Used by double-tap: only ever likes (never unlikes).
  Future<void> likeOnly(ReelEntity reel) async {
    if (state.liked.contains(reel.lessonId)) return;
    await toggleLike(reel);
  }

  Future<void> toggleSave(ReelEntity reel) async {
    final id = reel.lessonId;
    if (_inFlight.contains('s:$id')) return;
    _inFlight.add('s:$id');
    _tracked.add(id);
    final wasSaved = state.saved.contains(id);
    final saved = {...state.saved};
    wasSaved ? saved.remove(id) : saved.add(id);
    state = state.copyWith(saved: saved);
    try {
      wasSaved ? await _repo.unbookmark(id) : await _repo.bookmark(id);
    } catch (e) {
      final rb = {...state.saved};
      wasSaved ? rb.add(id) : rb.remove(id);
      state = state.copyWith(saved: rb);
      rethrow;
    } finally {
      _inFlight.remove('s:$id');
    }
  }

  Future<int> share(ReelEntity reel) => _repo.share(reel.lessonId);
}
