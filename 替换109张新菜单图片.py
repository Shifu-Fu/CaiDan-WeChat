# -*- coding: utf-8 -*-
"""批量替换 108 道新菜单图片：用今天新生成的 JPG 上传图床，产出 新URL 映射。
   无需第三方库，只用 Python 标准库。
   跑完后再由助手把新URL批量UPDATE到数据库、并处理旧图。
"""
import json, os, time, uuid, urllib.request, urllib.error

BASE = os.path.dirname(os.path.abspath(__file__))
MAP_FILE = os.path.join(BASE, '_replace108_map.json')
RESULT_FILE = os.path.join(BASE, '_replace108_result.json')
# 图床 API Key 不入库：本地运行时从环境变量 YOURIMAGESHARE_KEY 读取
# Windows PowerShell: $env:YOURIMAGESHARE_KEY="你的Key"; python 替换109张新菜单图片.py
KEY = os.environ.get('YOURIMAGESHARE_KEY', '')
UPLOAD_URL = 'https://yourimageshare.com/api'
SLEEP_SEC = 3.2          # 图床限速

def log(msg):
    print(time.strftime('[%H:%M:%S] ') + str(msg), flush=True)

def upload(path):
    data = open(path, 'rb').read()
    boundary = '----wb' + uuid.uuid4().hex
    body = (
        ('--' + boundary + '\r\n'
         'Content-Disposition: form-data; name="uploads"; filename="' + os.path.basename(path) + '"\r\n'
         'Content-Type: image/jpeg\r\n\r\n').encode('utf-8')
        + data + ('\r\n--' + boundary + '--\r\n').encode('utf-8')
    )
    req = urllib.request.Request(UPLOAD_URL, data=body, headers={
        'X-API-Key': KEY,
        'Content-Type': 'multipart/form-data; boundary=' + boundary,
        'User-Agent': 'Mozilla/5.0',
    })
    r = urllib.request.urlopen(req, timeout=60)
    res = json.loads(r.read().decode('utf-8'))
    if res.get('type') != 'success' or 'data' not in res:
        raise RuntimeError(json.dumps(res, ensure_ascii=False)[:200])
    d = res['data']
    return d.get('src'), d.get('delete_url'), d.get('id')

def main():
    rows = json.load(open(MAP_FILE, encoding='utf-8'))
    log('共 %d 张待上传' % len(rows))
    results = []
    for i, r in enumerate(rows, 1):
        p = r['new_file']
        if not os.path.exists(p):
            log('[%d/%d] 文件不存在，跳过: %s' % (i, len(rows), p))
            continue
        for attempt in range(3):
            try:
                src, del_url, img_id = upload(p)
                r2 = dict(r)
                r2['new_url'] = src
                r2['delete_url'] = del_url
                r2['new_id'] = img_id
                results.append(r2)
                log('[%d/%d] %s -> %s' % (i, len(rows), r['name'], src))
                break
            except Exception as e:
                log('[%d/%d] %s 第%d次失败: %s' % (i, len(rows), r['name'], attempt + 1, e))
                time.sleep(3)
        time.sleep(SLEEP_SEC)
    json.dump(results, open(RESULT_FILE, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    log('完成，成功 %d 张，结果存 %s' % (len(results), RESULT_FILE))

if __name__ == '__main__':
    main()
