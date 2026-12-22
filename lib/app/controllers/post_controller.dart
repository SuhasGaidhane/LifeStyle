import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../data/models.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../services/session_service.dart';
import '../utils/content_filter.dart';
import '../utils/store_policy.dart';
import 'home_controller.dart';

class PostController extends GetxController {
  final posts = <PostModel>[].obs;
  final followers = <FollowerModel>[].obs;
  final isLoading = false.obs;
  final isUploading = false.obs;

  // Upload-post form
  final descCtrl = TextEditingController();

  ApiService get _api => Get.find<ApiService>();
  SessionService get _session => Get.find<SessionService>();
  int get _uid => _session.userId ?? 0;

  @override
  void onInit() {
    super.onInit();
    loadFeed();
    loadFollowing();
  }

  // ------------------------------------------------------------- feed
  Future<void> loadFeed() async {
    isLoading.value = true;
    try {
      final list = await _api.getPosts(viewerId: _session.userId);
      posts.value = list
          .map((e) => PostModel.fromJson(Map<String, dynamic>.from(e)))
          .where(_isVisible)
          .toList();
    } catch (_) {
      // keep existing on failure
    } finally {
      isLoading.value = false;
    }
    _sendPendingReports();
  }

  // ------------------------------------------------- report / block
  // Reported posts and blocked users are hidden on this device straight away
  // and stay hidden across launches (per logged-in user). Reports that cannot
  // reach the server are queued and retried on the next feed load, so none
  // are lost.
  final _box = GetStorage();
  String get _kHidden => 'hidden_post_ids_$_uid';
  String get _kBlocked => 'blocked_user_ids_$_uid';
  String get _kPending => 'pending_reports_$_uid';

  Set<String> _readSet(String key) =>
      ((_box.read(key) as List?) ?? const []).map((e) => '$e').toSet();
  Future<void> _addToSet(String key, String value) =>
      _box.write(key, (_readSet(key)..add(value)).toList());

  bool _isVisible(PostModel p) =>
      !_readSet(_kHidden).contains(p.id) && !_readSet(_kBlocked).contains(p.userId);

  bool isOwnPost(PostModel p) => _session.user?.id == p.userId;

  /// Reports go through the existing Contact endpoint (POST /contact), so
  /// they appear in the admin panel's contact messages with the subject
  /// "Post report". No extra backend work is needed.
  Future<void> reportPost(PostModel p, String reason, {String details = ''}) async {
    await _addToSet(_kHidden, p.id);
    posts.removeWhere((x) => x.id == p.id);
    final report = {
      'post_id': p.id,
      'author_id': p.userId,
      'author_name': p.userName,
      'reason': reason,
      'details': details,
    };
    try {
      await _sendReport(report);
    } catch (_) {
      final pending = List<Map>.from((_box.read(_kPending) as List?) ?? const []);
      pending.add(report);
      await _box.write(_kPending, pending);
    }
    Get.snackbar('Thanks for reporting',
        'The post is hidden for you and our team will review it.',
        snackPosition: SnackPosition.BOTTOM);
  }

  Future<void> _sendReport(Map r) async {
    final u = _session.user;
    final mobile = u?.mobile ?? '';
    await _api.submitContact({
      'user_id': _uid,
      'name': (u?.name.isNotEmpty ?? false) ? u!.name : 'App user $_uid',
      'mobile_number': mobile,
      'email': '$mobile@lifestyle.app', // backend requires an email
      'subject': 'Post report: ${r['reason']}',
      'message': 'REPORTED POST\n'
          'Post ID: ${r['post_id']}\n'
          'Posted by: ${r['author_name']} (user ID ${r['author_id']})\n'
          'Reason: ${r['reason']}\n'
          'Details: ${(r['details'] ?? '').toString().isEmpty ? '-' : r['details']}\n'
          'Reported by user ID: $_uid',
    });
  }

  Future<void> _sendPendingReports() async {
    final pending = List<Map>.from((_box.read(_kPending) as List?) ?? const []);
    if (pending.isEmpty || _uid == 0) return;
    final failed = <Map>[];
    for (final r in pending) {
      try {
        await _sendReport(r);
      } catch (_) {
        failed.add(r);
      }
    }
    await _box.write(_kPending, failed);
  }

  Future<void> blockUser(PostModel p) async {
    await _addToSet(_kBlocked, p.userId);
    posts.removeWhere((x) => x.userId == p.userId);
    final target = int.tryParse(p.userId) ?? 0;
    if (p.following) {
      try {
        await _api.unfollow(_uid, target);
      } catch (_) {}
      loadFollowing();
    }
    Get.snackbar('Blocked', 'You will no longer see posts from ${p.userName}.',
        snackPosition: SnackPosition.BOTTOM);
  }

  /// The logged-in user's "Following" list — drives the stories strip.
  Future<void> loadFollowing() async {
    final uid = _session.userId;
    if (uid == null) return;
    try {
      final list = await _api.getFollowing('$uid', viewerId: uid);
      followers.value = list.map((e) {
        final j = Map<String, dynamic>.from(e);
        return FollowerModel(
          id: '${j['id'] ?? ''}',
          name: (j['full_name'] ?? '').toString(),
          avatar: (j['profile_image']?.toString().isNotEmpty ?? false)
              ? j['profile_image'].toString()
              : 'https://ui-avatars.com/api/?name=User&background=D4A853&color=fff',
          city: (j['city'] ?? '').toString(),
        );
      }).toList();
    } catch (_) {
      followers.clear();
    }
  }

