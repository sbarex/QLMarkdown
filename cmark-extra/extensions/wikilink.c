//
//  wikilink.c
//  QLMarkdown
//
//  Created by soreavis on 30/06/26.
//
//  Wikilinks: `[[Page Name]]` and `[[Target|Display]]` are rewritten into styled
//  links (`<a class="wikilink" href="…">…</a>`), matching the syntax used by Obsidian
//  and similar tools. cmark-gfm reserves `[` for its own link parser, so this can't be
//  an inline-match extension — instead it post-processes the parsed tree and splits
//  text nodes, like cmark-gfm's own `autolink` extension.
//
//  Embedded images: `![[image.png]]`, `![[image.png|300]]`, `![[image.png|300x200]]` and
//  `![[image.png|Description]]` become standard image nodes, so the `inlineimage` extension
//  handles them like `![Description](image.png)`.
//

#include "wikilink.h"

#include <stdio.h>
#include <string.h>
#include <strings.h>

#include "../../cmark-gfm/src/parser.h"
#include "../../cmark-gfm/src/render.h"
#include "../../cmark-gfm/src/houdini.h"
#include "../../cmark-gfm/src/scanners.h"

// Trim leading/trailing spaces and tabs from [*start, *start + *len).
static void trim(const uint8_t **start, size_t *len) {
    while (*len > 0 && ((*start)[0] == ' ' || (*start)[0] == '\t')) {
        (*start)++;
        (*len)--;
    }
    while (*len > 0 && ((*start)[*len - 1] == ' ' || (*start)[*len - 1] == '\t')) {
        (*len)--;
    }
}

// A located `[[ … ]]` wikilink, as byte offsets into the text buffer.
typedef struct {
    size_t open;       // the opening `[[`
    size_t inner;      // the inner text
    size_t inner_len;  // length of the inner text (non-empty, free of `[`/`]`)
    size_t close_end;  // just past the closing `]]`
    bool found;
} wikilink_match;

// Locate the next wikilink in data[from..len). The inner text must be non-empty and free
// of `[`/`]`, so malformed or nested brackets are skipped rather than half-matched.
static wikilink_match find_wikilink(const uint8_t *data, size_t len, size_t from) {
    for (size_t i = from; i + 1 < len; i++) {
        if (data[i] != '[' || data[i + 1] != '[') {
            continue;
        }
        size_t s = i + 2;
        size_t j = s;
        while (j + 1 < len && !(data[j] == ']' && data[j + 1] == ']')) {
            if (data[j] == '[' || data[j] == ']') {
                break; // stray bracket: not a clean wikilink
            }
            j++;
        }
        if (j + 1 >= len || data[j] != ']' || data[j + 1] != ']' || j == s) {
            continue; // no closing `]]`, or empty `[[]]`
        }
        return (wikilink_match){ .open = i, .inner = s, .inner_len = j - s, .close_end = j + 2, .found = true };
    }
    return (wikilink_match){ .found = false };
}

// Build a CMARK_NODE_LINK whose url is `target` and whose single text child is
// `display`, tagged with this extension so html_render() emits the wikilink markup.
static cmark_node *make_wikilink(cmark_syntax_extension *ext, cmark_parser *parser,
                                 const uint8_t *target, size_t target_len,
                                 const uint8_t *display, size_t display_len) {
    cmark_node *link = cmark_node_new_with_mem(CMARK_NODE_LINK, parser->mem);

    cmark_strbuf url;
    cmark_strbuf_init(parser->mem, &url, (bufsize_t)target_len + 1);
    cmark_strbuf_put(&url, target, (bufsize_t)target_len);
    link->as.link.url = cmark_chunk_buf_detach(&url);

    cmark_node *text = cmark_node_new_with_mem(CMARK_NODE_TEXT, parser->mem);
    cmark_strbuf label;
    cmark_strbuf_init(parser->mem, &label, (bufsize_t)display_len + 1);
    cmark_strbuf_put(&label, display, (bufsize_t)display_len);
    text->as.literal = cmark_chunk_buf_detach(&label);
    cmark_node_append_child(link, text);

    cmark_node_set_syntax_extension(link, ext);
    return link;
}

