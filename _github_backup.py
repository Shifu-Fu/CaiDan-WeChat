# -*- coding: utf-8 -*-
"""增量备份到 GitHub：用 Git Data API，只上传新增/修改的文件，避免重复传大素材。
   走 GitHub REST API，无需 git/gh CLI，Token 从环境变量 GITHUB_TOKEN 读取。
"""
import os, json, hashlib, base64, urllib.request, urllib.error, time

BASE = os.path.dirname(os.path.abspath(__file__))
os.chdir(BASE)
TOKEN = os.environ.get('GITHUB_TOKEN', '')
OWNER, REPO, BRANCH = 'Shifu-Fu', 'CaiDan-WeChat', 'main'
API = 'https://api.github.com/repos/%s/%s' % (OWNER, REPO)

# 大素材目录已在仓库中且未改动，跳过哈希计算（避免读 663MB）
SKIP_DIRS = {'node_modules', '.workbuddy', '.git', '.github-push-tmp',
             'assets-source', 'assets-mini', '_images-backup'}
SKIP_FILES = {'.genie', 'package-lock.json'}

def req(url, method='GET', payload=None, timeout=120):
    data = json.dumps(payload).encode('utf-8') if payload is not None else None
    h = {'Authorization': 'Bearer ' + TOKEN, 'Accept': 'application/vnd.github+json',
         'User-Agent': 'WorkBuddy-Backup'}
    if data: h['Content-Type'] = 'application/json'
    r = urllib.request.Request(url, data=data, method=method, headers=h)
    for attempt in range(3):
        try:
            with urllib.request.urlopen(r, timeout=timeout) as resp:
                return json.loads(resp.read().decode('utf-8'))
        except urllib.error.HTTPError as e:
            body = e.read().decode('utf-8', errors='ignore')
            if e.code in (429, 500, 502, 503):
                time.sleep(3 * (attempt + 1))
                continue
            raise RuntimeError('HTTP %d %s: %s' % (e.code, url, body[:200]))
        except Exception:
            if attempt == 2: raise
            time.sleep(3)

def git_blob_sha(path):
    """计算 git blob 的 sha1: sha1('blob <len>\0' + content)"""
    content = open(path, 'rb').read()
    head = ('blob %d\0' % len(content)).encode('utf-8')
    return hashlib.sha1(head + content).hexdigest(), content

def main():
    if not TOKEN:
        raise SystemExit('缺少 GITHUB_TOKEN 环境变量')
    # 1) 现有 tree
    tree = req(API + '/git/trees/' + BRANCH + '?recursive=1')
    existing = {x['path']: x['sha'] for x in tree.get('tree', []) if x['type'] == 'blob'}
    print('仓库现有文件:', len(existing))

    # 2) 本地文件 -> git blob sha
    local = {}
    for root, dirs, files in os.walk('.'):
        dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
        for f in files:
            if f in SKIP_FILES or f.endswith('.log'):
                continue
            p = os.path.join(root, f)
            rel = os.path.relpath(p, '.').replace('\\', '/')
            sha, content = git_blob_sha(p)
            local[rel] = (sha, content)

    changed = {r: v for r, v in local.items() if existing.get(r) != v[0]}
    print('本地文件:', len(local), '| 需新增/修改:', len(changed))
    for r in sorted(changed)[:40]:
        print('  变更:', r, round(len(changed[r][1]) / 1024, 1), 'KB')
    if not changed:
        print('无变更，无需提交')
        return

    # 3) 对变更文件创建 blob（大文件也走这步，git blob 无 100MB base64 限制问题）
    print('创建 blobs...')
    entries = []
    for i, (rel, (sha, content)) in enumerate(sorted(changed.items()), 1):
        # 若内容 sha 已存在于仓库（改名场景），可复用；这里简单直接创建 blob
        res = req(API + '/git/blobs', 'POST', {
            'content': base64.b64encode(content).decode('ascii'),
            'encoding': 'base64'
        })
        entries.append({'path': rel, 'mode': '100644', 'type': 'blob', 'sha': res['sha']})
        if i % 20 == 0 or i == len(changed):
            print('  blob %d/%d' % (i, len(changed)))

    # 4) 维护 .gitignore / 删除仓库中本地已不存在的文件（谨慎：只删我们已知生成的临时文件）
    #    这里不自动删除，避免误删历史素材。

    # 5) 创建 tree
    print('创建 tree...')
    new_tree = req(API + '/git/trees', 'POST', {
        'base_tree': tree['sha'], 'tree': entries
    })
    # 6) 获取最新 commit sha
    ref = req(API + '/git/ref/heads/' + BRANCH)
    parent = ref['object']['sha']
    # 7) 创建 commit
    stamp = time.strftime('%Y-%m-%d %H:%M')
    msg = '备份：新菜单补食材+图片高清替换，回滚本地缓存，回滚全走图床 (%s)' % stamp
    commit = req(API + '/git/commits', 'POST', {
        'message': msg, 'tree': new_tree['sha'], 'parents': [parent]
    })
    # 8) 更新 ref
    req(API + '/git/refs/heads/' + BRANCH, 'POST', {'sha': commit['sha'], 'force': False})
    print('完成！commit:', commit['sha'][:10])
    print('变更文件数:', len(changed))

if __name__ == '__main__':
    main()