  // ------------------------------------------------------------- like
  Future<void> toggleLike(String postId) async {
    final i = posts.indexWhere((p) => p.id == postId);
    if (i == -1) return;
    final p = posts[i];
    // optimistic
    final wasLiked = p.liked;
    p.liked = !wasLiked;
    p.likeCount += p.liked ? 1 : -1;
    posts.refresh();
    try {
      final res = await _api.toggleLike(postId, _uid);
      p.liked = res['liked'] == true;
      p.likeCount = int.tryParse('${res['like_count']}') ?? p.likeCount;
      posts.refresh();
    } catch (_) {
      // revert
      p.liked = wasLiked;
      p.likeCount += wasLiked ? 1 : -1;
      posts.refresh();
    }
  }

  // ----------------------------------------------------------- follow
  Future<void> toggleFollow(String postId) async {
    final i = posts.indexWhere((p) => p.id == postId);
    if (i == -1) return;
    final target = int.tryParse(posts[i].userId) ?? 0;
    final willFollow = !posts[i].following;
    try {
      if (willFollow) {
        await _api.follow(_uid, target);
      } else {
        await _api.unfollow(_uid, target);
      }
      // update every post by that author
      for (final p in posts) {
        if (p.userId == posts[i].userId) p.following = willFollow;
      }
      posts.refresh();
      loadFollowing(); // keep the stories strip in sync
      Get.snackbar(
        willFollow ? 'Followed' : 'Unfollowed',
        '${willFollow ? 'You are now following' : 'You unfollowed'} ${posts[i].userName}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 1),
      );
    } catch (_) {
      Get.snackbar('Failed', 'Could not update follow status',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  // --------------------------------------------------------- comments
  /// Loads comments for a post into post.comments and returns them.
  Future<List<CommentModel>> fetchComments(String postId) async {
    try {
      final list = await _api.getComments(postId);
      final comments =
          list.map((e) => CommentModel.fromJson(Map<String, dynamic>.from(e))).toList();
      final i = posts.indexWhere((p) => p.id == postId);
      if (i != -1) {
        posts[i].comments
          ..clear()
          ..addAll(comments);
        posts[i].commentCount = comments.length;
        posts.refresh();
      }
      return comments;
    } catch (_) {
      return [];
    }
  }

  Future<bool> addComment(String postId, String text) async {
    if (text.trim().isEmpty) return false;
    if (ContentFilter.isObjectionable(text)) {
      Get.snackbar('Not allowed', ContentFilter.message,
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }
    try {
      await _api.addComment(postId, _uid, text.trim());
      final i = posts.indexWhere((p) => p.id == postId);
      if (i != -1) {
        final u = _session.user;
        posts[i].comments.add(CommentModel(
              id: 'c${DateTime.now().microsecondsSinceEpoch}',
              userName: u?.name ?? 'You',
              userAvatar: u?.avatar ?? '',
              text: text.trim(),
              time: DateTime.now(),
            ));
        posts[i].commentCount = posts[i].comments.length;
        posts.refresh();
      }
      return true;
    } catch (_) {
      Get.snackbar('Failed', 'Could not post comment',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }
  }

  // ----------------------------------------------------------- upload
  Future<void> uploadPost({
    required List<File> media,
    required String description,
  }) async {
    if (media.isEmpty && description.trim().isEmpty) {
      Get.snackbar('Empty', 'Add a description or media',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (_uid == 0) {
      Get.snackbar('Not logged in', 'Please log in again',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    if (ContentFilter.isObjectionable(description)) {
      Get.snackbar('Not allowed', ContentFilter.message,
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    isUploading.value = true;
    try {
      await _api.uploadPost(userId: _uid, description: description.trim(), media: media);
      await loadFeed();
      descCtrl.clear();
      // Success -> Post home (feed tab).
      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().changeTab(1); // 0=Data,1=Post,2=Profile
      }
      Get.until((route) => Get.currentRoute == AppRoutes.home);
      Get.snackbar('Posted', 'Your post has been published 🎉',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);
    } on ApiException catch (e) {
      if (e.statusCode == 403) {
        // No premium access -> do NOT upload; send the user to Add Shop.
        Get.snackbar(
            isAppStoreBuild ? 'For listed businesses' : 'Premium Access Required',
            isAppStoreBuild
                ? (shopListingByRequest
                    ? 'Posting is for businesses listed in the directory. Send a listing request from Add Shop.'
                    : 'Posting is for businesses listed in the directory. Add your shop to start posting.')
                : 'List at least one shop on the portal to unlock posting.',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 2));
        Get.offNamed(AppRoutes.addShop);
      } else {
        Get.snackbar('Upload failed', e.message, snackPosition: SnackPosition.BOTTOM);
      }
    } catch (_) {
      Get.snackbar('Network error', 'Could not upload post',
          snackPosition: SnackPosition.BOTTOM);
    } finally {
      isUploading.value = false;
    }
  }

  PostModel? findPost(String id) {
    final i = posts.indexWhere((p) => p.id == id);
    return i == -1 ? null : posts[i];
  }

  /// Local-only edit (backend edit endpoint not implemented yet).
  void editPost(String id, String desc, List<PostMediaItem> media) {
    final i = posts.indexWhere((p) => p.id == id);
    if (i == -1) return;
    posts[i].description = desc;
    posts[i].media = media;
    posts.refresh();
    Get.snackbar('Updated', 'Post updated', snackPosition: SnackPosition.BOTTOM);
  }

  /// Local-only delete (backend delete endpoint not implemented yet).
  void deletePost(String id) {
    posts.removeWhere((p) => p.id == id);
    Get.snackbar('Deleted', 'Post removed', snackPosition: SnackPosition.BOTTOM);
  }

  @override
  void onClose() {
    descCtrl.dispose();
    super.onClose();
  }
}