// Whether `target` has the extension of an image. Other embeds, like `![[Note]]`, are not images.
static bool is_image_name(const uint8_t *target, size_t len) {
    static const char *const extensions[] = {
        ".apng", ".avif", ".bmp", ".gif", ".heic", ".ico", ".jpeg", ".jpg", ".png", ".svg", ".tif", ".tiff", ".webp",
    };
    for (size_t i = 0; i < sizeof(extensions) / sizeof(extensions[0]); i++) {
        size_t n = strlen(extensions[i]);
        if (len > n && strncasecmp((const char *)target + len - n, extensions[i], n) == 0) {
            return true;
        }
    }
    return false;
}

// Size in pixels of an embedded image, 0 if not specified.
typedef struct {
    unsigned int width;
    unsigned int height;
} image_size;

// Read up to 5 digits at *pos. Returns 0 if there is no valid number.
static unsigned int parse_number(const uint8_t *data, size_t len, size_t *pos) {
    unsigned int value = 0;
    size_t start = *pos;
    while (*pos < len && *pos - start < 5 && data[*pos] >= '0' && data[*pos] <= '9') {
        value = value * 10 + (data[(*pos)++] - '0');
    }
    return value;
}

// Parse `300` or `300x200`.
static bool parse_size(const uint8_t *data, size_t len, image_size *size) {
    size_t pos = 0;
    image_size parsed = { parse_number(data, len, &pos), 0 };
    if (parsed.width == 0) {
        return false;
    }
    if (pos < len && data[pos] == 'x') {
        pos++;
        parsed.height = parse_number(data, len, &pos);
        if (parsed.height == 0) {
            return false;
        }
    }
    if (pos != len) {
        return false;
    }
    *size = parsed;
    return true;
}

static void free_size(cmark_mem *mem, void *size) {
    mem->free(size);
}

// Turn the node created by make_wikilink() into an image. A plain image is rendered by
// cmark-gfm, the extension is only required to output the size.
static void make_image(cmark_parser *parser, cmark_node *link, image_size size) {
    link->type = CMARK_NODE_IMAGE;
    if (size.width == 0) {
        cmark_node_set_syntax_extension(link, NULL);
        return;
    }
    image_size *data = parser->mem->calloc(1, sizeof(image_size));
    *data = size;
    cmark_node_set_user_data(link, data);
    cmark_node_set_user_data_free_func(link, free_size);
}

// Split `text` on every wikilink it contains, inserting the link nodes inline.
// Modelled on cmark-gfm's autolink postprocess_text().
static void postprocess_text(cmark_syntax_extension *ext, cmark_parser *parser, cmark_node *text) {
    if (text->as.literal.len < 5 ||
        memchr(text->as.literal.data, '[', text->as.literal.len) == NULL) {
        return; // shortest wikilink is "[[x]]"; no '[' means nothing to do
    }

    cmark_chunk detached = text->as.literal;
    text->as.literal = cmark_chunk_dup(&detached, 0, detached.len);

    const uint8_t *data = detached.data;
    size_t len = detached.len;
    size_t start = 0;  // start of the segment still held by `text`
    size_t search = 0;

    while (true) {
        wikilink_match m = find_wikilink(data, len, search);
        if (!m.found) {
            break;
        }

        // Split the inner text on the first `|` into target / display, then trim both.
        const uint8_t *t = data + m.inner;
        size_t t_len = m.inner_len;
        const uint8_t *bar = memchr(t, '|', m.inner_len);
        const uint8_t *d = t;
        size_t d_len = m.inner_len;
        if (bar != NULL) {
            t_len = (size_t)(bar - t);
            d = bar + 1;
            d_len = m.inner_len - t_len - 1;
        }
        trim(&t, &t_len);
        trim(&d, &d_len);
        if (t_len == 0) {
            search = m.open + 1; // empty target: leave `[[` literal, keep scanning
            continue;
        }
        bool is_image = m.open > start && data[m.open - 1] == '!' && is_image_name(t, t_len);
        image_size size = { 0, 0 };
        if (is_image && bar != NULL) {
            // The size is the last part: `![[image.png|300]]` or `![[image.png|Description|300]]`.
            size_t s = d_len;
            while (s > 0 && d[s - 1] != '|') {
                s--;
            }
            const uint8_t *last = d + s;
            size_t last_len = d_len - s;
            trim(&last, &last_len);
            if (parse_size(last, last_len, &size)) {
                d_len = s > 0 ? s - 1 : 0;
                trim(&d, &d_len);
            }
        }
        if (d_len == 0) { // `[[Target|]]` → display falls back to the target
            d = t;
            d_len = t_len;
        }

        cmark_node *link = make_wikilink(ext, parser, t, t_len, d, d_len);
        size_t open = m.open;
        if (is_image) {
            make_image(parser, link, size);
            open--; // the `!` is part of the syntax
        }
        cmark_node_insert_after(text, link);

        cmark_node *post = cmark_node_new_with_mem(CMARK_NODE_TEXT, parser->mem);
        post->as.literal = cmark_chunk_dup(&detached, (bufsize_t)m.close_end, (bufsize_t)(len - m.close_end));
        cmark_node_insert_after(link, post);

        text->as.literal = cmark_chunk_dup(&detached, (bufsize_t)start, (bufsize_t)(open - start));
        cmark_chunk_to_cstr(parser->mem, &text->as.literal);

        text = post;
        start = m.close_end;
        search = m.close_end;
    }

    cmark_chunk_to_cstr(parser->mem, &text->as.literal);
    cmark_chunk_free(parser->mem, &detached);
}

