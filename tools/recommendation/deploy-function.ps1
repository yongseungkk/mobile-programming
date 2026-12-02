# 추천 Supabase 함수(recommendations) 배포.
# 로그인: config/supabase-access-token.local.txt 에 Supabase 액세스 토큰 한 줄(없으면 supabase login 상태를 씀)
# 게이트웨이 JWT 확인은 끄고(--no-verify-jwt), 함수 안(handler.ts)에서 로그인 사용자인지 확인한다.
$ErrorActionPreference = 'Stop'
$cli = 'supabase@3.2.0'
$projectRef = 'xtjjkzgocegdecoxxoan'
$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$tokenFile = Join-Path $root 'config\supabase-access-token.local.txt'
if (Test-Path $tokenFile) {
    $token = "$(Get-Content $tokenFile -Raw)".Trim()
    if ($token) { $env:SUPABASE_ACCESS_TOKEN = $token }
    $token = $null
}
Push-Location $root
try {
    & npx.cmd --yes $cli functions deploy recommendations "--remote=$projectRef" --no-verify-jwt --use-api --yes
    if ($LASTEXITCODE -ne 0) { throw "배포 실패 (exit $LASTEXITCODE)" }
    Write-Host "배포 주소: https://$projectRef.supabase.co/functions/v1/recommendations"
} finally {
    Pop-Location
}
