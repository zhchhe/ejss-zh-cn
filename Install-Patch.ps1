param(
    [Parameter(Mandatory=$true)]
    [string]$EJSSPath
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

function Confirm-RealDirectory([string]$Path) {
    $item = Get-Item -LiteralPath $Path
    if (-not $item.PSIsContainer -or $item.Attributes.HasFlag([IO.FileAttributes]::ReparsePoint)) {
        throw "Expected an ordinary directory: $Path"
    }
    return $item.FullName
}

$app = Confirm-RealDirectory $EJSSPath
$lib = Confirm-RealDirectory (Join-Path $app 'lib')
$workspace = Confirm-RealDirectory (Join-Path $app 'workspace')
$examples = Confirm-RealDirectory (Join-Path (Confirm-RealDirectory (Join-Path $workspace 'source')) 'JavascriptExamples')
$ejs = Join-Path $lib 'ejs.jar'
$locales = Join-Path $lib 'locales.jar'
$originalExample = Join-Path $examples 'MassAndSpring.ejss'
if ((Get-FileHash -LiteralPath $ejs).Hash -ne 'C4D6B1FC4CE8EADBBF798BBA5B6F13902488CF8C9EB3AD246F82CEAE59168A6E' -or
    (Get-FileHash -LiteralPath $locales).Hash -ne '8BD8021B44A09DA38F750585F3F1A67CDA81CA2F526F2EE68E5041EF86CC71A3') {
    throw 'Expected the original JavaScript EJS 6.1 Beta build 201115. Check the download and folder in README.md.'
}

$utf8 = [Text.UTF8Encoding]::new($false,$true)
$utf16 = [Text.UnicodeEncoding]::new($true,$true,$true)
$manifest = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'translations\example\MassAndSpring.json'),$utf8) | ConvertFrom-Json
if ((Get-FileHash -LiteralPath $originalExample).Hash -ne $manifest.sourceSha256) {
    throw 'The original MassAndSpring.ejss differs from the official sample. Use a clean copy of the distribution.'
}
$exampleSource = [IO.File]::ReadAllText($originalExample,$utf16)
$exampleText = [Text.StringBuilder]::new()
$cursor = 0
foreach ($edit in $manifest.edits) {
    if ($edit.offset -lt $cursor -or $edit.length -lt 0 -or $edit.offset + $edit.length -gt $exampleSource.Length) {
        throw 'Invalid example translation data.'
    }
    [void]$exampleText.Append($exampleSource.Substring($cursor,$edit.offset-$cursor))
    [void]$exampleText.Append([string]$edit.text)
    $cursor = $edit.offset + $edit.length
}
[void]$exampleText.Append($exampleSource.Substring($cursor))

$folderName = 'ejss-zh-cn-addon'
$addon = Join-Path $app $folderName
if (Test-Path -LiteralPath $addon) { $null = Confirm-RealDirectory $addon }
$staging = Join-Path $app ('.ejss-zh-cn-' + [Guid]::NewGuid().ToString('N'))
[IO.Directory]::CreateDirectory($staging) | Out-Null
$overlay = Join-Path $staging 'locale.jar'
$model = Join-Path $staging 'MassAndSpring_zh_CN.ejss'
$timestamp = [DateTimeOffset]::new(2026,12,4,12,0,0,[TimeSpan]::Zero)
$separator = [byte[]](10,10)

try {
    [IO.File]::WriteAllText($model,$exampleText.ToString(),$utf16)
    if ((Get-FileHash -LiteralPath $model).Hash -ne $manifest.outputSha256) {
        throw 'The generated Chinese example did not match the expected checksum.'
    }
    $stock = [IO.Compression.ZipFile]::OpenRead($locales)
    try {
        $program = [IO.Compression.ZipFile]::OpenRead($ejs)
        try {
            $archive = [IO.Compression.ZipFile]::Open($overlay,[IO.Compression.ZipArchiveMode]::Create)
            try {
                $translations = Join-Path $PSScriptRoot 'translations\ui'
                $prefixLength = $translations.Length + 1
                foreach ($patchFile in Get-ChildItem -LiteralPath $translations -Recurse -File -Filter '*.properties' | Sort-Object FullName) {
                    $name = $patchFile.FullName.Substring($prefixLength).Replace('\','/')
                    $entry = $archive.CreateEntry($name)
                    $entry.LastWriteTime = $timestamp
                    $stream = $entry.Open()
                    try {
                        $existing = $stock.GetEntry($name)
                        if (-not $existing) { $existing = $program.GetEntry($name) }
                        if ($existing) {
                            $original = $existing.Open()
                            try {
                                $memory = [IO.MemoryStream]::new()
                                try {
                                    $original.CopyTo($memory)
                                    $bytes = $memory.ToArray()
                                    try { $null = $utf8.GetString($bytes) }
                                    catch [Text.DecoderFallbackException] {
                                        $bytes = $utf8.GetBytes([Text.Encoding]::GetEncoding('iso-8859-1').GetString($bytes))
                                    }
                                    $stream.Write($bytes,0,$bytes.Length)
                                } finally { $memory.Dispose() }
                            } finally { $original.Dispose() }
                        }
                        $stream.Write($separator,0,$separator.Length)
                        $bytes = $utf8.GetBytes([IO.File]::ReadAllText($patchFile.FullName,$utf8))
                        $stream.Write($bytes,0,$bytes.Length)
                    } finally { $stream.Dispose() }
                }
            } finally { $archive.Dispose() }
        } finally { $program.Dispose() }
    } finally { $stock.Dispose() }

    $files = @(
        @{ Source=$overlay; Destination=(Join-Path $addon 'locale.jar') },
        @{ Source=(Join-Path $PSScriptRoot 'runtime\display-layer.jar'); Destination=(Join-Path $addon 'display-layer.jar') },
        @{ Source=$model; Destination=(Join-Path $examples 'MassAndSpring_zh_CN.ejss') },
        @{ Source=(Join-Path $PSScriptRoot 'Start EJSS zh-CN.cmd'); Destination=(Join-Path $app 'Start EJSS zh-CN.cmd') },
        @{ Source=(Join-Path $PSScriptRoot 'Start EJSS en-US.cmd'); Destination=(Join-Path $app 'Start EJSS en-US.cmd') }
    )
    foreach ($file in $files) {
        if (Test-Path -LiteralPath $file.Destination) {
            $destination = Get-Item -LiteralPath $file.Destination
            if ($destination.PSIsContainer -or $destination.Attributes.HasFlag([IO.FileAttributes]::ReparsePoint) -or
                (Get-FileHash -LiteralPath $file.Source).Hash -ne (Get-FileHash -LiteralPath $file.Destination).Hash) {
                throw "Existing file differs and was left intact: $($file.Destination)"
            }
        }
    }
    [IO.Directory]::CreateDirectory($addon) | Out-Null
    foreach ($file in $files) {
        if (-not [IO.File]::Exists($file.Destination)) { [IO.File]::Copy($file.Source,$file.Destination,$false) }
    }
    Write-Output ('Installed. Start: ' + (Join-Path $app 'Start EJSS zh-CN.cmd'))
} finally {
    foreach ($temporary in $overlay,$model) {
        if ([IO.File]::Exists($temporary)) { [IO.File]::Delete($temporary) }
    }
    [IO.Directory]::Delete($staging)
}