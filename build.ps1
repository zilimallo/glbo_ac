param(
	[string]$Root = $PSScriptRoot,
	[string]$Entry = "src/base_testing.lua",
	[string]$OutFile = "main_testing.lua",
	[string]$Compiler = "C:\Tools\Deobfuscator-Luraph-V15-master\bin\luau-compile.exe",
	[switch]$SkipCompile
)

$ErrorActionPreference = "Stop"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

$entryPath = Join-Path $Root $Entry
$outPath = Join-Path $Root $OutFile

if (-not (Test-Path $entryPath)) {
	throw "Entry file not found: $entryPath"
}

$moduleStats = New-Object System.Collections.Generic.List[object]

function Expand-LuaFile {
	param(
		[string]$FullPath,
		[System.Collections.Generic.HashSet[string]]$Stack
	)

	$resolved = (Resolve-Path $FullPath).Path
	if (-not $Stack.Add($resolved)) {
		throw "Circular -- @include detected: $resolved"
	}

	try {
		$rawBytes = [System.IO.File]::ReadAllBytes($resolved)
		if ($rawBytes.Length -ge 3 -and $rawBytes[0] -eq 0xEF -and $rawBytes[1] -eq 0xBB -and $rawBytes[2] -eq 0xBF) {
			throw "UTF-8 BOM detected in $resolved (save without BOM)"
		}

		$content = $utf8NoBom.GetString($rawBytes)
		# Normalize line endings on read, then emit clean CRLF
		$lines = $content -split "\r?\n"
		# Drop trailing empty element from final newline if present
		if ($lines.Length -gt 0 -and $lines[$lines.Length - 1] -eq "" -and $content.EndsWith("`n")) {
			$lines = $lines[0..($lines.Length - 2)]
		}

		$result = New-Object System.Collections.Generic.List[string]
		foreach ($line in $lines) {
			if ($line -match '^\t*--\s*@include\s+(.+?)\s*$') {
				$rel = $matches[1].Trim()
				$incPath = Join-Path $Root ($rel -replace '/', '\')
				if (-not (Test-Path $incPath)) {
					throw "Included module not found: $rel (referenced from $resolved)"
				}
				$expanded = Expand-LuaFile -FullPath $incPath -Stack $Stack
				$moduleStats.Add([pscustomobject]@{
					Module = $rel
					Lines  = $expanded.Count
				})
				foreach ($el in $expanded) {
					$result.Add($el)
				}
			} else {
				$result.Add($line)
			}
		}
		return $result
	} finally {
		[void]$Stack.Remove($resolved)
	}
}

$stack = New-Object 'System.Collections.Generic.HashSet[string]'
$finalLines = Expand-LuaFile -FullPath $entryPath -Stack $stack

# Verify indentation (tabs only, no leading spaces or tab+space mixed indent)
$badIndent = 0
$firstBadLine = -1
for ($i = 0; $i -lt $finalLines.Count; $i++) {
	if ($finalLines[$i] -match '^( +|\t+ +)') {
		$badIndent++
		if ($firstBadLine -lt 0) { $firstBadLine = $i + 1 }
	}
}

$outputText = ([string]::Join("`r`n", $finalLines)) + "`r`n"
[System.IO.File]::WriteAllText($outPath, $outputText, $utf8NoBom)

$outBytes = [System.IO.File]::ReadAllBytes($outPath)
$hasBom = ($outBytes.Length -ge 3 -and $outBytes[0] -eq 0xEF -and $outBytes[1] -eq 0xBB -and $outBytes[2] -eq 0xBF)
$loneLf = ([regex]::Matches($outputText, '(?<!\r)\n')).Count
$hash = (Get-FileHash $outPath -Algorithm SHA256).Hash

Write-Output "=== Z1_BSS MODULE BUILD ==="
foreach ($m in $moduleStats) {
	Write-Output ("  + {0,-34} {1,6} lines" -f $m.Module, $m.Lines)
}
Write-Output ("Output : {0}" -f $OutFile)
Write-Output ("Lines  : {0} | HasBOM={1} | LoneLF={2} | SpaceOrMixedIndent={3}" -f $finalLines.Count, $hasBom, $loneLf, $badIndent)
Write-Output ("SHA256 : {0}" -f $hash)

if ($hasBom -or $loneLf -gt 0 -or $badIndent -gt 0) {
	throw "Format verification failed (HasBOM=$hasBom LoneLF=$loneLf SpaceOrMixedIndent=$badIndent firstBadLine=$firstBadLine)"
}

if (-not $SkipCompile) {
	if (Test-Path $Compiler) {
		& $Compiler --binary $outPath > $null
		if ($LASTEXITCODE -ne 0) {
			throw "luau-compile FAILED with exit code $LASTEXITCODE"
		}
		Write-Output "Compile: PASS (luau-compile --binary exit=0)"
	} else {
		Write-Output "Compile: SKIPPED (compiler not found at $Compiler)"
	}
}
