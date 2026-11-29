# 为小程序追加 downloadFile 合法域名 https://yourimageshare.com
# 用法（在 PowerShell 中执行）：
#   .\追加downloadFile域名.ps1 -Token "你的authorizer_access_token"
# Token 由第三方平台用 component_access_token 换取，有效期约 2 小时，过期需重新获取。

param(
  [Parameter(Mandatory = $true)]
  [string]$Token
)

$api = "https://api.weixin.qq.com/wxa/modify_domain_directly"
$domain = "https://yourimageshare.com"

function Show-Result($res, $stage) {
  Write-Host "`n=== $stage ===" -ForegroundColor Cyan
  $res | ConvertTo-Json -Depth 6
  if ($res.errcode -ne 0 -and $null -ne $res.errcode) {
    $msg = switch ($res.errcode) {
      45082 { "域名需要 ICP 备案（yourimageshare.com 是境外图床，可能无备案）——这是最可能的失败点" }
      48001 { "token 用错或权限集未授权：必须用 authorizer_access_token，且小程序已授权权限集18" }
      85016 { "域名数量超过上限" }
      86100 { "URL 协议头有误，必须是 https://" }
      86102 { "本月修改次数超过 50 次上限" }
      default { "官方错误码，请查微信开放平台文档" }
    }
    Write-Host "失败 errcode=$($res.errcode)：$msg" -ForegroundColor Red
  }
}

# 1) 先读取当前配置，避免重复添加、也避免误覆盖
try {
  $getBody = @{ action = "get" } | ConvertTo-Json
  $current = Invoke-RestMethod -Uri "$api?access_token=$Token" -Method Post -Body $getBody -ContentType "application/json"
  Show-Result $current "当前服务器域名配置"
} catch {
  Write-Host "读取当前配置失败：$($_.Exception.Message)" -ForegroundColor Red
  exit 1
}

if ($current.errcode -eq 0) {
  $list = @($current.downloaddomain)
  if ($list -contains $domain) {
    Write-Host "`n[跳过] downloadFile 域名里已经有 $domain，无需重复添加。" -ForegroundColor Green
    exit 0
  }
}

# 2) 追加 downloadFile 域名（add 只针对 downloaddomain，不动其他类型域名）
try {
  $addBody = @{
    action         = "add"
    downloaddomain = @($domain)
  } | ConvertTo-Json
  $added = Invoke-RestMethod -Uri "$api?access_token=$Token" -Method Post -Body $addBody -ContentType "application/json"
  Show-Result $added "追加结果"
  if ($added.errcode -eq 0) {
    Write-Host "`n[成功] 域名已追加。" -ForegroundColor Green
    Write-Host "⚠️ 重要：官方规定该配置需【重新发布上线后】才真正生效。" -ForegroundColor Yellow
    Write-Host "   请在 WorkBuddy 应用卡右上角「分享 / Share」重新提交一次版本。" -ForegroundColor Yellow
  }
} catch {
  Write-Host "追加失败：$($_.Exception.Message)" -ForegroundColor Red
}
