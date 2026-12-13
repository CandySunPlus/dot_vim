"""Sync Tern's settings.json with common and per-OS preferences."""

import argparse
import json
import os
from pathlib import Path
import shutil
import sys
from tempfile import NamedTemporaryFile
from time import time_ns


ROOT = Path(__file__).resolve().parent
PLATFORMS = {'darwin': 'macos', 'linux': 'linux', 'win32': 'windows'}
PLATFORM_KEYS = {
    'shell', 'link_click', 'system_traffic_lights', 'system_title_bar',
    'msaa', 'renderer', 'opengl', 'frame_rate', 'sync_to_display',
    'material', 'opacity', 'blur', 'antialias', 'font_thicken',
    'font_thicken_strength',
}


def config_dir(platform):
    override = os.getenv('TERN_CONFIG_DIR')
    if override:
        return Path(override)
    if platform == 'macos':
        return Path.home() / 'Library/Application Support/Tern'
    if platform == 'windows':
        if not os.getenv('APPDATA'):
            raise ValueError('APPDATA is not set')
        return Path(os.environ['APPDATA']) / 'Tern'
    return Path(os.getenv('XDG_CONFIG_HOME') or Path.home() / '.config') / 'tern'


def load(path):
    data = json.loads(path.read_text(encoding='utf-8-sig'))
    if not isinstance(data, dict):
        raise ValueError(f'{path}: expected a JSON object')
    return data


def save(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = NamedTemporaryFile(dir=path.parent, delete=False)
    try:
        with tmp:
            tmp.write((json.dumps(data, ensure_ascii=False, indent=2) + '\n').encode())
        os.replace(tmp.name, path)
    finally:
        Path(tmp.name).unlink(missing_ok=True)
    print(f'Updated {path}')


def sync(action, platform):
    common_path = ROOT / 'common.json'
    override_path = ROOT / f'{platform}.json'
    target = config_dir(platform) / 'settings.json'
    common = load(common_path)
    override = load(override_path)
    if target.is_symlink():
        raise ValueError(f'Refusing to sync a symlink: {target}')

    if action == 'apply':
        merged = {**common, **override}
        if target.exists():
            if load(target) == merged:
                print(f'Already current: {target}')
                return
            backup = target.with_name(f'settings.json.{time_ns()}.bak')
            shutil.copy2(target, backup)
            print(f'Backup: {backup}')
        save(target, merged)
        return

    current = load(target)
    # A local override shadows, but must never overwrite, the shared value.
    local_keys = PLATFORM_KEYS.union(override)
    shared = {k: v for k, v in common.items() if k in local_keys}
    local = {}
    for key, value in current.items():
        if key in local_keys:
            local[key] = value
        else:
            shared[key] = value
    if shared != common:
        save(common_path, shared)
    if local != override:
        save(override_path, local)
    if shared == common and local == override:
        print('Already current')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=['apply', 'export'])
    args = parser.parse_args()
    if sys.platform not in PLATFORMS:
        parser.error(f'Unsupported platform: {sys.platform}')
    try:
        sync(args.action, PLATFORMS[sys.platform])
    except (OSError, ValueError) as error:
        parser.exit(1, f'Tern sync: {error}\n')
