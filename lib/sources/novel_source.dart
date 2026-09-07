/// Contract every supported site implements.
///
/// Adding a site means writing one of these and registering it; nothing in the
/// queue, PDF builder or UI knows about RoyalRoad or wtr-lab specifically.
library;

import '../core/failures.dart';

class SourceNovel {
  const SourceNovel({
    required this.sourceId,
    required this.sourceKey,
    required this.title,
    required this.url,
    this.author = '',
    this.description = '',
    this.coverUrl,
    this.advertisedChapters = 0,
    this.extra = const {},
  });

  final String sourceId;

  /// Stable identifier within the source.
  final String sourceKey;

  final String title;
  final String author;
  final String description;
  final String? coverUrl;
  final String url;
  final int advertisedChapters;

  /// Source-specific scalars that the chapter calls need later — wtr-lab's
  /// internal serie id, for instance, which differs from the id in the URL.
  final Map<String, String> extra;

  SourceNovel copyWith({int? advertisedChapters}) => SourceNovel(
        sourceId: sourceId,
        sourceKey: sourceKey,
        title: title,
        url: url,
        author: author,
        description: description,
        coverUrl: coverUrl,
        advertisedChapters: advertisedChapters ?? this.advertisedChapters,
        extra: extra,
      );
}

class SourceChapterRef {
  const SourceChapterRef({
    required this.position,
    required this.sourceChapterKey,
    required this.title,
    this.url,
    this.premium = false,
  });

  /// 1-based.
  final int position;
  final String sourceChapterKey;
  final String title;
  final String? url;

  /// The listing already told us this one is paywalled.
  final bool premium;
}

class SourceChapterContent {
  const SourceChapterContent({
    required this.title,
    required this.bodyHtml,
    required this.charCount,
  });

  final String title;

  /// Restricted HTML subset — see `ContentCleaner`.
  final String bodyHtml;
  final int charCount;
}

class SourceAccount {
  const SourceAccount({this.displayName});

  final String? displayName;
}

abstract class NovelSource {
  /// Stable key stored in the database. Never change it for a live source.
  String get id;

  String get displayName;

  Uri get homeUrl;

  /// Page to open in the WebView for an interactive login.
  Uri get loginPageUrl;

  /// Cookie names that, when present, mean we hold a session. Used to decide
  /// whether a WebView login actually worked.
  Set<String> get sessionCookieNames;

  /// True when the site gates most content behind an account, so the UI can
  /// warn before a job starts rather than after fifty failures.
  bool get requiresLogin;

  /// Whether a URL belongs to this source.
  bool canHandle(Uri url);

  /// Normalises a user-pasted URL — strips tracking params, chapter suffixes,
  /// and locale prefixes — down to the novel's canonical page.
  Uri? normaliseNovelUrl(Uri url);

  Future<SourceNovel> fetchNovel(Uri url);

  /// Full chapter list, in reading order.
  Future<List<SourceChapterRef>> fetchChapterList(SourceNovel novel);

  /// One chapter's prose.
  ///
  /// Throws [ChapterUnavailableFailure] for paywalled or unreleased chapters,
  /// [ChallengeRequiredFailure] when a bot check intervenes, and
  /// [AuthRequiredFailure] when the session has lapsed.
  Future<SourceChapterContent> fetchChapter(
    SourceNovel novel,
    SourceChapterRef ref,
  );

  /// Attempts a direct credential login. Throws [LoginFailure] on rejection;
  /// if the rejection was a bot check, `LoginFailure.challengeUrl` is set and
  /// the UI offers the WebView instead.
  Future<SourceAccount> login(String username, String password);

  /// Cheap check that the stored session is still good.
  Future<SourceAccount?> currentAccount();

  Future<void> logout();

  /// Optional catalogue search. Sources that cannot search return an empty
  /// list rather than throwing.
  Future<List<SourceNovel>> search(String query) async => const [];
}
