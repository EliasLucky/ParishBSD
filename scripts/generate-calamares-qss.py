#!/usr/bin/env python3
"""
generate-calamares-qss.py  build a Calamares QSS stylesheet using ParishBSD's
Cobalt/Navy Qt palette (matches KDE Plasma 6 Breeze + ParishBSD branding).
"""

import argparse
import re
import sys
from pathlib import Path

PLACEHOLDER_RE = re.compile(r'@@([\w_]+)@@')

DEFAULTS = {
    'theme_bg_color':           '#eff3f8',
    'theme_fg_color':           '#142030',
    'theme_base_color':         '#ffffff',
    'theme_text_color':         '#142030',
    'theme_selected_bg_color':  '#2563eb',
    'theme_selected_fg_color':  '#ffffff',
    'theme_unfocused_bg_color': '#e4ebf4',
    'theme_unfocused_fg_color': '#5c6b80',
    'insensitive_bg_color':     '#e8edf4',
    'insensitive_fg_color':     '#7c899c',
    'borders':                  '#b7c5d8',
    'unfocused_borders':        '#cbd5e1',
    'warning_color':            '#d97706',
    'error_color':              '#dc2626',
    'success_color':            '#16a34a',
    'cobalt_dark':              '#0f243d',
    'cobalt_base':              '#1b3b5f',
    'cobalt_mid':               '#255284',
    'cobalt_light':             '#3b82f6',
    'cobalt_outline':           '#0a192b',
    'cobalt_muted_fg':          '#b9cbe0',
}


def render(template, palette, theme_root):
    lookup = dict(DEFAULTS)
    lookup.update(palette)
    lookup['theme_root'] = theme_root

    def sub(m):
        name = m.group(1)
        if name in lookup:
            return lookup[name]
        sys.stderr.write(f'warning: no value for @@{name}@@; leaving as-is\n')
        return m.group(0)

    return PLACEHOLDER_RE.sub(sub, template)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--theme-dir', required=False, default='')
    ap.add_argument('--template', required=True)
    ap.add_argument('--output', required=True)
    ap.add_argument('--runtime-prefix', default='/usr/local')
    args = ap.parse_args()

    template_path = Path(args.template)
    if not template_path.exists():
        sys.stderr.write(f'error: template missing: {template_path}\n')
        return 2

    palette = {}
    runtime_theme_root = f'{args.runtime_prefix}/share/color-schemes'
    output = render(template_path.read_text(encoding='utf-8'), palette, runtime_theme_root)
    Path(args.output).write_text(output, encoding='utf-8')
    sys.stderr.write(f'wrote {args.output}: {len(output)} bytes\n')
    return 0


if __name__ == '__main__':
    sys.exit(main())
