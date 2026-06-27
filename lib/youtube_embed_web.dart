// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:async';
import 'dart:html' as html;
import 'dart:js' as js;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

/// Whether we've already injected patches and the YouTube IFrame API.
bool _apiScriptInjected = false;

/// Injects:
///   1. A postMessage interceptor that redirects YouTube-targeted messages
///      from the wrong window to the actual YouTube iframe's contentWindow.
///   2. A patched getElementById that traverses shadow roots.
///   3. A message listener that extracts playerState + currentTime from
///      YouTube's native infoDelivery postMessage events.
///   4. The YouTube IFrame API script.
void _injectYouTubeApiScript() {
  // Always evaluate our latest JavaScript patches to make sure they are active
  // even after a Flutter Web hot reload or hot restart.
  js.context.callMethod('eval', [
    '''
    (function() {
      // Store original native methods once
      window.__ytOrigPostMessage = window.__ytOrigPostMessage || Window.prototype.postMessage;
      var origPostMessage = window.__ytOrigPostMessage;

      window.__ytOrigGetElementById = window.__ytOrigGetElementById || Document.prototype.getElementById;
      var origGetById = window.__ytOrigGetElementById;

      window.__ytOrigDocQuerySelector = window.__ytOrigDocQuerySelector || Document.prototype.querySelector;
      var origDocQuerySelector = window.__ytOrigDocQuerySelector;

      window.__ytOrigElQuerySelector = window.__ytOrigElQuerySelector || Element.prototype.querySelector;
      var origElQuerySelector = window.__ytOrigElQuerySelector;

      window.__ytFindElementById = function(root, id) {
        if (!root) return null;
        if (root.id === id) return root;

        try {
          if (root === document) {
            var el = origGetById.call(document, id);
            if (el) return el;
          } else if (root.getElementById && typeof root.getElementById === "function") {
            var el = root.getElementById(id);
            if (el) return el;
          }
        } catch(e) {}

        try {
          var all = root.querySelectorAll("*");
          for (var i = 0; i < all.length; i++) {
            if (all[i].id === id) return all[i];
            if (all[i].shadowRoot) {
              var found = window.__ytFindElementById(all[i].shadowRoot, id);
              if (found) return found;
            }
          }
        } catch (e) {}
        return null;
      };

      // ── Helper: find a YouTube iframe by traversing shadow roots ──
      window.__ytFindIframeGeneric = function(root) {
        if (!root) return null;
        try {
          var iframes = root.querySelectorAll("iframe");
          for (var i = 0; i < iframes.length; i++) {
            var src = iframes[i].src || "";
            var id = iframes[i].id || "";
            if (src.indexOf("youtube.com") !== -1 || src.indexOf("youtube-nocookie.com") !== -1 || id.indexOf("yt-") === 0) {
              return iframes[i];
            }
          }
          var all = root.querySelectorAll("*");
          for (var j = 0; j < all.length; j++) {
            if (all[j].shadowRoot) {
              var found = window.__ytFindIframeGeneric(all[j].shadowRoot);
              if (found) return found;
            }
          }
        } catch (e) {}
        return null;
      };

      window.__ytFindIframe = function() {
        if (window.__ytPlayers) {
          for (var id in window.__ytPlayers) {
            var p = window.__ytPlayers[id];
            if (p && typeof p.getIframe === "function") {
              try {
                var iframe = p.getIframe();
                if (iframe) return iframe;
              } catch(e) {}
            }
          }
        }
        if (window.__ytDivs) {
          for (var id in window.__ytDivs) {
            var el = window.__ytFindElementById(document, id);
            if (el && el.tagName === "IFRAME") {
              return el;
            }
          }
        }
        return window.__ytFindIframeGeneric(document);
      };

      // ── 1. Patch postMessage: redirect YouTube-targeted messages ──
      Window.prototype.postMessage = function(data, targetOrigin) {
        var isLocal = false;
        if (!this || typeof this.location === "undefined") {
          isLocal = true;
        } else {
          try {
            if (this.location.origin && this.location.origin.indexOf("youtube.com") === -1) {
              isLocal = true;
            }
          } catch (e) {
            isLocal = false;
          }
        }

        if (isLocal && targetOrigin && typeof targetOrigin === "string" && targetOrigin.indexOf("youtube.com") !== -1) {
          var ytIframe = window.__ytFindIframe();
          if (ytIframe && ytIframe.contentWindow && ytIframe.contentWindow !== this) {
            try {
              return origPostMessage.call(ytIframe.contentWindow, data, targetOrigin);
            } catch (e) {}
          }
          return;
        }

        return origPostMessage.call(this, data, targetOrigin);
      };

      // ── 2. Patch getElementById and querySelector to search shadow roots ──
      Document.prototype.getElementById = function(id) {
        var result = origGetById.call(this, id);
        if (result) return result;
        return window.__ytFindElementById(document, id);
      };

      Document.prototype.querySelector = function(selector) {
        var result = origDocQuerySelector.call(this, selector);
        if (result) return result;
        if (selector && typeof selector === "string" && selector.indexOf("#") === 0) {
          var id = selector.substring(1);
          return window.__ytFindElementById(document, id);
        }
        return result;
      };

      Element.prototype.querySelector = function(selector) {
        var result = origElQuerySelector.call(this, selector);
        if (result) return result;
        if (selector && typeof selector === "string" && selector.indexOf("#") === 0) {
          var id = selector.substring(1);
          return window.__ytFindElementById(document, id);
        }
        return result;
      };

      // ── 3. Global state registries ──
      window.__ytPlayerStates = window.__ytPlayerStates || {};
      window.__ytPlayerTimes = window.__ytPlayerTimes || {};
      window.__ytPendingPlayers = window.__ytPendingPlayers || [];

      window.onYouTubeIframeAPIReady = function() {
        window.__ytApiReady = true;
        if (window.__ytPendingPlayers) {
          window.__ytPendingPlayers.forEach(function(fn) { fn(); });
          window.__ytPendingPlayers = [];
        }
      };

      if (typeof YT !== 'undefined' && typeof YT.Player !== 'undefined') {
        window.__ytApiReady = true;
        if (window.__ytPendingPlayers) {
          window.__ytPendingPlayers.forEach(function(fn) { fn(); });
          window.__ytPendingPlayers = [];
        }
      }

      // ── 4. Message listener: extract state + currentTime ──
      window.addEventListener("message", function(event) {
        if (!event.origin || event.origin.indexOf("youtube.com") === -1) return;
        try {
          var data = (typeof event.data === "string") ? JSON.parse(event.data) : event.data;
          if (!data || !data.info) return;

          var foundId = null;
          if (window.__ytPlayers) {
            for (var id in window.__ytPlayers) {
              var p = window.__ytPlayers[id];
              if (p && typeof p.getIframe === "function") {
                try {
                  var iframe = p.getIframe();
                  if (iframe && iframe.contentWindow === event.source) {
                    foundId = id;
                    break;
                  }
                } catch(e) {}
              }
            }
          }
          if (!foundId && window.__ytDivs) {
            for (var id in window.__ytDivs) {
              var el = window.__ytFindElementById(document, id);
              if (el && el.contentWindow === event.source) {
                foundId = id;
                break;
              }
            }
          }

          if (!foundId) {
            // Fallback to DOM traversal
            function findBySource(root) {
              if (!root || foundId) return;
              try {
                var iframes = root.querySelectorAll("iframe");
                for (var i = 0; i < iframes.length; i++) {
                  try {
                    if (iframes[i].contentWindow === event.source) {
                      foundId = iframes[i].id;
                      return;
                    }
                  } catch(e) {}
                }
                var all = root.querySelectorAll("*");
                for (var j = 0; j < all.length; j++) {
                  if (all[j].shadowRoot) {
                    findBySource(all[j].shadowRoot);
                    if (foundId) return;
                  }
                }
              } catch(e) {}
            }
            findBySource(document);
          }

          if (foundId) {
            if (data.info.playerState !== undefined) {
              window.__ytPlayerStates[foundId] = data.info.playerState;
            }
            if (data.info.currentTime !== undefined) {
              window.__ytPlayerTimes[foundId] = Math.floor(data.info.currentTime);
            }
          }
        } catch(e) {}
      });
    })();
    ''',
  ]);

  if (_apiScriptInjected) return;
  _apiScriptInjected = true;

  // Load the YouTube IFrame API
  final script = html.ScriptElement()
    ..src = 'https://www.youtube.com/iframe_api';
  html.document.head!.append(script);
}

