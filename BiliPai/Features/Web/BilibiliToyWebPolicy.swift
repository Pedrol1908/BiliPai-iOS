import Foundation

/// 上游 BilibiliToyWebPolicy.kt 的 Swift 对照：B 站 Toy 页面识别、UA 标记与桥接 shim。
enum BilibiliToyWebPolicy {
    static let appUAMarker = "BiliApp/9.25.0"

    static func isBilibiliToyPageURL(_ raw: String) -> Bool {
        guard let components = URLComponents(string: raw.trimmingCharacters(in: .whitespacesAndNewlines)),
              let scheme = components.scheme?.lowercased(), scheme == "http" || scheme == "https",
              WebViewNavigationPolicy.isBilibiliWebHost(components.host) else { return false }
        let segments = components.path.split(separator: "/").map { $0.lowercased() }
        if let first = segments.first, first == "toy" || first == "btoy" { return true }
        return segments.count >= 2 && segments[0] == "h5" && (segments[1] == "toy" || segments[1] == "btoy")
    }

    static func resolveUserAgent(url: String, baseUserAgent: String) -> String {
        isBilibiliToyPageURL(url) ? "\(baseUserAgent) \(appUAMarker)" : baseUserAgent
    }

    static let toyWebShim: String = #"""
(function() {
  var path = (location.pathname || '').toLowerCase();
  var isToy = path === '/toy' || path.indexOf('/toy/') === 0 ||
    path === '/btoy' || path.indexOf('/btoy/') === 0 ||
    path === '/h5/toy' || path.indexOf('/h5/toy/') === 0 ||
    path === '/h5/btoy' || path.indexOf('/h5/btoy/') === 0;
  if (!isToy) return;
  if (!window.biliInjectV2) {
    window.biliInjectV2 = {
      biliCallbackReceived: null,
      postMessage: function(raw) {
        var msg;
        try { msg = typeof raw === 'string' ? JSON.parse(raw) : raw; } catch (e) { return; }
        if (!msg || !msg.method) return;
        var id = msg.callbackId;
        var reply = function(payload) {
          try {
            if (window.biliInjectV2 && typeof window.biliInjectV2.biliCallbackReceived === 'function') {
              window.biliInjectV2.biliCallbackReceived(id, payload);
            }
          } catch (e) {}
        };
        if (msg.method === 'global.getAllSupport') {
          var list = (window.BiliJsBridge && window.BiliJsBridge.jsbV2ApiList) || [];
          reply({code: 0, data: {methods: list}});
          return;
        }
        if (msg.method === 'toy.navigate') {
          var d = msg.data || {};
          var target = null;
          if (d.type === 'space' && d.id) target = 'https://space.bilibili.com/' + encodeURIComponent(d.id);
          else if (d.type === 'video' && d.id) target = 'https://www.bilibili.com/video/' + encodeURIComponent(d.id);
          else if (d.type === 'live' && d.id) target = 'https://live.bilibili.com/' + encodeURIComponent(d.id);
          else if (d.type === 'opus' && d.id) target = 'https://www.bilibili.com/opus/' + encodeURIComponent(d.id);
          else if (d.type === 'toy' && d.id) target = 'https://www.bilibili.com/toy/' + encodeURIComponent(d.id) + '/index.html';
          else if (d.type === 'raw' && typeof d.id === 'string' && /^https?:\/\//i.test(d.id)) target = d.id;
          if (target) {
            reply({code: 0, data: {}});
            setTimeout(function() { window.location.href = target; }, 0);
            return;
          }
        }
        reply({code: 1001, msg: 'unsupported ' + msg.method});
      }
    };
  }
  if (window.__bilipaiToyWindowOpen) return;
  window.__bilipaiToyWindowOpen = true;
  var originalOpen = window.open;
  window.open = function(url) {
    if (typeof url === 'string' && url) {
      var target = url;
      var deepLink = target.match(/^bili(bili)?:\/\/space\/(\d+)/i);
      if (deepLink) target = 'https://space.bilibili.com/' + deepLink[2];
      if (/^https?:\/\//i.test(target)) {
        window.location.href = target;
        return window;
      }
    }
    return typeof originalOpen === 'function' ? originalOpen.apply(window, arguments) : null;
  };
})();
"""#
}