static cmark_node *postprocess(cmark_syntax_extension *ext, cmark_parser *parser, cmark_node *root) {
    cmark_consolidate_text_nodes(root);

    cmark_iter *iter = cmark_iter_new(root);
    cmark_event_type ev;
    bool in_link = false;
    while ((ev = cmark_iter_next(iter)) != CMARK_EVENT_DONE) {
        cmark_node *node = cmark_iter_get_node(iter);
        cmark_node_type type = cmark_node_get_type(node);
        if (in_link) {
            if (ev == CMARK_EVENT_EXIT && type == CMARK_NODE_LINK) {
                in_link = false;
            }
            continue;
        }
        if (ev == CMARK_EVENT_ENTER && type == CMARK_NODE_LINK) {
            in_link = true; // don't create links inside existing links
        } else if (ev == CMARK_EVENT_ENTER && type == CMARK_NODE_TEXT) {
            postprocess_text(ext, parser, node);
        }
    }
    cmark_iter_free(iter);

    return root;
}

static void html_render(cmark_syntax_extension *extension,
                        struct cmark_html_renderer *renderer,
                        cmark_node *node, cmark_event_type ev_type, int options) {
    cmark_strbuf *html = renderer->html;
    if (node->type == CMARK_NODE_IMAGE) {
        // Same output as cmark-gfm, with the size.
        if (ev_type == CMARK_EVENT_ENTER) {
            cmark_strbuf_puts(html, "<img src=\"");
            if ((options & CMARK_OPT_UNSAFE) || !scan_dangerous_url(&node->as.link.url, 0)) {
                houdini_escape_href(html, node->as.link.url.data, node->as.link.url.len);
            }
            cmark_strbuf_puts(html, "\" alt=\"");
            renderer->plain = node; // the children are rendered as plain text
        } else {
            if (node->as.link.title.len) {
                cmark_strbuf_puts(html, "\" title=\"");
                houdini_escape_html0(html, node->as.link.title.data, node->as.link.title.len, 0);
            }
            const image_size *size = cmark_node_get_user_data(node);
            char buffer[64];
            if (size->height > 0) {
                snprintf(buffer, sizeof(buffer), "\" width=\"%u\" height=\"%u\" />", size->width, size->height);
            } else {
                snprintf(buffer, sizeof(buffer), "\" width=\"%u\" />", size->width);
            }
            cmark_strbuf_puts(html, buffer);
        }
        return;
    }
    if (ev_type == CMARK_EVENT_ENTER) {
        cmark_strbuf_puts(html, "<a class=\"wikilink\" href=\"");
        if ((options & CMARK_OPT_UNSAFE) || !scan_dangerous_url(&node->as.link.url, 0)) {
            houdini_escape_href(html, node->as.link.url.data, node->as.link.url.len);
        }
        cmark_strbuf_puts(html, "\">");
    } else {
        cmark_strbuf_puts(html, "</a>");
    }
}

cmark_syntax_extension *create_wikilink_extension(void) {
    cmark_syntax_extension *ext = cmark_syntax_extension_new("wikilink");

    cmark_syntax_extension_set_postprocess_func(ext, postprocess);
    cmark_syntax_extension_set_html_render_func(ext, html_render);

    return ext;
}
