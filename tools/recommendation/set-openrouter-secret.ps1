# config/openrouter.local.txt 의 OpenRouter 키를 Supabase 함수 비밀 설정(OPENROUTER_API_KEY)에 등록한다.
# 키 값은 화면에 찍지 않는다. 잠깐 만든 임시 파일은 끝나면 지운다.
# 로그인: config/supabase-access-token.local.txt 에 Supabase 액세스 토큰 한 줄(없으면 supabase login 상태를 씀)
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
$keyFile = Join-Path $root 'config\openrouter.local.txt'
if (-not (Test-Path $keyFile)) { Write-Host 'config/openrouter.local.txt 가 없어요.'; exit 1 }
$key = "$(Get-Content $keyFile -Raw)".Trim()
if (-not $key.StartsWith('sk-or-v1-')) { Write-Host 'OpenRouter 키(sk-or-v1-로 시작)가 아니에요. 파일을 확인해 주세요.'; exit 1 }
$tmp = Join-Path $env:TEMP ("openrouter-secret-" + [guid]::NewGuid().ToString('N') + '.env')
try {
    [IO.File]::WriteAllText($tmp, "OPENROUTER_API_KEY=$key`n", (New-Object Text.UTF8Encoding($false)))
    & npx.cmd --yes $cli secrets set --env-file $tmp "--remote=$projectRef" --yes
    if ($LASTEXITCODE -ne 0) { throw "등록 실패 (exit $LASTEXITCODE)" }
    Write-Host 'OpenRouter 키를 Supabase 함수 비밀 설정에 등록했어요.'
} finally {
    Remove-Item $tmp -Force -ErrorAction SilentlyContinue
    $key = $null
}