class YouTubeEmbed extends StatefulWidget {
  const YouTubeEmbed({
    super.key,
    required this.videoId,
    required this.thumbnailUrl,
    this.onProgressChanged,
  });

  final String videoId;
  final String thumbnailUrl;
  final void Function(bool playing, int currentTime, bool isTabHidden)?
  onProgressChanged;

  @override
  State<YouTubeEmbed> createState() => _YouTubeEmbedState();
}

class _YouTubeEmbedState extends State<YouTubeEmbed> {
  late final String playerId = 'yt-${widget.videoId}-${identityHashCode(this)}';
  late final String viewType =
      'yt-view-${widget.videoId}-${identityHashCode(this)}';

  Timer? _pollTimer;
  bool _playerRequested = false;

  @override
  void initState() {
    super.initState();
    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      final origin = Uri.encodeComponent(html.window.location.origin);
      final widgetReferrer = Uri.encodeComponent(html.window.location.href);
      final iframe = html.IFrameElement()
        ..id = playerId
        ..src =
            'https://www.youtube.com/embed/${widget.videoId}?rel=0&modestbranding=1&enablejsapi=1&playsinline=1&origin=$origin&widget_referrer=$widgetReferrer'
        ..referrerPolicy = 'strict-origin-when-cross-origin'
        ..allow =
            'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share'
        ..allowFullscreen = true
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.border = '0';

      js.context.callMethod('eval', [
        'window.__ytDivs = window.__ytDivs || {}; window.__ytPlayers = window.__ytPlayers || {};',
      ]);
      js.context['__ytDivs'][playerId] = iframe;

      Future.delayed(const Duration(milliseconds: 300), () => _createPlayer());

      return iframe;
    });

    // Poll state and time. Tries the YT.Player.getCurrentTime() first (works
    // if the postMessage redirect established communication), and falls back
    // to the infoDelivery-extracted time from __ytPlayerTimes.
    _pollTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      try {
        // State: try player.getPlayerState() first, then fallback to window.__ytPlayerStates
        final state = js.context.callMethod('eval', [
          '''(function() {
            var s = -1;
            try {
              var p = window.__ytPlayers && window.__ytPlayers["$playerId"];
              if (p && typeof p.getPlayerState === "function") {
                s = p.getPlayerState();
              }
            } catch(e) {}
            if (s === -1 && window.__ytPlayerStates["$playerId"] !== undefined) {
              s = window.__ytPlayerStates["$playerId"];
            }
            return s;
          })()''',
        ]);

        // Time: try getCurrentTime() first, fall back to infoDelivery times
        final currentTime = js.context.callMethod('eval', [
          '''(function() {
            var t = 0;
            try {
              var p = window.__ytPlayers && window.__ytPlayers["$playerId"];
              if (p && typeof p.getCurrentTime === "function") {
                t = Math.floor(p.getCurrentTime());
              }
            } catch(e) {}
            if (t === 0 && window.__ytPlayerTimes["$playerId"]) {
              t = window.__ytPlayerTimes["$playerId"];
            }
            return t;
          })()''',
        ]);

        final isTabHidden =
            js.context.callMethod('eval', ['document.hidden']) == true;
        // YouTube state 3 is buffering. Treat only state 1 as active playback
        // so CreatorLoop tracking never advances while the player is loading.
        final isPlaying = state == 1;
        final time = currentTime is num ? currentTime.toInt() : 0;
        widget.onProgressChanged?.call(isPlaying, time, isTabHidden);
      } catch (_) {}
    });
  }

  void _requestPlayer() {
    if (_playerRequested) return;
    _injectYouTubeApiScript();
    setState(() => _playerRequested = true);
  }

  void _createPlayer() {
    final escapedId = playerId.replaceAll("'", "\\'");

    js.context.callMethod('eval', [
      '''
      (function() {
        var el = window.__ytDivs['$escapedId'];
        if (!el) return;
        if (window.__ytPlayers && window.__ytPlayers['$escapedId']) return;
        function __create() {
          if (typeof YT === 'undefined' || typeof YT.Player === 'undefined') {
            window.__ytPendingPlayers.push(__create);
            return;
          }
          var player = new YT.Player('$escapedId', {
            events: {
              'onStateChange': function(event) {
                window.__ytPlayerStates['$escapedId'] = event.data;
              }
            }
          });
          window.__ytPlayers = window.__ytPlayers || {};
          window.__ytPlayers['$escapedId'] = player;
        }
        if (window.__ytApiReady || (typeof YT !== 'undefined' && typeof YT.Player !== 'undefined')) {
          __create();
        } else {
          window.__ytPendingPlayers.push(__create);
        }
      })();
      ''',
    ]);
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    try {
      js.context.callMethod('eval', [
        'delete window.__ytPlayerStates["$playerId"]; delete window.__ytPlayerTimes["$playerId"]; delete window.__ytDivs["$playerId"]; if(window.__ytPlayers && window.__ytPlayers["$playerId"]){try{window.__ytPlayers["$playerId"].destroy();}catch(e){}} delete window.__ytPlayers["$playerId"];',
      ]);
    } catch (_) {}
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: _playerRequested
          ? HtmlElementView(viewType: viewType)
          : _YouTubeThumbnail(
              videoId: widget.videoId,
              thumbnailUrl: widget.thumbnailUrl,
              onPressed: _requestPlayer,
            ),
    );
  }
}

class _YouTubeThumbnail extends StatelessWidget {
  const _YouTubeThumbnail({
    required this.videoId,
    required this.thumbnailUrl,
    required this.onPressed,
  });

  final String videoId;
  final String thumbnailUrl;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black,
      child: InkWell(
        onTap: onPressed,
        child: Stack(
          fit: StackFit.expand,
          alignment: Alignment.center,
          children: [
            Image.network(
              thumbnailUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Image.network(
                'https://i.ytimg.com/vi/$videoId/hqdefault.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: const Color(0xfff3f3f3),
                  child: const Icon(
                    Icons.ondemand_video,
                    color: Colors.black45,
                    size: 42,
                  ),
                ),
              ),
            ),
            Container(color: const Color(0xffdc2626).withOpacity(0.85)),
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
