# 추천 서버 실행 (로컬 테스트용).
# 키: config/openrouter.local.txt 가 있으면 그 파일의 키를 쓰고, 없으면 실행할 때 묻는다(화면에 안 보임).
# 키 파일은 .gitignore에 들어 있어 GitHub에 올라가지 않는다. 키는 이 창의 환경변수에만 들어간다.
$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$keyFile = Join-Path $root 'config\openrouter.local.txt'
$fileKey = if (Test-Path $keyFile) { "$(Get-Content $keyFile -Raw)".Trim() } else { '' }
if ($fileKey) {
    $env:OPENROUTER_API_KEY = $fileKey
    Write-Host 'config/openrouter.local.txt 의 키를 사용해요.'
} else {
    $secure = Read-Host 'OpenRouter API 키를 붙여넣고 Enter (화면에 안 보여요)' -AsSecureString
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($secure)
    try {
        $env:OPENROUTER_API_KEY = [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr).Trim()
    } finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    }
}
if (-not $env:OPENROUTER_API_KEY) { Write-Host '키가 비어 있어요. 키 파일이나 입력을 확인해 주세요.'; return }
# 무료 Gemma 4 31B는 제공사 429가 계속 나서 형식 강제를 지원하는 무료 모델로 바꿨다 (2026-11-30).
$env:OPENROUTER_MODEL = 'nvidia/nemotron-3.5-super-vl:free'
$env:OPENROUTER_JSON_MODE = 'schema'
# nemotron은 생각(reasoning)에 답 한도를 다 써서 잘렸다(finish_reason=length). 생각을 끄고 한도를 올린다.
$env:OPENROUTER_REASONING = 'off'
$env:OPENROUTER_MAX_TOKENS = '8000'
$env:WEB_ORIGIN = 'http://localhost:8090'
$env:PORT = '8080'
Write-Host "모델: $env:OPENROUTER_MODEL / 앱 주소: $env:WEB_ORIGIN"
& py -3 -I (Join-Path $PSScriptRoot 'server.py')
