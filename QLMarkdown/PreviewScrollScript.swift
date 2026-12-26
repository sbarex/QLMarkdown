//
//  PreviewScrollScript.swift
//  QLMarkdown
//

import Foundation

/// Script that keeps the scroll position of the preview and exchanges it with the editor.
///
/// It runs in its own content world, because the Content-Security-Policy of the page blocks inline
/// scripts without its nonce and the previewed document must not reach the functions defined here.
///
/// Both panes are linked through a reference point: it is the top edge of the pane when it is
/// scrolled to the start, the bottom edge when it is scrolled to the end and moves linearly in
/// between. The panes show the same source line at that point, so both reach their ends together.
enum PreviewScrollScript {
    static let messageName = "scrollHandler"

    /**
     * - parameters:
     *   - page: Identifier sent back with every message, to recognize messages of a replaced page.
     *   - scroll: Position to restore, before the page is painted.
     *   - fragment: Anchor to show instead of `scroll`.
     *   - lineCount: Number of lines of the source.
     */
    static func source(page: Int, scroll: Double, fragment: String?, lineCount: Int) -> String {
        let anchor = fragment.flatMap { try? JSONEncoder().encode($0) }.flatMap { String(data: $0, encoding: .utf8) } ?? "null"
        return """
(() => {
  const root = document.documentElement;
  const page = \(page), lineCount = \(lineCount), fragment = \(anchor);
  let restore = \(max(scroll, 0)), restoring = true;
  let expected = -1, held = -1, points = null, frame = 0;
  let current = null; // source line to keep when the page is wrapped again

  // Source line -> vertical position of the rendered blocks, ascending in both values.
  function linePoints() {
    if (points) return points;
    const list = [];
    for (const element of document.querySelectorAll('[data-sourcepos]')) {
      const match = /^(\\d+):\\d+-(\\d+):/.exec(element.getAttribute('data-sourcepos'));
      const rect = element.getBoundingClientRect();
      if (!match || !rect.height) continue;
      list.push([+match[1], rect.top + scrollY], [+match[2] + 1, rect.bottom + scrollY]);
    }
    list.sort((a, b) => a[0] - b[0] || a[1] - b[1]);
    points = [[1, 0]];
    for (const point of list) {
      const last = points[points.length - 1];
      if (point[0] > last[0] && point[1] >= last[1]) points.push(point);
    }
    const last = points[points.length - 1];
    points.push([Math.max(lineCount + 1, last[0] + 1), Math.max(root.scrollHeight, last[1] + 1)]);
    return points;
  }

  function interpolate(value, from, to) {
    const list = linePoints();
    let low = 0, high = list.length - 1;
    while (high - low > 1) {
      const middle = (low + high) >> 1;
      if (list[middle][from] <= value) low = middle; else high = middle;
    }
    const span = list[high][from] - list[low][from];
    const part = span > 0 ? Math.min(Math.max((value - list[low][from]) / span, 0), 1) : 0;
    return list[low][to] + part * (list[high][to] - list[low][to]);
  }

  // Every scroll is instant: the style can ask for a smooth one, and its steps would be mistaken for
  // a scroll of the user.
  function scrollWithoutEcho(top) {
    window.scrollTo({ top: top, behavior: 'instant' });
    expected = root.scrollTop;
  }

  function post() {
    frame = 0;
    const top = root.scrollTop, range = root.scrollHeight - root.clientHeight;
    const message = { page: page, scroll: top };
    if (Math.abs(top - held) > 1) restoring = false;
    const moved = Math.abs(top - expected) > 1;
    if (range > 0 && (moved || current === null)) {
      current = interpolate(top * root.scrollHeight / range, 1, 0);
    }
    if (range > 0 && moved) {
      message.line = current;
      expected = -1;
    }
    window.webkit.messageHandlers.\(messageName).postMessage(message);
  }

  window.qlmarkdownScrollToLine = line => {
    restoring = false;
    current = line;
    const range = root.scrollHeight - root.clientHeight;
    if (range > 0) scrollWithoutEcho(interpolate(line, 0, 1) * range / root.scrollHeight);
  };

  function target() {
    if (fragment === null) return null;
    return document.getElementById(fragment) || document.getElementsByName(fragment)[0] || null;
  }

  window.qlmarkdownShowAnchor = name => {
    const element = document.getElementById(name) || document.getElementsByName(name)[0];
    restoring = false;
    if (element) element.scrollIntoView({ behavior: 'instant' });
  };

  // Images, diagrams and formulas change the layout after the first paint: hold the position until
  // the user scrolls.
  function hold() {
    points = null;
    if (!restoring) return;
    const element = target();
    if (element) element.scrollIntoView({ behavior: 'instant' }); else scrollWithoutEcho(restore);
    held = root.scrollTop;
    current = null;
  }
  for (const type of ['wheel', 'mousedown', 'keydown', 'touchstart']) {
    window.addEventListener(type, () => { restoring = false; }, { capture: true, passive: true });
  }
  new ResizeObserver(hold).observe(document.body);
  window.addEventListener('load', hold);
  window.addEventListener('resize', () => {
    points = null;
    if (restoring && target()) hold();
    else if (current !== null) window.qlmarkdownScrollToLine(current);
  });
  document.addEventListener('scroll', () => { if (!frame) frame = requestAnimationFrame(post); });
  hold();
})();
"""
    }
}
